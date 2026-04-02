module parity #(parameter D_W = 8)(
    input [D_W-1:0] pdata,
    input datav, clk, rst, par_type,//par_type=0>>evenparity
    output reg par_bit
);

always @(posedge clk or negedge rst) begin
    if(!rst) begin
        par_bit <= 0;
    end
    else if(datav) begin
        if(!par_type)
            par_bit <= ^pdata;
        else
            par_bit <= ~(^pdata);
    end
    else begin
        par_bit <= par_bit;
    end
end

endmodule
