
module UART_RX (
    input    clk,rst_n,RX_IN,PAR_EN,PAR_TYP,       
    input    [5:0] Prescale,      
    output   [7:0] P_DATA,
    output   data_valid
);
    wire       enable;
    wire [5:0] edge_cnt;
    wire [3:0] bit_cnt;
    wire       strt_chk_en, strt_glitch;
    wire       stp_chk_en, stp_err;
    wire       par_chk_en, par_err;
    wire       deser_en;

    edge_bit_counter u_counter (
        .clk      (clk),
        .rst_n    (rst_n),
        .enable   (enable),
        .Prescale (Prescale),
        .edge_cnt (edge_cnt),
        .bit_cnt  (bit_cnt)
    );

    uart_fsm u_fsm (
        .clk         (clk),
        .rst_n       (rst_n),
        .RX_IN       (RX_IN),
        .strt_glitch (strt_glitch),
        .stp_err     (stp_err),
        .par_err     (par_err),
        .bit_cnt     (bit_cnt),
        .edge_cnt    (edge_cnt),
        .Prescale    (Prescale),
        .strt_chk_en (strt_chk_en),
        .stp_chk_en  (stp_chk_en),
        .par_chk_en  (par_chk_en),
        .deser_en    (deser_en),
        .data_valid  (data_valid),
        .enable      (enable)
    );

    strt_check u_strt_check (
        .clk         (clk),
        .rst_n       (rst_n),
        .strt_chk_en (strt_chk_en),
        .RX_IN       (RX_IN),
        .strt_glitch (strt_glitch)
    );

    deserializer u_deserializer (
        .clk      (clk),
        .rst_n    (rst_n),
        .deser_en (deser_en),
        .RX_IN    (RX_IN),
        .P_DATA   (P_DATA)
    );

    parity_check u_parity_check (
        .clk        (clk),
        .rst_n      (rst_n),
        .par_chk_en (par_chk_en),
        .PAR_TYP    (PAR_TYP),
        .PAR_EN     (PAR_EN),
        .RX_IN      (RX_IN),
        .P_DATA     (P_DATA),
        .par_err    (par_err)
    );

    stp_check u_stp_check (
        .clk        (clk),
        .rst_n      (rst_n),
        .stp_chk_en (stp_chk_en),
        .RX_IN      (RX_IN),
        .stp_err    (stp_err)
    );

endmodule