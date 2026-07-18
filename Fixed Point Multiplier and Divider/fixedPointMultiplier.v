module fixedPointMultiplier #(
    parameter INTEGER_BITS  = 8,
    parameter FRACTION_BITS = 8
) (
    input  wire [INTEGER_BITS+FRACTION_BITS:0] in1,
    input  wire [INTEGER_BITS+FRACTION_BITS:0] in2,
    output wire [2*(INTEGER_BITS+FRACTION_BITS+1)-1:0] out
);
    localparam FIXED_BITS  = 1 + INTEGER_BITS + FRACTION_BITS;
    localparam TOTAL_WIDTH = 2 * FIXED_BITS;

    wire [TOTAL_WIDTH-1:0] current_sum [FIXED_BITS:0];
    assign current_sum[0] = {TOTAL_WIDTH{1'b0}};

    genvar i;
    generate
        for(i = 0; i < FIXED_BITS; i = i+1) begin : MAC_LOOP
            
            wire [TOTAL_WIDTH-1:0] partial_product;
            assign partial_product = {TOTAL_WIDTH{in2[i]}} & ({{FIXED_BITS{1'b0}}, in1} << i);

            pureFixedPointAdder #(
                .INTEGER_BITS(2 * INTEGER_BITS + 1),
                .FRACTION_BITS(2 * FRACTION_BITS)
            ) adder_inst (
                .in1(current_sum[i]),
                .in2(partial_product),
                .out(current_sum[i+1])
            );
        end
    endgenerate

    assign out = current_sum[FIXED_BITS];
endmodule

module pureFixedPointAdder #(
    parameter INTEGER_BITS  = 8,
    parameter FRACTION_BITS = 8
) (
    input  wire [INTEGER_BITS+FRACTION_BITS:0] in1,
    input  wire [INTEGER_BITS+FRACTION_BITS:0] in2,  
    output wire [INTEGER_BITS+FRACTION_BITS:0] out
);
    assign out = in1 + in2;
endmodule