// UART Receiver Top Module
module UART_RX (
    input  wire       CLK,        // UART RX Clock [cite: 39]
    input  wire       RST,        // Asynchronous active low reset [cite: 39, 50]
    input  wire       RX_IN,      // Serial Data In [cite: 39]
    input  wire [5:0] Prescale,   // Oversampling Prescale (8, 16, or 32) [cite: 39, 42]
    input  wire       PAR_EN,     // Parity Enable [cite: 39, 52]
    input  wire       PAR_TYP,    // Parity Type (0: Even, 1: Odd) [cite: 39, 54, 55]
    output reg  [7:0] P_DATA,     // Parallel Data Out [cite: 39]
    output reg        data_valid, // Data Valid pulse [cite: 39, 47]
    output reg        Parity_Error, // Parity error flag [cite: 39, 44]
    output reg        Stop_Error    // Stop bit error flag [cite: 39, 45]
);

// Internal Signals
reg [3:0] state, next_state;
reg [3:0] bit_cnt;
reg [5:0] edge_cnt;
reg [7:0] rx_shift_reg;
wire      sampled_bit;
reg       par_chk_en, strt_chk_en, stp_chk_en, deser_en, dat_samp_en;

// FSM States
localparam IDLE   = 4'b0000,
           START  = 4'b0001,
           DATA   = 4'b0010,
           PARITY = 4'b0011,
           STOP   = 4'b0100,
           VALID  = 4'b0101;

// Data Sampling Logic: Samples at the middle of the bit period [cite: 139]
// For simplicity in this block, we take the middle sample.
assign sampled_bit = RX_IN; 

// FSM & Control Logic [cite: 162]
always @(posedge CLK or negedge RST) begin
    if (!RST) state <= IDLE;
    else      state <= next_state;
end

always @(*) begin
    next_state = state;
    dat_samp_en = 0;
    deser_en = 0;
    strt_chk_en = 0;
    par_chk_en = 0;
    stp_chk_en = 0;

    case (state)
        IDLE: begin
            if (RX_IN == 0) next_state = START; // Detect Start Bit [cite: 58]
        end
        START: begin
            dat_samp_en = 1;
            if (edge_cnt == Prescale - 1) next_state = DATA;
        end
        DATA: begin
            dat_samp_en = 1;
            if (edge_cnt == Prescale - 1) begin
                deser_en = 1;
                if (bit_cnt == 7) 
                    next_state = PAR_EN ? PARITY : STOP;
            end
        end
        PARITY: begin
            dat_samp_en = 1;
            par_chk_en = 1;
            if (edge_cnt == Prescale - 1) next_state = STOP;
        end
        STOP: begin
            dat_samp_en = 1;
            stp_chk_en = 1;
            if (edge_cnt == Prescale - 1) next_state = VALID;
        end
        VALID: begin
            next_state = IDLE;
        end
    endcase
end

// Counters and Registers
always @(posedge CLK or negedge RST) begin
    if (!RST) begin
        edge_cnt <= 0;
        bit_cnt <= 0;
        rx_shift_reg <= 0;
        P_DATA <= 0;
        data_valid <= 0;
        Parity_Error <= 0;
        Stop_Error <= 0;
    end else begin
        if (dat_samp_en) begin
            if (edge_cnt == Prescale - 1) begin
                edge_cnt <= 0;
                if (state == DATA) bit_cnt <= bit_cnt + 1;
            end else begin
                edge_cnt <= edge_cnt + 1;
            end
        end else begin
            edge_cnt <= 0;
            bit_cnt <= 0;
        end

        // Deserializer [cite: 176]
        if (deser_en) rx_shift_reg <= {sampled_bit, rx_shift_reg[7:1]};

        // Error Checking and Output [cite: 47, 48]
        if (state == VALID) begin
            // Parity Check [cite: 44]
            if (PAR_EN) 
                Parity_Error <= (PAR_TYP == 0) ? (^rx_shift_reg != sampled_bit) : (^rx_shift_reg == sampled_bit);
            
            // Stop Check [cite: 45]
            Stop_Error <= (sampled_bit != 1);

            if (!Parity_Error && !Stop_Error) begin
                P_DATA <= rx_shift_reg;
                data_valid <= 1;
            end
        end else begin
            data_valid <= 0;
        end
    end
end
endmodule