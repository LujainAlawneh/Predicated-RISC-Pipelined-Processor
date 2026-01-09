module MEM_WB_Buffer(
input wire clk,
input wire reset,

input wire [31:0] ALUOut,
input wire [31:0] MemData,
input wire [31:0] PC_plus1,   
input wire [4:0] Rd,
input wire RpVal,
input wire RegWrite,
input wire WBsel,
input wire RegDst,            
input wire IsRp,

output reg [31:0] ALUOut_out,
output reg [31:0] MemData_out,
output reg [31:0] PC_plus1_out,   
output reg [4:0] Rd_out,
output reg RegWrite_out,
output reg WBsel_out,
output reg RegDst_out, 
output reg RpVal_out,
output reg IsRp_out             
);

always @(posedge clk or posedge reset) begin
    if(reset) begin
        ALUOut_out <= 32'b0;
        MemData_out <= 32'b0;
        PC_plus1_out <= 32'b0;   
        Rd_out <= 5'b0;
        RegWrite_out <= 1'b0;
        WBsel_out <= 1'b0;
        RegDst_out <= 1'b0;   
        IsRp_out <= 1'b0;   
        RpVal_out <= 1'b0;
    end else begin
        ALUOut_out <= ALUOut;
        MemData_out <= MemData;
        PC_plus1_out <= PC_plus1;  
        Rd_out <= Rd;
        RegWrite_out <= RegWrite;
        WBsel_out <= WBsel;
        RegDst_out <= RegDst;   
        IsRp_out <= IsRp;   
        RpVal_out <= RpVal;
    end
end

endmodule
