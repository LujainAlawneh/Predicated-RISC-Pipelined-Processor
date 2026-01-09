module forward_unit (
    input  wire [4:0] Rs_ID,
    input  wire [4:0] Rt_ID,
    input  wire [4:0] Rp_ID,

    input  wire       RegWr_Ext,
    input  wire [4:0] Rd_Ext,
    input  wire       MemRd_Ext,   // EX is LW

    input  wire       RegWr_Mem,
    input  wire [4:0] Rd_Mem,

    input  wire       RegWr_WB,
    input  wire [4:0] Rd_WB,

    output reg  [1:0] ForwardA,
    output reg  [1:0] ForwardB,
    output reg  [1:0] ForwardP
);
    always @(*) begin
        ForwardA = 2'b00;
        ForwardB = 2'b00;
        ForwardP = 2'b00;
        
        //A (Rs)
        if (RegWr_Ext && !MemRd_Ext && (Rd_Ext != 5'd0) && (Rd_Ext != 5'd30) && (Rd_Ext == Rs_ID))
            ForwardA = 2'b01;
        else if (RegWr_Mem && (Rd_Mem != 5'd0) && (Rd_Mem != 5'd30) && (Rd_Mem == Rs_ID))
            ForwardA = 2'b10;
        else if (RegWr_WB && (Rd_WB != 5'd0) && (Rd_WB != 5'd30) && (Rd_WB == Rs_ID))
            ForwardA = 2'b11;

        //B (Rt)
        if (RegWr_Ext && !MemRd_Ext && (Rd_Ext != 5'd0) && (Rd_Ext != 5'd30) && (Rd_Ext == Rt_ID))
            ForwardB = 2'b01;
        else if (RegWr_Mem && (Rd_Mem != 5'd0) && (Rd_Mem != 5'd30) && (Rd_Mem == Rt_ID))
            ForwardB = 2'b10;
        else if (RegWr_WB && (Rd_WB != 5'd0) && (Rd_WB != 5'd30) && (Rd_WB == Rt_ID))
            ForwardB = 2'b11;

        //P (Rp
        if (RegWr_Ext && !MemRd_Ext && (Rd_Ext != 5'd0) && (Rd_Ext != 5'd30) && (Rd_Ext == Rp_ID))
            ForwardP = 2'b01;
        else if (RegWr_Mem && (Rd_Mem != 5'd0) && (Rd_Mem != 5'd30) && (Rd_Mem == Rp_ID))
            ForwardP = 2'b10;
        else if (RegWr_WB && (Rd_WB != 5'd0) && (Rd_WB != 5'd30) && (Rd_WB == Rp_ID))
            ForwardP = 2'b11;
    end
endmodule
