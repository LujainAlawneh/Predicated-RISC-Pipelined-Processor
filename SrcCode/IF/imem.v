module imem (
    input  wire [31:0] pc,      // PC (R30)
    output wire [31:0] instr     // fetched instruction
);

    // Instruction memory: 256 instructions each 32-bit
    reg [31:0] mem [0:255];

    // Load instructions from file
    initial begin
        $readmemh("InstFile.dat", mem);
    end

    assign instr = mem[pc[7:0]];

endmodule
