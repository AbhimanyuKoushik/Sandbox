`include "config.vh"

module tb_Divider;

    localparam INTEGER_BITS  = `INTEGER_BITS;
    localparam FRACTION_BITS = `FRACTION_BITS;
    localparam LOG2_LUT_SIZE = `LOG2_LS;
    localparam FIXED_BITS    = 1 + INTEGER_BITS + FRACTION_BITS;

    reg  clk;
    reg  reset;
    reg  [FIXED_BITS-1:0] in1;
    reg  [FIXED_BITS-1:0] in2;
    wire [FIXED_BITS-1:0] out;
    wire divByZero;
    wire done;

    integer inFile;
    integer outFile;
    integer scanStatus;
    reg signed [63:0] fileNum;
    reg signed [63:0] fileDen;

    fixedPointDivider #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .LOG2_LUT_SIZE(LOG2_LUT_SIZE)
    ) uut (
        .clk(clk),
        .reset(reset),
        .in1(in1),
        .in2(in2),
        .out(out),
        .divByZero(divByZero),
        .done(done)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task execute_division;
        input signed [63:0] numInt;
        input signed [63:0] denInt;
        
        reg signed [FIXED_BITS-1:0] numFixedP;
        reg signed [FIXED_BITS-1:0] denFixedP;

        begin
            numFixedP = numInt <<< FRACTION_BITS;
            denFixedP = denInt <<< FRACTION_BITS;
            
            @(negedge clk); 
            in1 = numFixedP;
            in2 = denFixedP; 
            reset = 1; 
            
            repeat(2) @(negedge clk);
            reset = 0; 
            
            wait(done == 1'b1);
            @(negedge clk);
            
            if (divByZero) begin
                $fwrite(outFile, "%016X %016X 0 1\n", numInt, denInt);
            end else begin
                $fwrite(outFile, "%016X %016X %H 0\n", numInt, denInt, out);
            end
        end
    endtask

    initial begin
        inFile = $fopen("testcases.hex", "r");
        outFile = $fopen("results.hex", "w"); 
        
        while (!$feof(inFile)) begin
            scanStatus = $fscanf(inFile, "%h %h\n", fileNum, fileDen);
            if (scanStatus == 2) begin
                execute_division(fileNum, fileDen);
            end
        end

        $fclose(inFile);
        $fclose(outFile); 
        $finish;
    end
endmodule