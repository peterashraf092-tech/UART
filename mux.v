module mux(
    input [1:0] sel,
    input ser_data_m,
    input par_bit_m,
    output reg tx_out
);

always @(*) begin
    case(sel)
        2'b00: tx_out = 1'b0;
        2'b01: tx_out = 1'b1;
        2'b10: tx_out = ser_data_m;
        2'b11: tx_out = par_bit_m;
        default: tx_out = 1'b1;
    endcase
end

endmodule
