module Top_Decode (
    input  wire        clk,
    input  wire        rst,

    // from IF/ID buffer
    input  wire [31:0] inst_ID,
    input  wire [31:0] PC_ID,

    // Writeback to regfile (from WB stage)
    input  wire        RegWr_WB,        // predicate-gated in CPU
    input  wire        RegDst_WB,        // allows write to R31 only for CALL
    input  wire [4:0]  Rd_WB,
    input  wire [31:0] WBData_WB,

    // Forwarding sources 
    input  wire [31:0] ALU_frw, 
    input  wire [31:0] Mem_frw,
    input  wire [31:0] WBData_Mem,

    // Hazard/forward compare info from pipeline
    input  wire        RegWr_Ext,
    input  wire [4:0]  Rd_Ext,
    input  wire        MemRd_Ext,

    input  wire        RegWr_Mem,
    input  wire [4:0]  Rd_Mem,

    input  wire        RegWr_WB_cmp,
    input  wire [4:0]  Rd_WB_cmp,

    // Outputs to Fetch stage (control + jump targets + predicate)
    output wire        isJ,
    output wire        isCALL,
    output wire        isJR,

    output wire [31:0] JR_target_ID,
    output wire [31:0] Offset_Ext_ID,
    output wire        isRp_ID,
    output wire        Rp_Val_ID,

    // Stall outputs
    output wire        stall,
    output wire        DisablePC,
    output wire        DisableIR,
    output wire        BubbleEX,

    // Outputs to EX stage 
    output wire [31:0] Imm_value_ex,
    output wire [31:0] BusA_val_ex,
    output wire [31:0] BusB_val_ex,
    output wire [31:0] NPC_ex,
    output wire        RpVal_ex,
    output wire [4:0]  Rd_ex,

    output wire        RegDst_ex,
    output wire [2:0]  AluOp_ex,
    output wire        AluSrc_ex,
    output wire        ImmExtSel_ex,
    output wire        MemRead_ex,
    output wire        MemWrite_ex,
    output wire        RegWrite_ex,
    output wire        WBSel_ex,
    output wire        IsRp_ex,

    // DEBUG outputs 
    output wire [4:0]  OpCode_dbg,
    output wire [4:0]  Rp_dbg,
    output wire [4:0]  Rd_dbg,
    output wire [4:0]  Rs_dbg,
    output wire [4:0]  Rt_dbg,
    output wire [4:0]  Rt_src_dbg,
    output wire [4:0]  Rd_eff_dbg,

    output wire [31:0] Rs_val_dbg,
    output wire [31:0] Rt_val_dbg,
    output wire [31:0] Rp_val_dbg,

    output wire [31:0] BusA_val_dbg,
    output wire [31:0] BusB_val_dbg,
    output wire [31:0] BusP_val_dbg,

    output wire [1:0]  ForwardA_dbg,
    output wire [1:0]  ForwardB_dbg,
    output wire [1:0]  ForwardP_dbg,

    output wire        MemRead_ID_dbg,
    output wire        MemWrite_ID_dbg,
    output wire        RegWrite_ID_dbg,
    output wire        RegDst_ID_dbg,
    output wire        WBsel_ID_dbg,
    output wire [2:0]  ALUop_ID_dbg,
    output wire        ImmExtSel_ID_dbg
);

    // ID stage outputs
    wire [4:0]  OpCode;
    wire [4:0]  Rp, Rd, Rs, Rt;
    wire [4:0]  Rt_src;
    wire [4:0]  Rd_eff_ID;

    wire [31:0] Rs_val, Rt_val, Rp_val;
    wire [31:0] Imm12_Ext, Offset_Ext;

    // Control Unit 
    wire [2:0] ALUop_ID;
    wire WBsel_ID, MemRead_ID, MemWrite_ID, ImmExtSel_ID, RegWrite_ID, RegDst_ID;
    wire RegT_ID, AluSrc_ID;

    Control_Unit CU (
        .opcode     (OpCode),
        .ALUop      (ALUop_ID),
        .WBsel      (WBsel_ID),
        .MemRead    (MemRead_ID),
        .MemWrite   (MemWrite_ID),
        .ImmExtSel  (ImmExtSel_ID),
        .RegWrite   (RegWrite_ID),
        .RegDst     (RegDst_ID),
        .RegT       (RegT_ID),
        .J          (isJ),
        .JR         (isJR),
        .CALL       (isCALL),
        .AluSrc     (AluSrc_ID)
    );

    // Effective destination for CALL
    assign Rd_eff_ID = RegDst_ID ? 5'd31 : Rd;

    // ID stage 
    id_stage U_ID (
        .clk       (clk),
        .rst       (rst),
        .inst      (inst_ID),
        .PC        (PC_ID),

        .UseRdAsRt (RegT_ID),   

        .RegWr     (RegWr_WB),
        .RegDst    (RegDst_WB),
        .Rd_Mem    (Rd_WB),
        .WbData    (WBData_WB),

        .OpCode    (OpCode),
        .Rp        (Rp),
        .Rd        (Rd),
        .Rs        (Rs),
        .Rt        (Rt),

        .Rt_src    (Rt_src),

        .Rs_val    (Rs_val),
        .Rp_val    (Rp_val),
        .Rt_val    (Rt_val),

        .Imm12_Ext (Imm12_Ext),
        .Offset_Ext(Offset_Ext)
    );

    // Forwarding mux outputs in ID
    wire [31:0] BusA_val, BusB_val, BusP_val;

    // Predicate bits in ID
    assign isRp_ID   = (Rp == 5'd0);
    assign Rp_Val_ID = (BusP_val == 32'd0);

    assign Offset_Ext_ID = Offset_Ext;
    assign JR_target_ID  = BusA_val;

    // Forward unit
    wire [1:0] ForwardA, ForwardB, ForwardP;

    forward_unit U_FWD (
        .Rs_ID     (Rs),
        .Rt_ID     (Rt_src),
        .Rp_ID     (Rp),

        .RegWr_Ext (RegWr_Ext),
        .Rd_Ext    (Rd_Ext),
        .MemRd_Ext (MemRd_Ext),

        .RegWr_Mem (RegWr_Mem),
        .Rd_Mem    (Rd_Mem),

        .RegWr_WB  (RegWr_WB_cmp),
        .Rd_WB     (Rd_WB_cmp),

        .ForwardA  (ForwardA),
        .ForwardB  (ForwardB),
        .ForwardP  (ForwardP)
    );

    fwd_mux4 MUX_A (
        .BusX      (Rs_val),
        .ALU_frw   (ALU_frw),
        .Mem_frw   (Mem_frw),
        .WBData_Mem(WBData_Mem),
        .ForwardX  (ForwardA),
        .BusX_val  (BusA_val)
    );

    fwd_mux4 MUX_B (
        .BusX      (Rt_val),
        .ALU_frw   (ALU_frw),
        .Mem_frw   (Mem_frw),
        .WBData_Mem(WBData_Mem),
        .ForwardX  (ForwardB),
        .BusX_val  (BusB_val)
    );

    fwd_mux4 MUX_P (
        .BusX      (Rp_val),
        .ALU_frw   (ALU_frw),
        .Mem_frw   (Mem_frw),
        .WBData_Mem(WBData_Mem),
        .ForwardX  (ForwardP),
        .BusX_val  (BusP_val)
    );

    // Stall unit
    stall_unit U_STALL (
        .Rs_ID     (Rs),
        .Rt_ID     (Rt_src),
        .Rp_ID     (Rp),

        .MemRd_Ext (MemRd_Ext),
        .Rd_Ext    (Rd_Ext),

        .stall     (stall),
        .DisablePC (DisablePC),
        .DisableIR (DisableIR),
        .BubbleEX  (BubbleEX)
    );

    // ID/EX Buffer
    ID_EXT_Buffer U_IDEX (
        .clk        (clk),
        .Bubble     (BubbleEX),

        .Imm_value  (Imm12_Ext),
        .BusA_val   (BusA_val),
        .BusB_val   (BusB_val),
        .NPC        (PC_ID + 32'd1),
        .RpVal      (Rp_Val_ID),

        .Rd         (Rd_eff_ID),

        .RegDst     (RegDst_ID),
        .AluOp      (ALUop_ID),
        .AluSrc     (AluSrc_ID),
        .ImmExtSel  (ImmExtSel_ID),
        .MemRead    (MemRead_ID),
        .MemWrite   (MemWrite_ID),
        .RegWrite   (RegWrite_ID),
        .WBSel      (WBsel_ID),
        .IsRp       (isRp_ID),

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
        .IsRp_ex      (IsRp_ex)
    );

    // debug assigns
    assign OpCode_dbg = OpCode;
    assign Rp_dbg     = Rp;
    assign Rd_dbg     = Rd;
    assign Rs_dbg     = Rs;
    assign Rt_dbg     = Rt;
    assign Rt_src_dbg = Rt_src;
    assign Rd_eff_dbg = Rd_eff_ID;

    assign Rs_val_dbg = Rs_val;
    assign Rt_val_dbg = Rt_val;
    assign Rp_val_dbg = Rp_val;

    assign BusA_val_dbg = BusA_val;
    assign BusB_val_dbg = BusB_val;
    assign BusP_val_dbg = BusP_val;

    assign ForwardA_dbg = ForwardA;
    assign ForwardB_dbg = ForwardB;
    assign ForwardP_dbg = ForwardP;

    assign MemRead_ID_dbg   = MemRead_ID;
    assign MemWrite_ID_dbg  = MemWrite_ID;
    assign RegWrite_ID_dbg  = RegWrite_ID;
    assign RegDst_ID_dbg    = RegDst_ID;
    assign WBsel_ID_dbg     = WBsel_ID;
    assign ALUop_ID_dbg     = ALUop_ID;
    assign ImmExtSel_ID_dbg = ImmExtSel_ID;

endmodule
