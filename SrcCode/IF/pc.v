module pc(
    input  wire        clk,
    input  wire        rst,
    input  wire        stall,

    input  wire [31:0] reg_rs,      // JR (BusA)
    input  wire [31:0] offset_ext,     // sign-extended offset (22 bits)

    input  wire [1:0]  pc_sel,      // 00: PC+1, 01: J/CALL, 10: JR

    output reg  [31:0] pc_reg       // PC (R30)
);

    reg [31:0] next_pc;

    always @(*) begin
        case (pc_sel)
            2'b00: next_pc = pc_reg + 32'd1;   // PC + 1

            2'b01: next_pc = pc_reg + offset_ext; // J / CALL

            2'b10: next_pc = reg_rs;           // JR

            default: next_pc = pc_reg + 32'd1;
        endcase
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_reg <= 32'd0;
        else if (!stall)
            pc_reg <= next_pc;
        //if stall do nothing (PC stay as its previous value)
    end

endmodule