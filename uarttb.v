`timescale 1ns/1ps

module UART_RX_TB();

    reg CLK, RST, RX_IN, PAR_EN, PAR_TYP;
    reg [5:0] Prescale;
    wire [7:0] P_DATA;
    wire data_valid, Parity_Error, Stop_Error;

    // Clock Generation: 921.6 KHz for Prescale 8 [cite: 182]
    // Period approx 1085ns
    always #542.5 CLK = ~CLK;

    UART_RX dut (
        .CLK(CLK), .RST(RST), .RX_IN(RX_IN), .Prescale(Prescale),
        .PAR_EN(PAR_EN), .PAR_TYP(PAR_TYP), .P_DATA(P_DATA),
        .data_valid(data_valid), .Parity_Error(Parity_Error), .Stop_Error(Stop_Error)
    );

    // Task to send one UART Frame [cite: 62]
    task send_frame(input [7:0] data, input p_en, input p_typ);
        integer i;
        reg parity;
        begin
            parity = (p_typ == 0) ? ^data : ~^data; // Even/Odd calculation
            
            // Start Bit [cite: 58]
            RX_IN = 0; repeat(Prescale) @(posedge CLK);
            
            // Data Bits (LSB first) [cite: 59]
            for (i=0; i<8; i=i+1) begin
                RX_IN = data[i]; repeat(Prescale) @(posedge CLK);
            end
            
            // Parity Bit [cite: 60, 76]
            if (p_en) begin
                RX_IN = parity; repeat(Prescale) @(posedge CLK);
            end
            
            // Stop Bit [cite: 61]
            RX_IN = 1; repeat(Prescale) @(posedge CLK);
        end
    endtask

    initial begin
        // Initialize
        CLK = 0; RST = 0; RX_IN = 1; Prescale = 8;
        PAR_EN = 1; PAR_TYP = 0; // Even Parity
        
        #100 RST = 1;
        #100;

        // Test Case 1: Valid Frame 0xA5 [cite: 135]
        $display("Test 1: Sending 0xA5, Even Parity...");
        send_frame(8'hA5, 1, 0);
        @(posedge data_valid);
        if (P_DATA == 8'hA5) $display("PASS: Data Correct");
        else $display("FAIL: Data Mismatch %h", P_DATA);

        // Test Case 2: Consequent Frame 0xF3 [cite: 119, 136]
        $display("Test 2: Sending 0xF3, Even Parity...");
        send_frame(8'hF3, 1, 0);
        @(posedge data_valid);
        if (P_DATA == 8'hF3) $display("PASS: Data Correct");
        else $display("FAIL: Data Mismatch %h", P_DATA);

        #1000 $finish;
    end
endmodule