module PredicateLogic #(parameter integer n = 1)(
    input  wire [n-1:0] in1,
    input  wire isRp,
    input  wire  Rp_Val,
    output wire [n-1:0] out
);

    wire sel;
	
    or  u2 (sel,isRp, ~ Rp_Val);

    assign out = sel ? in1 : {n{1'b0}};

endmodule
