module fir_sym_pipelined #(
    parameter integer INTEGER_BITS = 2,
    parameter integer FRACTION_BITS = 14,
    parameter integer NUM_TAPS = 100
) (
    input  wire clk,
    input  wire reset,
    
    input  wire signed [INTEGER_BITS+FRACTION_BITS : 0] inputSignalValue,
    output reg  signed [INTEGER_BITS+FRACTION_BITS : 0] outputSignalValue,
    output reg  outputReady
);

    localparam DATA_WIDTH = INTEGER_BITS + FRACTION_BITS + 1;
    localparam PRE_ADD_WIDTH = DATA_WIDTH + 1; 
    localparam PRODUCT_WIDTH = PRE_ADD_WIDTH + DATA_WIDTH;
    
    localparam GUARD_BITS = $clog2(NUM_TAPS / 2);
    localparam ACCUM_WIDTH = PRODUCT_WIDTH + GUARD_BITS;
    localparam COUNTER_BITS = $clog2(NUM_TAPS / 2);
    
    reg signed [DATA_WIDTH-1 : 0] storedSignalValues [0 : NUM_TAPS-1];
    reg signed [ACCUM_WIDTH-1 : 0] internalAccumulator;

    wire [COUNTER_BITS-1 : 0] counterState;
    wire macDone;

    // ----------------------------------------------------
    // ROM Instantiation
    // ----------------------------------------------------
    wire signed [DATA_WIDTH-1 : 0] hValue_from_rom;

    coeff_rom u_h_rom (
        .addr(counterState),
        .data(hValue_from_rom)
    );

    Counter #(
        .COUNTER_BITS(COUNTER_BITS),
        .MAX_COUNT((NUM_TAPS / 2) - 1) 
    ) counter_inst (
        .clk(clk),
        .reset(reset),
        .counterState(counterState),
        .isMax(macDone)
    );

    wire signed [PRE_ADD_WIDTH-1 : 0] preAddResult;
    assign preAddResult = storedSignalValues[counterState] + storedSignalValues[NUM_TAPS - 1 - counterState];

    reg signed [PRE_ADD_WIDTH-1 : 0] preAddReg;
    reg signed [DATA_WIDTH-1 : 0]    hReg;
    reg                              macDoneStage1;
    
    wire signed [PRODUCT_WIDTH-1 : 0] product;
    assign product = preAddReg * hReg;

    reg signed [PRODUCT_WIDTH-1 : 0] productReg;
    reg                              macDoneStage2;
    
    wire signed [ACCUM_WIDTH-1 : 0] currentSum;
    assign currentSum = internalAccumulator + productReg;

    integer i;

    always @(posedge clk) begin
        if (reset) begin
            internalAccumulator <= 0;
            outputReady <= 0;
            outputSignalValue <= 0;
            preAddReg <= 0;
            hReg <= 0;
            productReg <= 0;
            macDoneStage1 <= 0;
            macDoneStage2 <= 0;
            for(i = 0; i < NUM_TAPS; i = i + 1) begin
                storedSignalValues[i] <= 0;
            end
        end
        
        else begin
            // Pipeline Stage Updates
            preAddReg     <= preAddResult;
            hReg          <= hValue_from_rom; // Fed directly from instantiated ROM
            macDoneStage1 <= macDone;
            
            productReg    <= product;
            macDoneStage2 <= macDoneStage1;

            if (macDone) begin
                storedSignalValues[0] <= inputSignalValue;
                for(i = 1; i < NUM_TAPS; i = i + 1) begin
                    storedSignalValues[i] <= storedSignalValues[i-1];
                end
            end
            
            if (macDoneStage2) begin
                outputSignalValue <= currentSum[FRACTION_BITS + DATA_WIDTH - 1 : FRACTION_BITS];
                outputReady <= 1'b1;
                internalAccumulator <= 0; 
            end
            
            else begin
                internalAccumulator <= currentSum;
                outputReady <= 1'b0;
            end
        end
    end

endmodule

module Counter #(
    parameter integer COUNTER_BITS = 7,
    parameter integer MAX_COUNT = 49
) (
    input wire clk,
    input wire reset,
    
    output wire [COUNTER_BITS-1:0] counterState,
    output wire isMax
);
    reg [COUNTER_BITS-1:0] currentState;

    always @(posedge clk) begin
        if (reset) begin
            currentState <= 0;
        end else begin
            if (currentState == MAX_COUNT) begin
                currentState <= 0;
            end else begin
                currentState <= currentState + 1;
            end
        end
    end

    assign counterState = currentState;
    assign isMax = (currentState == MAX_COUNT);
endmodule