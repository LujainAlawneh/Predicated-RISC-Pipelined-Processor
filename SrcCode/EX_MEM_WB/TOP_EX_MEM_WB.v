 module TOP_EX_MEM_WB(
input wire clk,
input wire reset,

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

output wire [4:0] Rd_WB,
output wire RegWrite_WB,
output wire RpVal_Mem,
output wire isRp_Mem,

output wire [31:0] ALUOut_EX_out,      
output wire [31:0] MemData_MEM_out, 
output wire [31:0] Mem_frw,   
output wire [31:0] WBData_MEM_out,     
output wire        RegWrite_EX_out,    
output wire [4:0]  Rd_EX_out,          
output wire        MemRead_EX_out,     
output wire        RegWrite_MEM_out,   
output wire [4:0]  Rd_MEM_out, 
output wire        RegDst_WB_out,
output wire        mem_we_dbg,
output wire [31:0] mem_addr_dbg,
output wire [31:0] mem_wdata_dbg       
);

// EX -> EX/MEM
wire [31:0] ALUOut_EX, BusB_EX;
wire [4:0] Rd_EX;
wire [31:0] PC_plus1_EX;
wire MemRead_EX, MemWrite_EX, RegWrite_EX;
wire WBsel_EX, RegDst_EX, RpVal_EX, isRp_EX;

// EX/MEM -> MEM
wire [31:0] ALUOut_MEM, BusB_MEM;
wire [4:0] Rd_MEM;
wire [31:0] PC_plus1_MEM;
wire MemRead_MEM, MemWrite_MEM, RegWrite_MEM;
wire WBsel_MEM, RegDst_MEM, RpVal_MEM, isRp_MEM;

// MEM -> MEM/WB
wire [31:0] MemData_MEM;

// MEM/WB -> WB
wire [31:0] ALUOut_WB, MemData_WB;
wire [31:0] PC_plus1_WB;
wire [4:0] Rd_WB_int;
wire RegWrite_WB_int;
wire WBsel_WB, RegDst_WB;
wire [31:0] WBData;
wire MemWrite_gated;

EX_Stage ex(
    BusA_Dec,BusB_Dec,Imm,Rd_Dec,PC_plus1,
    AluOp,AluSrc,MemRead,MemWrite,RegWrite,WBsel,RegDst,RpVal,isRp,
    ALUOut_EX,BusB_EX,Rd_EX,PC_plus1_EX,
    MemRead_EX,MemWrite_EX,RegWrite_EX,WBsel_EX,RegDst_EX,RpVal_EX,isRp_EX
);

EX_MEM_Buffer exmem(
    clk,reset,
    ALUOut_EX,BusB_EX,Rd_EX,PC_plus1_EX,
    MemRead_EX,MemWrite_EX,RegWrite_EX,WBsel_EX,RegDst_EX,RpVal_EX,isRp_EX,
    ALUOut_MEM,BusB_MEM,Rd_MEM,PC_plus1_MEM,
    MemRead_MEM,MemWrite_MEM,RegWrite_MEM,WBsel_MEM,RegDst_MEM,RpVal_MEM,isRp_MEM
);

PredicateLogic #(.n(1)) U_PRED_MEMRW (
        .in1    (MemWrite_MEM),
        .isRp   (isRp_MEM),
        .Rp_Val (RpVal_MEM),
        .out    (MemWrite_gated)
);

MEM_Stage mem(
    clk,
    ALUOut_MEM,BusB_MEM,
    MemRead_MEM,MemWrite_gated,
    RpVal_MEM,isRp_MEM,
    MemData_MEM
);

MEM_WB_Buffer memwb(
    clk,reset,
    ALUOut_MEM,MemData_MEM,PC_plus1_MEM,
    Rd_MEM, RpVal_MEM,
    RegWrite_MEM,WBsel_MEM,RegDst_MEM,
    isRp_MEM, ALUOut_WB,MemData_WB,PC_plus1_WB,
    Rd_WB_int,
    RegWrite_WB_int,WBsel_WB,RegDst_WB, RpVal_Mem,isRp_Mem
);

WB_Stage wb(
    ALUOut_WB,MemData_WB,PC_plus1_WB,
    WBsel_WB,RegDst_WB,
    WBData
);

assign Mem_frw = MemRead_MEM ? MemData_MEM : ALUOut_MEM;
assign Rd_WB = Rd_WB_int;
assign RegWrite_WB = RegWrite_WB_int;
assign ALUOut_EX_out = ALUOut_EX;
assign MemData_MEM_out = MemData_MEM;
assign WBData_MEM_out = WBData;         
assign RegWrite_EX_out = RegWrite_EX;
assign Rd_EX_out = Rd_EX;
assign MemRead_EX_out = MemRead_EX;
assign RegWrite_MEM_out = RegWrite_MEM;
assign Rd_MEM_out = Rd_MEM;
assign RegDst_WB_out = RegDst_WB;
assign mem_we_dbg    = MemWrite_gated;
assign mem_addr_dbg  = ALUOut_MEM;
assign mem_wdata_dbg = BusB_MEM;


endmodule
