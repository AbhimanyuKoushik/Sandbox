import json
import math

def build_environment(test_cases, json_path="config.json"):
    json_file = open(json_path, "r")
    config = json.load(json_file)["hardware_params"]

    int_bits = config["INTEGER_BITS"]
    frac_bits = config["FRACTION_BITS"]
    log2_ls = config["LOG2_LUT_SIZE"]
    lut_size = (2**log2_ls)
    fixed_bits = 1 + int_bits + frac_bits

    vh_code = f"""
`define INTEGER_BITS {int_bits}
`define FRACTION_BITS {frac_bits}
`define LOG2_LS {log2_ls}
"""
    config_file = open("config.vh", "w")
    config_file.write(vh_code)
    
    verilog_code = f"""
module initializer #(
    parameter INTEGER_BITS = {int_bits},
    parameter FRACTION_BITS = {frac_bits},
    parameter LOG2_LUT_SIZE = {log2_ls}
) (
    input  wire [INTEGER_BITS+FRACTION_BITS:0] inValue,
    output reg  [INTEGER_BITS+FRACTION_BITS:0] outValue
);
    wire [{log2_ls}-1:0] index;
    assign index = inValue[FRACTION_BITS-2 : FRACTION_BITS-({log2_ls}+1)];

    always @(*) begin
        case(index)
"""
    
    hex_width = (fixed_bits + 3) // 4

    for i in range(lut_size):
        lut_i = 0.5 + (i/lut_size)*0.5
        lut_i = 4*(math.sqrt(3) - 1) - 2*lut_i
        int_val = int(round(lut_i * (2 ** frac_bits)))
        verilog_code += f"            {log2_ls}'d{i}: outValue = {fixed_bits}'h{int_val:0{hex_width}X};\n"

    verilog_code += f"""            default: outValue = {fixed_bits}'d0;
        endcase
    end
endmodule
"""
    
    lut_file = open("initializer.v", "w")
    lut_file.write(verilog_code)

    testcases_file = open("testcases.hex", "w")
    testcases_width = 64
    mask = (1 << testcases_width) - 1
    hex_chars = testcases_width // 4
    for num, den in test_cases:
        num_hex = num & mask
        den_hex = den & mask
        testcases_file.write(f"{num_hex:0{hex_chars}X} {den_hex:0{hex_chars}X}\n")

test_cases = [
    (10, 79), (15, 23), (17, 29), (-27, 17), (53, -87), 
    (-144, -131), (8, 31), (99, 101), (25, 61), (-42, 83), (10, 0)
]
build_environment(test_cases=test_cases)