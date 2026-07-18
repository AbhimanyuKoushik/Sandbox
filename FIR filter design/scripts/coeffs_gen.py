import numpy as np
import scipy.signal as signal
import os

# --- Filter Parameters ---
num_taps = 100 
cutoff_freq = 1000
sampling_freq = 100000

# --- Fixed-Point Parameters ---
fraction_bits = 14
integer_bits = 2
total_bits = fraction_bits + integer_bits + 1 # 17 bits

upper_limit = (1 << (total_bits - 1)) - 1
lower_limit = -(1 << (total_bits - 1))
wrap_value = 2**total_bits

# --- Coefficient Calculation ---
coeffs = np.array(signal.firwin(numtaps=num_taps, cutoff=cutoff_freq, fs=sampling_freq))
coeffs = np.round(coeffs * (2**fraction_bits)).astype(int)
coeffs = np.clip(coeffs, lower_limit, upper_limit)
coeffs = np.where(coeffs < 0, coeffs + wrap_value, coeffs)

# --- SYMMETRY EXTRACTION ---
# The hardware folds the calculation, so we only need the first 50 taps
half_taps = num_taps // 2
coeffs_half = coeffs[:half_taps]

# --- Generate coeff_rom.v ---
output_path = "src/rtl/coeff_rom.v"
os.makedirs(os.path.dirname(output_path), exist_ok=True)

with open(output_path, "w") as f:
    f.write("// Auto-generated FIR coefficients ROM (Symmetric Folded)\n")
    f.write(f"// Cutoff: {cutoff_freq}Hz, FS: {sampling_freq}Hz\n\n")
    f.write("module coeff_rom (\n")
    f.write("    input  wire [5:0]  addr, // 0 to 49 needs 6 bits\n")
    f.write("    output reg signed [16:0] data\n")
    f.write(");\n\n")
    f.write("    always @(*) begin\n")
    f.write("        case(addr)\n")
    
    for i, coeff in enumerate(coeffs_half):
        # Format as 17-bit hex: 17'hXXXXX
        hex_val = f"{(coeff & 0x1FFFF):05x}"
        f.write(f"            6'd{i}: data = 17'h{hex_val};\n")
    
    f.write("            default: data = 17'h00000;\n")
    f.write("        endcase\n")
    f.write("    end\n")
    f.write("endmodule\n")

print(f"Successfully generated {output_path} with {half_taps} symmetric taps.")