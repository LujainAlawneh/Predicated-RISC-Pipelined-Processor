module EX_MEM_Buffer(
input wire clk,
input wire reset,
input wire [31:0] ALUOut,
input wire [31:0] BusB,
input wire [4:0] Rd,
input wire [31:0] PC_plus1,   
input wire MemRead,
input wire MemWrite,
input wire RegWrite,
input wire WBsel,
input wire RegDst,
input wire RpVal,
input wire isRp,

output reg [31:0] ALUOut_out,
output reg [31:0] BusB_out,
output reg [4:0] Rd_out,
output reg [31:0] PC_plus1_out,   
output reg MemRead_out,
output reg MemWrite_out,
output reg RegWrite_out,
output reg WBsel_out,
output reg RegDst_out,
output reg RpVal_out,
output reg isRp_out
);

always @(posedge clk or posedge reset) begin
    if(reset) begin
        ALUOut_out <= 32'b0;
        BusB_out <= 32'b0;
        Rd_out <= 5'b0;
        PC_plus1_out <= 32'b0;   
        MemRead_out <= 1'b0;
        MemWrite_out <= 1'b0;
        RegWrite_out <= 1'b0;
        WBsel_out <= 1'b0;
        RegDst_out <= 1'b0;
        RpVal_out <= 1'b0;
        isRp_out <= 1'b0;
    end else begin
        ALUOut_out <= ALUOut;
        BusB_out <= BusB;
        Rd_out <= Rd;
        PC_plus1_out <= PC_plus1;   
        MemRead_out <= MemRead;
        MemWrite_out <= MemWrite;
        RegWrite_out <= RegWrite;
        WBsel_out <= WBsel;
        RegDst_out <= RegDst;
        RpVal_out <= RpVal;
        isRp_out <= isRp;
    end
end
endmodule
