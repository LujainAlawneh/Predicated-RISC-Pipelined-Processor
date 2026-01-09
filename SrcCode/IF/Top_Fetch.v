module Top_Fetch (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall,

    // control flags from ID decode
    input  wire        isJ,
    input  wire        isCALL,
    input  wire        isJR,

    // predicate signals from ID stage
    input  wire        isRp,
    input  wire        Rp_Val,       // 1 means (RpVal == 0)

    // jump inputs
    input  wire [31:0] reg_rs,
    input  wire [31:0] offset_ext,

    // outputs to ID stage
    output wire [31:0] instr_IFID,
    output wire [31:0] pc_IFID,

    // DEBUG outputs 
    output wire        Kill_gated_dbg,
    output wire        Kill_raw_dbg,
    output wire [1:0]  pcSrc_gated_dbg,
    output wire [1:0]  pcSrc_raw_dbg,
    output wire [31:0] pc_reg_dbg,
    output wire [31:0] instr_dbg
);

    wire [31:0] pc_reg;
    wire [31:0] instr;

    wire        Kill_raw;
    wire [1:0]  pcSrc_raw;

    wire        Kill_gated;
    wire [1:0]  pcSrc_gated;

    // PC control (raw)
    pc_control U_PCC (
        .isJ      (isJ),
        .isCALL   (isCALL),
        .isJR     (isJR),
        .Kill     (Kill_raw),
        .pcSrc    (pcSrc_raw)
    );

    // Predicate gating for pcSrc (2-bit)
    PredicateLogic #(.n(2)) U_PRED_PCSRC (
        .in1    (pcSrc_raw),
        .isRp   (isRp),
        .Rp_Val (Rp_Val),
        .out    (pcSrc_gated)
    );

    // Predicate gating for Kill (1-bit)
    PredicateLogic #(.n(1)) U_PRED_KILL (
        .in1    (Kill_raw),
        .isRp   (isRp),
        .Rp_Val (Rp_Val),
        .out    (Kill_gated)
    );

    // PC
    pc U_PC (
        .clk        (clk),
        .rst        (rst),
        .stall      (stall),
        .reg_rs     (reg_rs),
        .offset_ext (offset_ext),
        .pc_sel     (pcSrc_gated),
        .pc_reg     (pc_reg)
    );

    // IMEM
    imem U_IMEM (
        .pc    (pc_reg),
        .instr (instr)
    );

    // IF/ID buffer
    if_id U_IFID (
        .clk        (clk),
        .reset      (rst),
        .stall      (stall),
        .kill       (Kill_gated),
        .instr      (instr),
        .pc         (pc_reg),
        .instr_IFID (instr_IFID),
        .pc_IFID    (pc_IFID)
    );

    // debug assigns 
    assign Kill_gated_dbg   = Kill_gated;
    assign Kill_raw_dbg     = Kill_raw;
    assign pcSrc_gated_dbg  = pcSrc_gated;
    assign pcSrc_raw_dbg    = pcSrc_raw;
    assign pc_reg_dbg       = pc_reg;
    assign instr_dbg        = instr;

endmodule
