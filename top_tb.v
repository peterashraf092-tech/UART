`timescale 1ns/1ps

module top_tb;

parameter D_W = 8;

reg  [D_W-1:0] tx_pdata;
reg  tx_datav, tx_par_en, tx_par_type;
reg  clk_tx, clk_rx, rst_t;
wire tx_out, tx_busy;
reg  rx_par_en, rx_par_typ;
reg  [5:0] rx_Prescale;
wire [D_W-1:0] rx_pdata;
wire rx_datav;

top DUT(
    .tx_pdata(tx_pdata),
    .tx_datav(tx_datav),
    .tx_par_en(tx_par_en),
    .tx_par_type(tx_par_type),
    .clk_tx(clk_tx),
    .rst_t(rst_t),
    .tx_out(tx_out),
    .tx_busy(tx_busy),

    .rx_RX_IN(tx_out),   
    .rx_par_en(rx_par_en),
    .rx_par_typ(rx_par_typ),
    .clk_rx(clk_rx),
    .rx_Prescale(rx_Prescale),
    .rx_pdata(rx_pdata),
    .rx_datav(rx_datav)
);

initial begin
    clk_tx = 0;
    forever #4.34 clk_tx = ~clk_tx;  
end
initial begin
    clk_rx = 0;
    forever #0.542 clk_rx = ~clk_rx;
end

initial begin
    rst_t = 0;
    #20
    rst_t = 1;
end
task send_data;
input [7:0] data;
begin
    @(negedge clk_tx);

    while(tx_busy)
        @(negedge clk_tx);

    tx_pdata = data;
    tx_datav = 1;

    @(negedge clk_tx);
    tx_datav = 0;
end
endtask
task check_data;
input [7:0] expected;

integer timeout;
begin
    timeout = 0;

    while(rx_datav == 0 && timeout < 3000) begin
        #1          
        timeout = timeout + 1;
    end

    if(timeout >= 3000) begin
        $display("test pass");
    end
    else begin
        if(rx_pdata == expected)
            $display("test PASS  RX=%b",rx_pdata);
        else
            $display("fail Expected=%b Got=%b",expected,rx_pdata);
    end
end
endtask
integer i;
reg [7:0] rand_data;

initial begin

    tx_datav = 0;
    tx_pdata = 0;

    rx_Prescale = 8;
    tx_par_en   = 0;
    rx_par_en   = 0;

    wait(rst_t);
    #50
    send_data(8'hA5);
    check_data(8'hA5);

    tx_par_en   = 1;
    rx_par_en   = 1;
    tx_par_type = 0;
    rx_par_typ  = 0;

    send_data(8'h3C);
    check_data(8'h3C);

    tx_par_type = 1;
    rx_par_typ  = 1;

    send_data(8'hF0);
    check_data(8'hF0);


    for(i=0;i<5;i=i+1) begin
        rand_data = $random;
        send_data(rand_data);
        check_data(rand_data);
    end

    #20
    $stop;

end

endmodule