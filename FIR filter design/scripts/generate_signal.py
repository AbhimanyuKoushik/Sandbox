import numpy as np
import os

# --- Specifications ---
sampling_freq = 100000
num_samples = 10000
test_freqs = [900, 1100, 2000]

# --- Datapath (Q2.14) ---
integer_bits = 2
fraction_bits = 14
total_bits = fraction_bits + integer_bits + 1 # 17 bits
wrap_value = 2**total_bits
amplitude = 1 * (2**fraction_bits) # Amplitude of 1.0

# --- Pathing ---
script_dir = os.path.dirname(os.path.abspath(__file__))
data_dir = os.path.join(script_dir, '../data')
os.makedirs(data_dir, exist_ok=True)

# --- MIF Generation ---
t = np.arange(num_samples) / sampling_freq

for freq in test_freqs:
    # 1. Generate ideal sine wave
    wave = amplitude * np.sin(2 * np.pi * freq * t)
    
    # 2. Quantize and handle Two's Complement
    wave_q = np.round(wave).astype(int)
    wave_hex = np.where(wave_q < 0, wave_q + wrap_value, wave_q)
    
    # 3. Write strict MIF format
    mif_path = os.path.join(data_dir, f"signal_{freq}.mif")
    with open(mif_path, "w") as f:
        f.write(f"WIDTH={total_bits};\n")
        f.write(f"DEPTH={num_samples};\n")
        f.write("ADDRESS_RADIX=UNS;\n")
        f.write("DATA_RADIX=HEX;\n")
        f.write("CONTENT BEGIN\n")
        
        for i in range(num_samples):
            # Mask to 17 bits (0x1FFFF)
            f.write(f"\t{i} : {(wave_hex[i] & 0x1FFFF):05x};\n")
            
        f.write("END;\n")

print("Generated 17-bit Q2.14 MIF files in data/ directory.")