module if_id (
	input clk,
    input reset,
    input stall,
    input  kill,
    input  [31:0] instr,
    input  [31:0] pc,
    output reg [31:0] instr_IFID,
    output reg [31:0] pc_IFID
);
always @(posedge clk) begin
    if (reset || kill) begin
        instr_IFID <= 32'b0; // NOP
        pc_IFID    <= 32'b0;
    end else if (!stall) begin
        instr_IFID <= instr;
        pc_IFID    <= pc;
    end
    // else: hold on stall
end
endmodule
