module serializer #(parameter D_W = 8)(
    input [D_W-1:0] pdata,
    input ser_en, clk, rst, datav,
    output reg sr_done,
    output reg serdata
);
reg [$clog2(D_W)-1:0] count;
reg [D_W-1:0] shift_reg;

always@(posedge clk or negedge rst)
begin
    if(!rst) begin
        sr_done <= 0;
        serdata <= 0;
        count <= 'b0;
        shift_reg <= 'b0;
    end
    else if(datav) begin
        shift_reg <= pdata;
        count <= 'b0;
        sr_done <= 0;
    end
    else if (ser_en) begin
        serdata <= shift_reg[count];
        count <= count + 1'b1;
        if(count == { $clog2(D_W){1'b1} })
            sr_done <= 1'b1;
        else
            sr_done <= 1'b0;
    end
    else begin
        sr_done <= 1'b0;
    end
end
endmodule