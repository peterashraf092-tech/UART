
module parity_check (
    input        clk,rst_n,par_chk_en,PAR_TYP, PAR_EN,RX_IN,        
    input  [7:0] P_DATA,    
    output reg  par_err        
);

reg calc_parity;
always @(*) begin
    if (PAR_TYP == 1'b0) begin
        calc_parity = ^P_DATA; 
    end
    else begin
        calc_parity = ~(^P_DATA);
    end
end
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        par_err <= 1'b0;
    end
    else if (PAR_EN && par_chk_en) begin
        if (RX_IN != calc_parity) begin
            par_err <= 1'b1;
        end
        else begin
            par_err <= 1'b0;
        end
    end
    else begin
        par_err <= 1'b0;
    end
end

endmodule