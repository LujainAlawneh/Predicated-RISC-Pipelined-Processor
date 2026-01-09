module ALU(
input wire [31:0] A,
input wire [31:0] B,
input wire [2:0] AluOp,
output reg [31:0] Result
);

always @(*) begin
    case(AluOp)
        3'b000: Result = A + B;          // ADD
        3'b001: Result = A - B;          // SUB
        3'b010: Result = A | B;          // OR
        3'b011: Result = ~(A | B);       // NOR
        3'b100: Result = A & B;          // AND
        default: Result = 32'b0;
    endcase
end

endmodule
