module EX_Stage( 
input wire [31:0] BusA_Dec,
input wire [31:0] BusB_Dec,
input wire [31:0] Imm,
input wire [4:0] Rd_Dec,
input wire [31:0] PC_plus1,
input wire [2:0] AluOp,     
input wire AluSrc,
input wire MemRead,
input wire MemWrite,
input wire RegWrite,
input wire WBsel,
input wire RegDst,
input wire RpVal,
input wire isRp,

output wire [31:0] ALUOut,
output wire [31:0] BusB,
output wire [4:0] Rd,
output wire [31:0] PC_plus1_EX,
output wire MemRead_EX,
output wire MemWrite_EX,
output wire RegWrite_EX,
output wire WBsel_EX,
output wire RegDst_EX,
output wire RpVal_EX,
output wire isRp_EX
);

wire [31:0] ALU_B;
assign ALU_B = AluSrc ? Imm : BusB_Dec;

ALU alu(BusA_Dec, ALU_B, AluOp, ALUOut);

assign BusB = BusB_Dec;
assign Rd = Rd_Dec;
assign PC_plus1_EX = PC_plus1;
assign MemRead_EX = MemRead;
assign MemWrite_EX = MemWrite;
assign RegWrite_EX = RegWrite;
assign WBsel_EX = WBsel;
assign RegDst_EX = RegDst;
assign RpVal_EX = RpVal;
assign isRp_EX = isRp;
endmodule
