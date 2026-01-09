module Control_Unit(
input wire [4:0] opcode,
output wire [2:0] ALUop,
output wire WBsel,
output wire MemRead,
output wire MemWrite,
output wire ImmExtSel,
output wire RegWrite,
output wire RegDst,
output wire RegT,
output wire J,
output wire JR,
output wire CALL,
output wire AluSrc
);

wire ADD,SUB,ORR,NORR,ANDD;
wire ADDI,ORI,NORI,ANDI;
wire LW,SW;
wire J_ins,CALL_ins,JR_ins;

assign ADD=(opcode==5'b00000);
assign SUB=(opcode==5'b00001);
assign ORR=(opcode==5'b00010);
assign NORR=(opcode==5'b00011);
assign ANDD=(opcode==5'b00100);

assign ADDI=(opcode==5'b00101);
assign ORI=(opcode==5'b00110);
assign NORI=(opcode==5'b00111);
assign ANDI=(opcode==5'b01000);

assign LW=(opcode==5'b01001);
assign SW=(opcode==5'b01010);

assign J_ins=(opcode==5'b01011);
assign CALL_ins=(opcode==5'b01100);
assign JR_ins=(opcode==5'b01101);

assign WBsel=LW;
assign MemRead=LW;
assign MemWrite=SW;
assign ImmExtSel=ADDI|LW|SW;
assign RegDst=CALL_ins;
assign RegT=ADD|SUB|ORR|NORR|ANDD;
assign J=J_ins;
assign CALL=CALL_ins;
assign JR=JR_ins;
assign RegWrite=~(SW|J_ins|JR_ins);
assign AluSrc = ADDI | ORI | NORI | ANDI | LW | SW;
assign ALUop[2]=ANDD|ANDI;
assign ALUop[1]=ORR|NORR|ORI|NORI;
assign ALUop[0]=SUB|NORR|NORI;

endmodule
