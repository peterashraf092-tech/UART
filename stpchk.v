
module stp_check (
    input  wire clk,rst_n,stp_chk_en,RX_IN,      
    output reg  stp_err    
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        stp_err <= 1'b0;
    end
    else if (stp_chk_en) begin
        if (RX_IN == 1'b0) begin
            stp_err <= 1'b1;  
        end
        else begin
            stp_err <= 1'b0;  
        end
    end
    else begin
        stp_err <= 1'b0;
    end
end

endmodule