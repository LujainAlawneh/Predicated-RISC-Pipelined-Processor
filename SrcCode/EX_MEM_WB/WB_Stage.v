module WB_Stage(
input wire [31:0] ALUOut,
input wire [31:0] MemData,
input wire [31:0] PC_plus1,   
input wire WBsel,
input wire RegDst,            
output reg [31:0] WBData
);

wire [1:0] sel;
assign sel = {RegDst,WBsel};  

always @(*) begin
    case(sel)
        2'b00: WBData = ALUOut;
        2'b01: WBData = MemData;
        2'b10: WBData = PC_plus1;
        default: WBData = 32'b0;
    endcase
end

endmodule
