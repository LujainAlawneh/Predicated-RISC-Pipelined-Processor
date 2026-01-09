module pc_control (
    input  wire isJ,
    input  wire isCALL,
    input  wire isJR,
    output reg  Kill,
    output reg  [1:0] pcSrc
);
    always @(*) begin
        Kill  = 1'b0;
        pcSrc = 2'b00; // 00=PC+1, 01=J/CALL target, 10=JR target

        if (isJ || isCALL) begin
            Kill  = 1'b1;
            pcSrc = 2'b01;
        end else if (isJR) begin
            Kill  = 1'b1;
            pcSrc = 2'b10;
        end
    end
endmodule


