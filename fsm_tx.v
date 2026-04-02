module fsm(
    input par_en, datav, sr_done, clk, rst,
    output reg [1:0] sel_f,
    output reg busy
);
reg [2:0] current_state, next_state;
localparam IDLE   = 3'b000;
localparam START1  = 3'b001;
localparam START = 3'b010;
localparam DATA   = 3'b011;
localparam PARITY = 3'b100;
localparam STOP   = 3'b101;

always@(posedge clk or negedge rst)
begin
    if(!rst)
        current_state <= IDLE;
    else
        current_state <= next_state;
end

always @(*) 
begin
    next_state = current_state;
    sel_f = 2'b01;
    busy = 1'b0;
    case(current_state)
        IDLE: begin
            busy = 0;
            sel_f = 2'b01;
            if(datav) next_state = START1;
        end

        START1:begin
            next_state=START;
        end
            START1:begin
            next_state=START;
            end

        START: begin
            next_state = DATA;
            sel_f = 2'b00;
            busy = 1'b1;
        end
        DATA: begin
            sel_f = 2'b10;
            busy = 1'b1;
            if (sr_done) begin
                if(par_en) next_state = PARITY;
                else next_state = STOP;
            end
        end
        PARITY: begin
            next_state = STOP;
            sel_f = 2'b11;
            busy = 1'b1;
        end
        STOP: begin
            next_state = IDLE;
            sel_f = 2'b01;
            busy = 1'b1;
        end
        default: begin
            next_state = IDLE;
            sel_f = 2'b01;
            busy = 1'b0;
        end
    endcase  
end
endmodule