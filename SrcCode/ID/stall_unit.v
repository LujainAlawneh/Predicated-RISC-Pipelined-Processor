module stall_unit (
    input  wire [4:0] Rs_ID,
    input  wire [4:0] Rt_ID,
    input  wire [4:0] Rp_ID,

    input  wire       MemRd_Ext,   // used if EX stage has LW
    input  wire [4:0] Rd_Ext,

    output reg        stall,
    output reg        DisablePC,
    output reg        DisableIR,
    output reg        BubbleEX
);
    wire load_use;
    assign load_use =
        MemRd_Ext &&
        (Rd_Ext != 5'd0) &&
        (Rd_Ext != 5'd30) &&
        ((Rd_Ext == Rs_ID) || (Rd_Ext == Rt_ID) || (Rd_Ext == Rp_ID));

    always @(*) begin
        stall     = load_use;

        DisablePC = stall;
        DisableIR = stall;
        BubbleEX  = stall;
    end
endmodule

