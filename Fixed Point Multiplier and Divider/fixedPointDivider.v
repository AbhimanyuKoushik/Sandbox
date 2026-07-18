module fixedPointDivider #(
    parameter INTEGER_BITS  = 16,
    parameter FRACTION_BITS = 16,
    parameter LOG2_LUT_SIZE = 10
) (
    input  wire clk,
    input  wire reset,
    input  wire [INTEGER_BITS+FRACTION_BITS:0] in1,
    input  wire [INTEGER_BITS+FRACTION_BITS:0] in2,
    output wire [INTEGER_BITS+FRACTION_BITS:0] out,
    output wire divByZero,
    output wire done
);
    localparam FIXED_BITS = 1 + INTEGER_BITS + FRACTION_BITS;
    localparam SHIFT_WIDTH = $clog2(FIXED_BITS) + 1;

    wire signNum = in1[FIXED_BITS-1];
    wire signDen = in2[FIXED_BITS-1];
    wire signOut = signNum ^ signDen;

    wire [FIXED_BITS-1:0] absNum = signNum ? (~in1 + 1'b1) : in1;
    wire [FIXED_BITS-1:0] absDen = signDen ? (~in2 + 1'b1) : in2;
   
    assign divByZero = ~|absDen;

    wire signed [SHIFT_WIDTH-1:0] shiftCount;
    wire [FIXED_BITS-1:0] normDen;

    LeadingZeroCounter #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .SHIFT_WIDTH(SHIFT_WIDTH)
    ) lzcInst (
        .inValue(absDen),
        .shiftAmt(shiftCount)
    );

    BarrelShifter #(
        .WIDTH(FIXED_BITS),
        .SHIFT_WIDTH(SHIFT_WIDTH)
    ) inputShifter (
        .inData(absDen),
        .shiftAmt(shiftCount),
        .outData(normDen)
    );

    wire [(FIXED_BITS-1):0] unsignedInverse; 
    wire [(2*FIXED_BITS)-1:0] unsignedOut;
    wire [(FIXED_BITS-1):0] normalizedUnsignedOut;

    fixedPointInverse #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .LOG2_LUT_SIZE(LOG2_LUT_SIZE)
    ) fpInvInst (
        .clk(clk),
        .reset(reset),
        .inValue(normDen),
        .outValue(unsignedInverse),
        .done(done)
    );

    fixedPointMultiplier #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) fpMulInst (
        .in1(absNum),
        .in2(unsignedInverse),
        .out(unsignedOut)
    );

    assign normalizedUnsignedOut = unsignedOut[FIXED_BITS+FRACTION_BITS-1:FRACTION_BITS];

    wire [FIXED_BITS-1:0] denormOut;
    
    BarrelShifter #(
        .WIDTH(FIXED_BITS),
        .SHIFT_WIDTH(SHIFT_WIDTH)
    ) output_shifter (
        .inData(normalizedUnsignedOut),
        .shiftAmt(shiftCount),
        .outData(denormOut)
    );

    assign out = signOut ? (~denormOut + 1'b1) : denormOut;
endmodule

module LeadingZeroCounter #(
    parameter INTEGER_BITS = 16,
    parameter FRACTION_BITS = 32,
    parameter SHIFT_WIDTH = 7
) (
    input  wire [INTEGER_BITS+FRACTION_BITS:0] inValue,
    output wire signed [(SHIFT_WIDTH-1):0] shiftAmt
);
    localparam FIXED_BITS = 1 + INTEGER_BITS + FRACTION_BITS;
    localparam TARGET_IDX = FRACTION_BITS - 1;

    integer i;
    reg signed [31:0] highestIndex;

    always @(*) begin
        highestIndex = TARGET_IDX;
        for(i = 0; i < FIXED_BITS; i = i+1) begin
            if(inValue[i] == 1'b1) highestIndex = i;
        end
    end

    assign shiftAmt = highestIndex - TARGET_IDX;
endmodule

module BarrelShifter #(
    parameter WIDTH = 64,
    parameter SHIFT_WIDTH = 7
) (
    input  wire [WIDTH-1:0] inData,
    input  wire signed [SHIFT_WIDTH-1:0] shiftAmt,
    output wire [WIDTH-1:0] outData
);
    assign outData = (shiftAmt >= 0) ? (inData >> shiftAmt) : (inData << (-shiftAmt));
endmodule