module edge_bit_counter (
    input         clk, rst_n, enable,                       
    input   [5:0] Prescale,    
    output reg  [5:0] edge_cnt,      
    output reg  [3:0] bit_cnt       
);



always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        edge_cnt <= 6'b0;
    end
    else if (enable) begin
        if (edge_cnt == (Prescale - 1)) begin
            edge_cnt <= 6'b0; 
        end
        else begin
            edge_cnt <= edge_cnt + 1'b1;
        end
    end
    else begin
        edge_cnt <= 6'b0; 
    end
end
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        bit_cnt <= 4'b0;
    end
    else if (enable) begin
        if (edge_cnt == (Prescale - 1)) begin
            bit_cnt <= bit_cnt + 1'b1;
        end
    end
    else begin
        bit_cnt <= 4'b0; 
    end
end

endmodule