module CPU ( 
    input wire clk,
    input wire rst,
    
    // DEBUG OUTPUTS
    output wire [31:0] dbg_pc_IFID,
    output wire [31:0] dbg_instr_IFID,
    output wire        dbg_stall,
    output wire        dbg_kill,

    output wire        dbg_memread_ex,
    output wire        dbg_memwrite_mem,
    output wire        dbg_regwrite_wb_raw,
    output wire        dbg_regwrite_wb_gated,

    output wire [31:0] dbg_alu_ex,
    output wire [31:0] dbg_memdata_mem,
    output wire [31:0] dbg_wbdata_wb,

    output wire [4:0]  dbg_rd_wb,
    output wire [31:0] dbg_mem_addr,
    output wire [31:0] dbg_mem_wdata,
    output wire        dbg_mem_we
);

    // IF/ID wires
    wire [31:0] instr_IFID;
    wire [31:0] pc_IFID;

    // From Decode to Fetch
    wire        isJ, isCALL, isJR;
    wire [31:0] JR_target_ID;
    wire [31:0] Offset_Ext_ID;
    wire        isRp_ID;
    wire        Rp_Val_ID;

    // Stall controls
    wire stall, DisablePC, DisableIR, BubbleEX;

    // ID/EX wires
    wire [31:0] Imm_value_ex, BusA_val_ex, BusB_val_ex, NPC_ex;
    wire        RpVal_ex, IsRp_ex;
    wire [4:0]  Rd_ex;

    wire        RegDst_ex;
    wire [2:0]  AluOp_ex;
    wire        AluSrc_ex, ImmExtSel_ex, MemRead_ex, MemWrite_ex, RegWrite_ex, WBSel_ex;

    // WB outputs
    wire [31:0] WBData;
    wire [4:0]  Rd_WB;
    wire        RegWrite_WB_raw;

    // WB control for R31-protection
    wire        RegDst_WB;

    // Predicate bits reaching MEM/WB
    wire        RpVal_Mem;
    wire        isRp_Mem;

    // Forwarding taps
    wire [31:0] ALUOut_EX_out;
    wire [31:0] MemData_MEM_out;
    wire [31:0] Mem_frw;

    // Compare info for forwarding/stall
    wire        RegWrite_EX_out;
    wire [4:0]  Rd_EX_out;
    wire        MemRead_EX_out;

    wire        RegWrite_MEM_out;
    wire [4:0]  Rd_MEM_out;

    // Predicate-gated write enable into regfile
    wire RegWr_WB_gated;

    // debug store wires
    wire        mem_we_dbg;
    wire [31:0] mem_addr_dbg;
    wire [31:0] mem_wdata_dbg;

    // debug from fetch
    wire        Kill_gated_dbg;
    wire        Kill_raw_dbg;
    wire [1:0]  pcSrc_gated_dbg;
    wire [1:0]  pcSrc_raw_dbg;
    wire [31:0] pc_reg_dbg;
    wire [31:0] instr_dbg;

    // debug from decode
    wire [4:0]  OpCode_dbg, Rp_dbg, Rd_dbg, Rs_dbg, Rt_dbg, Rt_src_dbg, Rd_eff_dbg;
    wire [31:0] Rs_val_dbg, Rt_val_dbg, Rp_val_dbg;
    wire [31:0] BusA_val_dbg, BusB_val_dbg, BusP_val_dbg;
    wire [1:0]  ForwardA_dbg, ForwardB_dbg, ForwardP_dbg;
    wire        MemRead_ID_dbg, MemWrite_ID_dbg, RegWrite_ID_dbg, RegDst_ID_dbg, WBsel_ID_dbg, ImmExtSel_ID_dbg;
    wire [2:0]  ALUop_ID_dbg;

    // predicate gating for RegWrite into regfile
    PredicateLogic #(.n(1)) U_PRED_REGWR (
        .in1    (RegWrite_WB_raw),
        .isRp   (isRp_Mem),
        .Rp_Val (RpVal_Mem),
        .out    (RegWr_WB_gated)
    );

    // FETCH
    Top_Fetch U_FETCH (
        .clk        (clk),
        .rst        (rst),
        .stall      (stall),

        .isJ        (isJ),
        .isCALL     (isCALL),
        .isJR       (isJR),

        .isRp       (isRp_ID),
        .Rp_Val     (Rp_Val_ID),

        .reg_rs     (JR_target_ID),
        .offset_ext (Offset_Ext_ID),

        .instr_IFID (instr_IFID),
        .pc_IFID    (pc_IFID),

        // debug
        .Kill_gated_dbg  (Kill_gated_dbg),
        .Kill_raw_dbg    (Kill_raw_dbg),
        .pcSrc_gated_dbg (pcSrc_gated_dbg),
        .pcSrc_raw_dbg   (pcSrc_raw_dbg),
        .pc_reg_dbg      (pc_reg_dbg),
        .instr_dbg       (instr_dbg)
    );

    // DECODE
    Top_Decode U_DECODE (
        .clk        (clk),
        .rst        (rst),

        .inst_ID    (instr_IFID),
        .PC_ID      (pc_IFID),

        .RegWr_WB   (RegWr_WB_gated),
        .RegDst_WB  (RegDst_WB),
        .Rd_WB      (Rd_WB),
        .WBData_WB  (WBData),

        .ALU_frw    (ALUOut_EX_out),
        .Mem_frw    (Mem_frw),
        .WBData_Mem (WBData),

        .RegWr_Ext  (RegWrite_EX_out),
        .Rd_Ext     (Rd_EX_out),
        .MemRd_Ext  (MemRead_EX_out),

        .RegWr_Mem  (RegWrite_MEM_out),
        .Rd_Mem     (Rd_MEM_out),

        .RegWr_WB_cmp(RegWrite_WB_raw),
        .Rd_WB_cmp  (Rd_WB),

        .isJ        (isJ),
        .isCALL     (isCALL),
        .isJR       (isJR),

        .JR_target_ID (JR_target_ID),
        .Offset_Ext_ID(Offset_Ext_ID),
        .isRp_ID      (isRp_ID),
        .Rp_Val_ID    (Rp_Val_ID),

        .stall      (stall),
        .DisablePC  (DisablePC),
        .DisableIR  (DisableIR),
        .BubbleEX   (BubbleEX),

        .Imm_value_ex (Imm_value_ex),
        .BusA_val_ex  (BusA_val_ex),
        .BusB_val_ex  (BusB_val_ex),
        .NPC_ex       (NPC_ex),
        .RpVal_ex     (RpVal_ex),
        .Rd_ex        (Rd_ex),

        .RegDst_ex    (RegDst_ex),
        .AluOp_ex     (AluOp_ex),
        .AluSrc_ex    (AluSrc_ex),
        .ImmExtSel_ex (ImmExtSel_ex),
        .MemRead_ex   (MemRead_ex),
        .MemWrite_ex  (MemWrite_ex),
        .RegWrite_ex  (RegWrite_ex),
        .WBSel_ex     (WBSel_ex),
        .IsRp_ex      (IsRp_ex),

        // debug
        .OpCode_dbg(OpCode_dbg),
        .Rp_dbg(Rp_dbg),
        .Rd_dbg(Rd_dbg),
        .Rs_dbg(Rs_dbg),
        .Rt_dbg(Rt_dbg),
        .Rt_src_dbg(Rt_src_dbg),
        .Rd_eff_dbg(Rd_eff_dbg),

        .Rs_val_dbg(Rs_val_dbg),
        .Rt_val_dbg(Rt_val_dbg),
        .Rp_val_dbg(Rp_val_dbg),

        .BusA_val_dbg(BusA_val_dbg),
        .BusB_val_dbg(BusB_val_dbg),
        .BusP_val_dbg(BusP_val_dbg),

        .ForwardA_dbg(ForwardA_dbg),
        .ForwardB_dbg(ForwardB_dbg),
        .ForwardP_dbg(ForwardP_dbg),

        .MemRead_ID_dbg(MemRead_ID_dbg),
        .MemWrite_ID_dbg(MemWrite_ID_dbg),
        .RegWrite_ID_dbg(RegWrite_ID_dbg),
        .RegDst_ID_dbg(RegDst_ID_dbg),
        .WBsel_ID_dbg(WBsel_ID_dbg),
        .ALUop_ID_dbg(ALUop_ID_dbg),
        .ImmExtSel_ID_dbg(ImmExtSel_ID_dbg)
    );

    // EX/MEM/WB
    TOP_EX_MEM_WB U_EXMEMWB (
        .clk        (clk),
        .reset      (rst),

        .BusA_Dec   (BusA_val_ex),
        .BusB_Dec   (BusB_val_ex),
        .Imm        (Imm_value_ex),
        .Rd_Dec     (Rd_ex),
        .PC_plus1   (NPC_ex),

        .AluOp      (AluOp_ex),
        .AluSrc     (AluSrc_ex),
        .MemRead    (MemRead_ex),
        .MemWrite   (MemWrite_ex),
        .RegWrite   (RegWrite_ex),
        .WBsel      (WBSel_ex),
        .RegDst     (RegDst_ex),
        .RpVal      (RpVal_ex),
        .isRp       (IsRp_ex),

        .Rd_WB      (Rd_WB),
        .RegWrite_WB(RegWrite_WB_raw),

        .RpVal_Mem  (RpVal_Mem),
        .isRp_Mem   (isRp_Mem),

        .ALUOut_EX_out    (ALUOut_EX_out),
        .MemData_MEM_out  (MemData_MEM_out),
        .Mem_frw          (Mem_frw),
        .WBData_MEM_out   (WBData), 

        .RegWrite_EX_out  (RegWrite_EX_out),
        .Rd_EX_out        (Rd_EX_out),
        .MemRead_EX_out   (MemRead_EX_out),

        .RegWrite_MEM_out (RegWrite_MEM_out),
        .Rd_MEM_out       (Rd_MEM_out),

        .RegDst_WB_out    (RegDst_WB),

        .mem_we_dbg       (mem_we_dbg),
        .mem_addr_dbg     (mem_addr_dbg),
        .mem_wdata_dbg    (mem_wdata_dbg)
    );

assign dbg_pc_IFID          = pc_IFID;
assign dbg_instr_IFID       = instr_IFID;
assign dbg_stall            = stall;
assign dbg_kill             = Kill_gated_dbg;

assign dbg_memread_ex       = MemRead_ex;        
assign dbg_memwrite_mem     = mem_we_dbg;         
assign dbg_regwrite_wb_raw  = RegWrite_WB_raw;
assign dbg_regwrite_wb_gated= RegWr_WB_gated;

assign dbg_alu_ex           = ALUOut_EX_out;
assign dbg_memdata_mem      = MemData_MEM_out;
assign dbg_wbdata_wb        = WBData;

assign dbg_rd_wb            = Rd_WB;
assign dbg_mem_addr         = mem_addr_dbg;
assign dbg_mem_wdata        = mem_wdata_dbg;
assign dbg_mem_we           = mem_we_dbg;

endmodule
