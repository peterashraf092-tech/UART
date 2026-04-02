
module strt_check (
    input  wire clk,rst_n,strt_chk_en,RX_IN,   
    output reg  strt_glitch   
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        strt_glitch <= 1'b0;
    end
    else if (strt_chk_en) begin
        if (RX_IN == 1'b1) begin
            strt_glitch <= 1'b1; 
        end
        else begin
            strt_glitch <= 1'b0;  
        end
    end
    else begin
        strt_glitch <= 1'b0;
    end
end

endmodule