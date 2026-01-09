module reg_file(
    input  wire        clk,
    input  wire        rst,

    input  wire [4:0]  Rs,
    input  wire [4:0]  Rt,
    input  wire [4:0]  Rp,

    input  wire [4:0]  Rd,      // Rd/R31 
    input  wire [31:0] busW,    // WBData
    input  wire        RegWr,
    input  wire        RegDst,  // =1 only for CALL

    input  wire [31:0] pc_in,   // PC value for R30 reads

    output wire [31:0] busP,
    output wire [31:0] busA,
    output wire [31:0] busB
);

    reg [31:0] regs [0:31];
    integer i;

    //  Asynchronous reads 
    function [31:0] read_reg;
        input [4:0] r;
        begin
            if (r == 5'd0)       read_reg = 32'd0;     // R0 = 0
            else if (r == 5'd30) read_reg = pc_in;     // R30 = PC
            else                 read_reg = regs[r];   // normal regs 
        end
    endfunction

    assign busA = read_reg(Rs);
    assign busB = read_reg(Rt);
    assign busP = read_reg(Rp);

    // Synchronous write 
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'd0;
        end else begin
            if (RegWr) begin
                // never write on R0 or R30
                if ((Rd != 5'd0) && (Rd != 5'd30)) begin
                    // R31 writable ONLY when RegDst=1 (CALL)
                    if ((Rd != 5'd31) || RegDst)
                        regs[Rd] <= busW;
                end
            end

            regs[5'd0] <= 32'd0;
        end
    end
endmodule
