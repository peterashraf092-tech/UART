module top#(parameter D_W = 8)(
    //tx
    input [D_W-1:0] tx_pdata,
    input tx_datav, tx_par_en, tx_par_type, clk_tx, rst_t,
    output tx_out, tx_busy,
    //rx
    input rx_RX_IN,rx_par_en,rx_par_typ,clk_rx,
    input [5:0] rx_Prescale,
    output [D_W-1:0] rx_pdata,
    output rx_datav
);

tx tt1(
    .pdata_tx(tx_pdata),
    .datav_tx(tx_datav),
    .par_en_tx(tx_par_en),
    .par_type_tx(tx_par_type),
    .clk_tx(clk_tx),
    .rst_tx(rst_t),
    .tx_out_tx(tx_out),
    .busy_tx(tx_busy)
);

UART_RX tt2(
    .clk(clk_rx),
    .rst_n(rst_t),
    .RX_IN(rx_RX_IN),
    .PAR_EN(rx_par_en),
    .PAR_TYP(rx_par_typ),
    .Prescale(rx_Prescale),
    .P_DATA(rx_pdata),
    .data_valid(rx_datav)
);

endmodule