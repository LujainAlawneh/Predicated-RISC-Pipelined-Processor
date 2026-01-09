module ID_EXT_Buffer (
    input  wire        clk,
    input  wire        Bubble,      

    //Data signals 
    input  wire [31:0] Imm_value,
    input  wire [31:0] BusA_val,
    input  wire [31:0] BusB_val,
    input  wire [31:0] NPC,
    input  wire        RpVal,

    input  wire [4:0]  Rd,          //Rd/R31 for CALL 

    //Control signals
    input  wire        RegDst,
    input  wire [2:0]  AluOp,        
    input  wire        AluSrc,
    input  wire        ImmExtSel,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire        RegWrite,
    input  wire        WBSel,        
    input  wire        IsRp,

    //Outputs 
    output reg  [31:0] Imm_value_ex,
    output reg  [31:0] BusA_val_ex,
    output reg  [31:0] BusB_val_ex,
    output reg  [31:0] NPC_ex,
    output reg  RpVal_ex,

    output reg  [4:0]  Rd_ex,

    output reg         RegDst_ex,
    output reg  [2:0]  AluOp_ex,
    output reg         AluSrc_ex,
    output reg         ImmExtSel_ex,
    output reg         MemRead_ex,
    output reg         MemWrite_ex,
    output reg         RegWrite_ex,
    output reg         WBSel_ex,
    output reg         IsRp_ex
);

    always @(posedge clk) begin
        // Data always passes
        Imm_value_ex <= Imm_value;
        BusA_val_ex  <= BusA_val;
        BusB_val_ex  <= BusB_val;
        NPC_ex       <= NPC;
        RpVal_ex     <= RpVal;
        Rd_ex        <= Rd;

        //Control signals normal or bubbled
        if (Bubble) begin
            RegDst_ex    <= 1'b0;
            AluOp_ex     <= 3'd0;
            AluSrc_ex    <= 1'b0;
            ImmExtSel_ex <= 1'b0;
            MemRead_ex   <= 1'b0;
            MemWrite_ex  <= 1'b0;
            RegWrite_ex  <= 1'b0;
            WBSel_ex     <= 1'b0;
            IsRp_ex      <= 1'b0;
        end else begin
            RegDst_ex    <= RegDst;
            AluOp_ex     <= AluOp;
            AluSrc_ex    <= AluSrc;
            ImmExtSel_ex <= ImmExtSel;
            MemRead_ex   <= MemRead;
            MemWrite_ex  <= MemWrite;
            RegWrite_ex  <= RegWrite;
            WBSel_ex     <= WBSel;
            IsRp_ex      <= IsRp;
        end
    end

endmodule

