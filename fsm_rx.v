
module uart_fsm (
    input  clk,rst_n,RX_IN,strt_glitch,stp_err,par_err,
    input  [3:0] bit_cnt,       
    input  [5:0] edge_cnt,      
    input  [5:0] Prescale,   
    
    output reg  strt_chk_en,stp_chk_en,par_chk_en,deser_en,data_valid,
    output reg  enable
);
localparam IDLE   = 3'b000,
           //START1  = 3'b001,
           START  = 3'b001,
           DATA   = 3'b010,
           PARITY = 3'b011,
           STOP   = 3'b100,
           VALID  = 3'b101;

reg [2:0] current_state, next_state;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) 
    current_state <= IDLE;
    else 
    current_state <= next_state;
end

always @(*) begin
    next_state = current_state;
    case (current_state)
        IDLE: begin
            if (RX_IN == 1'b0) 
            next_state = START;
            else
            next_state = IDLE;
        end

        //  START1:
        //  next_state=START;


        START: begin
            if (bit_cnt == 0 && edge_cnt == (Prescale >> 1)) begin
                if (strt_glitch) 
                next_state = IDLE; 
                else             
                next_state = START;
            end
            else if (bit_cnt == 1) 
            next_state = DATA;
        end

        DATA: begin
            if (bit_cnt == 9) 
            next_state = PARITY; 
        end

        PARITY: begin
            if (bit_cnt == 10) 
            next_state = STOP;
        end

        STOP: begin
            if (bit_cnt == 11 && edge_cnt == (Prescale >> 1)) begin
                if (stp_err) 
                next_state = IDLE; 
                else         
                next_state = VALID;
            end
        end

        VALID: begin
            next_state = IDLE;
        end

        default: next_state = IDLE;
    endcase
end
always @(*) begin
    enable      = (current_state != IDLE);
    strt_chk_en = 0;
    stp_chk_en  = 0;
    par_chk_en  = 0;
    deser_en    = 0;
    data_valid  = 0;

    case (current_state)
        START:  strt_chk_en = (edge_cnt == (Prescale >> 1));
        DATA:   deser_en    = (edge_cnt == (Prescale >> 1));
        PARITY: par_chk_en  = (edge_cnt == (Prescale >> 1));
        STOP:   stp_chk_en  = (edge_cnt == (Prescale >> 1));
        VALID:  data_valid  = 1'b1;
    endcase
end

endmodule