module tx #(parameter D_W = 8)(
    input [D_W-1:0] pdata_tx,
    input datav_tx, par_en_tx, par_type_tx, clk_tx, rst_tx,
    output tx_out_tx, busy_tx
);

wire serdata_tx;
wire sr_done_tx;
wire par_bit_tx;
wire [1:0] sel_tx;
wire ser_en_wire;

assign ser_en_wire = (sel_tx == 2'b10);

serializer #(.D_W(D_W)) tx1 (
    .pdata(pdata_tx),
    .ser_en(ser_en_wire),
    .datav(datav_tx),
    .clk(clk_tx),
    .rst(rst_tx),
    .serdata(serdata_tx),
    .sr_done(sr_done_tx)
);

parity tx2 (
    .pdata(pdata_tx),
    .datav(datav_tx),
    .clk(clk_tx),
    .rst(rst_tx),
    .par_type(par_type_tx),
    .par_bit(par_bit_tx)
);

mux tx3 (
    .sel(sel_tx),
    .ser_data_m(serdata_tx),
    .par_bit_m(par_bit_tx),
    .tx_out(tx_out_tx)  
);

fsm tx4 (
    .par_en(par_en_tx),
    .datav(datav_tx),
    .sr_done(sr_done_tx),
    .clk(clk_tx),
    .rst(rst_tx),
    .sel_f(sel_tx),
    .busy(busy_tx)
);

endmodule
