 `timescale 1ns/1ps
module tx_tb #(parameter D_W = 8);
reg [D_W-1:0] pdata_tb;
reg datav_tb, par_en_tb, par_type_tb, clk_tb, rst_tb;
wire tx_out_tb, busy_tb;

tx dut(
    .pdata_tx(pdata_tb),
    .datav_tx(datav_tb),
    .par_en_tx(par_en_tb),
    .clk_tx(clk_tb),
    .rst_tx(rst_tb),
    .par_type_tx(par_type_tb),
    .tx_out_tx(tx_out_tb),
    .busy_tx(busy_tb)
);

always #5 clk_tb = ~clk_tb;

initial begin
    clk_tb = 0;
    rst_tb = 0;
    par_en_tb = 1;
    par_type_tb = 1; 
    datav_tb = 0;
    pdata_tb = 8'b0110_1100;
    #10
    rst_tb = 1;
    #10
    datav_tb = 1;
    #10
    datav_tb = 0;
    #10
    if(tx_out_tb==0 && busy_tb==1) $display("test 1 passed"); else $display("test 1 failed");
    #10
    if(tx_out_tb==0 && busy_tb==1) $display("test 2 passed"); else $display("test 2 failed");
    #10
    if(tx_out_tb==0 && busy_tb==1) $display("test 3 passed"); else $display("test 3 failed");
    #10
    if(tx_out_tb==1 && busy_tb==1) $display("test 4 passed"); else $display("test 4 failed");
    #10
    if(tx_out_tb==1 && busy_tb==1) $display("test 5 passed"); else $display("test 5 failed");
    #10
    if(tx_out_tb==0 && busy_tb==1) $display("test 6 passed"); else $display("test 6 failed");
    #10
    if(tx_out_tb==1 && busy_tb==1) $display("test 7 passed"); else $display("test 7 failed");
    #10
    if(tx_out_tb==1 && busy_tb==1) $display("test 8 passed"); else $display("test 8 failed");
    #10
    if(tx_out_tb==0 && busy_tb==1) $display("test 9 passed"); else $display("test 9 failed");
    #10
    if(tx_out_tb==1 && busy_tb==1) $display("test 10 passed"); else $display("test 10 failed");
    #10
    #10
    if(tx_out_tb==1 && busy_tb==0) $display("test 11 passed"); else $display("test 11 failed");
    #10
    $stop;
end
endmodule