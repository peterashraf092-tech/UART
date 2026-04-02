
module deserializer (
    input clk,rst_n,deser_en,RX_IN,         
    output reg  [7:0] P_DATA  
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        P_DATA <= 8'b0;
    end
    else if (deser_en) begin
        P_DATA <= {RX_IN, P_DATA[7:1]};
    end
end

endmodule