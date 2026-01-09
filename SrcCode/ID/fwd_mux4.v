module fwd_mux4 (
    input  wire [31:0] BusX,
    input  wire [31:0] ALU_frw,
    input  wire [31:0] Mem_frw,
    input  wire [31:0] WBData_Mem,
    input  wire [1:0]  ForwardX,
    output reg  [31:0] BusX_val
);
    always @(*) begin
        case (ForwardX)
            2'b00: BusX_val = BusX;
            2'b01: BusX_val = ALU_frw;
            2'b10: BusX_val = Mem_frw;
            2'b11: BusX_val = WBData_Mem;
            default: BusX_val = BusX;
        endcase
    end
endmodule
