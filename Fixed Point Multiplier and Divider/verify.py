import json
import math

def hex_to_signed(hex_str, bit_width):
    val = int(hex_str, 16)
    if val & (1 << (bit_width - 1)):
        val -= (1 << bit_width)
    return val

def python_newton_raphson(num, den, log2_lut_size):
    if den == 0.0: return 0.0
    
    abs_num = abs(num)
    abs_den = abs(den)
    sign_out = -1.0 if (num < 0) ^ (den < 0) else 1.0
    
    shift_amt = math.floor(math.log2(abs_den)) + 1
    norm_den = abs_den * (2 ** -shift_amt)
    
    lut_size = 2 ** log2_lut_size
    index = math.floor((norm_den - 0.5) * 2 * lut_size)
    index = min(max(index, 0), lut_size - 1) 
    
    lut_i = 0.5 + (index / lut_size) * 0.5
    current_guess = 4 * (math.sqrt(3) - 1) - 2 * lut_i
    
    for _ in range(3):
        current_guess = current_guess * (2.0 - norm_den * current_guess)
        
    unsigned_out = abs_num * current_guess
    result = unsigned_out * (2 ** -shift_amt)
    
    return sign_out * result


def verify_results(json_path="config.json", results_path="results.hex"):
    with open(json_path, "r") as f:
        config = json.load(f)["hardware_params"]
        
    int_bits = config["INTEGER_BITS"]
    frac_bits = config["FRACTION_BITS"]
    log2_ls = config["LOG2_LUT_SIZE"]
    
    fixed_bits = 1 + int_bits + frac_bits
    testcase_width = 64

    print("="*60)
    print(f"Starting {int_bits}.{frac_bits} Model Verification...")
    print("="*60)

    try:
        result_file = open(results_path, "r")
        lines = result_file.readlines()
    except FileNotFoundError:
        print("ERROR: Run simulation first to generate results.hex")
        return

    for line in lines:
        parts = line.strip().split()
        if len(parts) != 4: continue
        
        num_hex, den_hex, out_hex, dz_flag = parts
        
        num = hex_to_signed(num_hex, testcase_width)
        den = hex_to_signed(den_hex, testcase_width)

        if dz_flag == '1':
            print(f"Test {num:4d} / {den:4d} \t| EXCEPTION: Division by Zero Detected!")
            print("-" * 66)
            continue

        out_int = hex_to_signed(out_hex, fixed_bits)
        hw_out = out_int / (2 ** frac_bits)
        
        python_standard = float(num) / float(den)
        python_algo     = python_newton_raphson(float(num), float(den), log2_ls)
        
        algo_err = abs(python_standard - python_algo)
        hw_err   = abs(python_algo - hw_out)

        print(f"Test {num:4d} / {den:4d}")
        print(f"  -> Python Math : {python_standard:12.6f}")
        print(f"  -> Algo Model  : {python_algo:12.6f}  (Convergence Error: {algo_err:.6f})")
        print(f"  -> Verilog HW  : {hw_out:12.6f}  (Hardware Error   : {hw_err:.6f})")
        print("-" * 66)

    print("Verification Complete.")

verify_results()
