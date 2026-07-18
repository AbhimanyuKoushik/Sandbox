module de10_nano_top (
    input wire FPGA_CLK1_50,
    input wire [1:0] KEY
);

    wire clk = FPGA_CLK1_50;
    wire reset = ~KEY[0]; 
    
    (* keep *) wire [16:0] test_signal;
    (* keep *) wire [16:0] filtered_signal;
    (* keep *) wire        sample_sync;

    // Instantiate the hidden data generator
    datagen u_source (
        .clk            (clk),
        .reset          (reset),
        .next_sample_en (sample_sync), // Feed back the sync pulse
        .signal_out     (test_signal)
    );

    // Instantiate the FIR Filter
    fir_sym_pipelined #(
        .INTEGER_BITS(2),
        .FRACTION_BITS(14),
        .NUM_TAPS(100)
    ) u_fir (
        .clk               (clk),
        .reset             (reset),
        .inputSignalValue  (test_signal),
        .outputSignalValue (filtered_signal),
        .outputReady       (sample_sync) // Sync pulse triggers next sample
    );

endmodule
