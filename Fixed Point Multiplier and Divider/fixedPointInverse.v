module fixedPointInverse #(
    parameter INTEGER_BITS  = 16,
    parameter FRACTION_BITS = 16,
    parameter LOG2_LUT_SIZE = 10
) (
    input  wire clk,
    input  wire reset,
    input  wire [INTEGER_BITS+FRACTION_BITS:0] inValue,
    output wire [INTEGER_BITS+FRACTION_BITS:0] outValue,
    output wire done
);
    localparam FIXED_BITS = 1 + INTEGER_BITS + FRACTION_BITS;

    wire [FIXED_BITS-1:0] initialGuess;

    initializer #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .LOG2_LUT_SIZE(LOG2_LUT_SIZE)
    ) inst (
        .inValue(inValue), 
        .outValue(initialGuess)
    );

    reg  [FIXED_BITS-1:0] currentGuess;
    reg  [FIXED_BITS-1:0] prevInValue;
    reg  [1:0] iterCount;
    
    wire [FIXED_BITS-1:0] nextGuess;
    wire [FIXED_BITS-1:0] normalizedSubResult;

    wire [(2*FIXED_BITS)-1:0] nextGuessUnnormalized;
    wire [(2*FIXED_BITS)-1:0] subtractorResult;
    wire [(2*FIXED_BITS)-1:0] multiplierResult;
    wire [(2*FIXED_BITS)-1:0] twoValue;
    
    fixedPointMultiplier #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) fpMulInst (
        .in1(currentGuess),
        .in2(inValue),
        .out(multiplierResult)
    );

    assign twoValue = 1'b1 << (2 * FRACTION_BITS + 1);

    pureFixedPointSubtractor #(
        .INTEGER_BITS(2*INTEGER_BITS + 1),
        .FRACTION_BITS(2*FRACTION_BITS)
    ) fpAddInst (
        .in1(twoValue),
        .in2(multiplierResult),
        .out(subtractorResult)
    );

    assign normalizedSubResult = subtractorResult[FIXED_BITS+FRACTION_BITS-1 : FRACTION_BITS];

    fixedPointMultiplier #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) fpMulInst2 (
        .in1(currentGuess),
        .in2(normalizedSubResult),
        .out(nextGuessUnnormalized)
    );

    assign nextGuess = nextGuessUnnormalized[FIXED_BITS+FRACTION_BITS-1 : FRACTION_BITS];
    
    always @(posedge clk) begin
        if(reset) begin
            prevInValue  <= 0;
            currentGuess <= 0;
            iterCount    <= 0;
        end
        else begin
            prevInValue  <= inValue;
            if (prevInValue != inValue) begin
                currentGuess <= initialGuess;
                iterCount   <= 0;
            end else begin
                currentGuess <= nextGuess;
                if (iterCount < 3) iterCount <= iterCount + 1;
            end
        end
    end

    assign outValue = currentGuess;
    assign done = (iterCount == 3); 
endmodule

module pureFixedPointSubtractor #(
    parameter INTEGER_BITS  = 16,
    parameter FRACTION_BITS = 16
) (
    input  wire [INTEGER_BITS+FRACTION_BITS:0] in1,
    input  wire [INTEGER_BITS+FRACTION_BITS:0] in2,  
    output wire [INTEGER_BITS+FRACTION_BITS:0] out
);
    assign out = in1 - in2;
endmodule