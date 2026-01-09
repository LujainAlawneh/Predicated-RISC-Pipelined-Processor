module id_stage(
    input  wire clk,
    input  wire rst,
    input  wire [31:0] inst,
    input  wire [31:0] PC,

    input  wire UseRdAsRt,

    input  wire RegWr,
    input  wire RegDst,
    input  wire [4:0]  Rd_Mem,
    input  wire [31:0] WbData,

    output wire [4:0]  OpCode,
    output wire [4:0]  Rp,
    output wire [4:0]  Rd,
    output wire [4:0]  Rs,
    output wire [4:0]  Rt,

    output wire [4:0]  Rt_src,

    output wire [31:0] Rs_val,
    output wire [31:0] Rp_val,
    output wire [31:0] Rt_val,

    output wire [31:0] Imm12_Ext,
    output wire [31:0] Offset_Ext
);

    assign OpCode = inst[31:27];
    assign Rp     = inst[26:22];
    assign Rd     = inst[21:17];
    assign Rs     = inst[16:12];
    assign Rt     = inst[11:7];

    // choose which register enters B read port
    assign Rt_src = UseRdAsRt ? Rt : Rd;

    wire [11:0] imm12  = inst[11:0];
    wire [21:0] offset = inst[21:0];

    reg_file RF (
        .clk (clk),
        .rst (rst),

        .Rs  (Rs),
        .Rt  (Rt_src),     
        .Rp  (Rp),

        .Rd    (Rd_Mem),
        .busW  (WbData),
        .RegWr (RegWr),
        .RegDst(RegDst),

        .pc_in(PC),

        .busA(Rs_val),
        .busB(Rt_val),      
        .busP(Rp_val)
    );

    wire is_logical_imm;
    assign is_logical_imm = (OpCode == 5'd6) |
                            (OpCode == 5'd7) |
                            (OpCode == 5'd8);

    assign Imm12_Ext  = is_logical_imm ? {20'd0, imm12}
                                       : {{20{imm12[11]}}, imm12};

    assign Offset_Ext = {{10{offset[21]}}, offset};

endmodule
