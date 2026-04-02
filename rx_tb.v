
`timescale 1ns/1ps

module UART_RX_tb();

    reg clk;
    reg rst_n;
    reg RX_IN;
    reg [5:0] Prescale;
    reg PAR_EN;
    reg PAR_TYP;
    
    wire [7:0] P_DATA;
    wire data_valid;

    reg [7:0] test_data;
    integer i;

    UART_RX uut (
        .clk(clk),
        .rst_n(rst_n),
        .RX_IN(RX_IN),
        .Prescale(Prescale),
        .PAR_EN(PAR_EN),
        .PAR_TYP(PAR_TYP),
        .P_DATA(P_DATA),
        .data_valid(data_valid)
    );

    always #5 clk = ~clk;

    task send_uart(input [7:0] data, input parity_type);
        reg p_bit;
        begin
            p_bit = (parity_type == 0) ? ^data : ~(^data); 
            
            RX_IN = 0;
            #(Prescale * 10);

            for (i = 0; i < 8; i = i + 1) begin
            RX_IN = data[i];
            #(Prescale * 10);
            end

            RX_IN = p_bit;
            #(Prescale * 10);

            RX_IN = 1;
            #(Prescale * 10);
        end
    endtask

    reg found_valid;

    initial begin
        clk = 0;
        rst_n = 0;
        RX_IN = 1;         
        Prescale = 16;     
        PAR_EN = 1;
        PAR_TYP = 0;       // even
        test_data = 8'b1110_0011; 
        found_valid=0;

        #20 rst_n = 1;
        #20

        send_uart(test_data, PAR_TYP);

       for (i = 0; i < 2000 && !found_valid; i = i + 1) begin
            @(posedge clk);
            if (data_valid) begin
                found_valid = 1;
            end
        end

       
        if (found_valid) begin
            #1
            if (P_DATA === test_data) begin
                $display("the test passed   pdata=%b   testdata=%b  ", P_DATA, test_data);
            end else begin
                $display("the test failed   pdata=%b   testdata=%b  ", P_DATA, test_data);
            end
        end 
        else begin
            $display(" ERROR ");
        end

        #100;
        $display(" test finshed ");
        $stop;
    end

endmodule