// Auto-generated FIR coefficients ROM (Symmetric Folded)
// Cutoff: 1000Hz, FS: 100000Hz

module coeff_rom (
    input  wire [5:0]  addr, // 0 to 49 needs 6 bits
    output reg signed [16:0] data
);

    always @(*) begin
        case(addr)
            6'd0: data = 17'h00000;
            6'd1: data = 17'h00001;
            6'd2: data = 17'h00002;
            6'd3: data = 17'h00003;
            6'd4: data = 17'h00004;
            6'd5: data = 17'h00005;
            6'd6: data = 17'h00006;
            6'd7: data = 17'h00008;
            6'd8: data = 17'h0000b;
            6'd9: data = 17'h0000d;
            6'd10: data = 17'h00010;
            6'd11: data = 17'h00014;
            6'd12: data = 17'h00018;
            6'd13: data = 17'h0001d;
            6'd14: data = 17'h00023;
            6'd15: data = 17'h00029;
            6'd16: data = 17'h0002f;
            6'd17: data = 17'h00037;
            6'd18: data = 17'h0003f;
            6'd19: data = 17'h00048;
            6'd20: data = 17'h00052;
            6'd21: data = 17'h0005c;
            6'd22: data = 17'h00067;
            6'd23: data = 17'h00072;
            6'd24: data = 17'h0007e;
            6'd25: data = 17'h0008b;
            6'd26: data = 17'h00098;
            6'd27: data = 17'h000a5;
            6'd28: data = 17'h000b3;
            6'd29: data = 17'h000c1;
            6'd30: data = 17'h000cf;
            6'd31: data = 17'h000dd;
            6'd32: data = 17'h000eb;
            6'd33: data = 17'h000f9;
            6'd34: data = 17'h00107;
            6'd35: data = 17'h00115;
            6'd36: data = 17'h00122;
            6'd37: data = 17'h0012f;
            6'd38: data = 17'h0013b;
            6'd39: data = 17'h00147;
            6'd40: data = 17'h00152;
            6'd41: data = 17'h0015c;
            6'd42: data = 17'h00165;
            6'd43: data = 17'h0016d;
            6'd44: data = 17'h00174;
            6'd45: data = 17'h0017a;
            6'd46: data = 17'h0017f;
            6'd47: data = 17'h00182;
            6'd48: data = 17'h00185;
            6'd49: data = 17'h00186;
            default: data = 17'h00000;
        endcase
    end
endmodule
