module MEM_Stage(
input wire clk,
input wire [31:0] ALUOut,
input wire [31:0] BusB,
input wire MemRead,
input wire MemWrite,
input wire RpVal,
input wire isRp,
output wire [31:0] MemData
);

reg [31:0] memory [0:255];
integer k;
initial begin
  for (k=0; k<256; k=k+1) memory[k] = 32'd0;
end

assign MemData = MemRead ? memory[ALUOut[7:0]] : 32'b0;

always @(posedge clk) begin
    if(MemWrite)
        memory[ALUOut[7:0]] <= BusB;
end 
endmodule
