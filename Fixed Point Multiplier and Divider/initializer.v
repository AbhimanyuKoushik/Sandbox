
module initializer #(
    parameter INTEGER_BITS = 16,
    parameter FRACTION_BITS = 16,
    parameter LOG2_LUT_SIZE = 6
) (
    input  wire [INTEGER_BITS+FRACTION_BITS:0] inValue,
    output reg  [INTEGER_BITS+FRACTION_BITS:0] outValue
);
    wire [6-1:0] index;
    assign index = inValue[FRACTION_BITS-2 : FRACTION_BITS-(6+1)];

    always @(*) begin
        case(index)
            6'd0: outValue = 33'h00001ED9F;
            6'd1: outValue = 33'h00001E99F;
            6'd2: outValue = 33'h00001E59F;
            6'd3: outValue = 33'h00001E19F;
            6'd4: outValue = 33'h00001DD9F;
            6'd5: outValue = 33'h00001D99F;
            6'd6: outValue = 33'h00001D59F;
            6'd7: outValue = 33'h00001D19F;
            6'd8: outValue = 33'h00001CD9F;
            6'd9: outValue = 33'h00001C99F;
            6'd10: outValue = 33'h00001C59F;
            6'd11: outValue = 33'h00001C19F;
            6'd12: outValue = 33'h00001BD9F;
            6'd13: outValue = 33'h00001B99F;
            6'd14: outValue = 33'h00001B59F;
            6'd15: outValue = 33'h00001B19F;
            6'd16: outValue = 33'h00001AD9F;
            6'd17: outValue = 33'h00001A99F;
            6'd18: outValue = 33'h00001A59F;
            6'd19: outValue = 33'h00001A19F;
            6'd20: outValue = 33'h000019D9F;
            6'd21: outValue = 33'h00001999F;
            6'd22: outValue = 33'h00001959F;
            6'd23: outValue = 33'h00001919F;
            6'd24: outValue = 33'h000018D9F;
            6'd25: outValue = 33'h00001899F;
            6'd26: outValue = 33'h00001859F;
            6'd27: outValue = 33'h00001819F;
            6'd28: outValue = 33'h000017D9F;
            6'd29: outValue = 33'h00001799F;
            6'd30: outValue = 33'h00001759F;
            6'd31: outValue = 33'h00001719F;
            6'd32: outValue = 33'h000016D9F;
            6'd33: outValue = 33'h00001699F;
            6'd34: outValue = 33'h00001659F;
            6'd35: outValue = 33'h00001619F;
            6'd36: outValue = 33'h000015D9F;
            6'd37: outValue = 33'h00001599F;
            6'd38: outValue = 33'h00001559F;
            6'd39: outValue = 33'h00001519F;
            6'd40: outValue = 33'h000014D9F;
            6'd41: outValue = 33'h00001499F;
            6'd42: outValue = 33'h00001459F;
            6'd43: outValue = 33'h00001419F;
            6'd44: outValue = 33'h000013D9F;
            6'd45: outValue = 33'h00001399F;
            6'd46: outValue = 33'h00001359F;
            6'd47: outValue = 33'h00001319F;
            6'd48: outValue = 33'h000012D9F;
            6'd49: outValue = 33'h00001299F;
            6'd50: outValue = 33'h00001259F;
            6'd51: outValue = 33'h00001219F;
            6'd52: outValue = 33'h000011D9F;
            6'd53: outValue = 33'h00001199F;
            6'd54: outValue = 33'h00001159F;
            6'd55: outValue = 33'h00001119F;
            6'd56: outValue = 33'h000010D9F;
            6'd57: outValue = 33'h00001099F;
            6'd58: outValue = 33'h00001059F;
            6'd59: outValue = 33'h00001019F;
            6'd60: outValue = 33'h00000FD9F;
            6'd61: outValue = 33'h00000F99F;
            6'd62: outValue = 33'h00000F59F;
            6'd63: outValue = 33'h00000F19F;
            default: outValue = 33'd0;
        endcase
    end
endmodule
