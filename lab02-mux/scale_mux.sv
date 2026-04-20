module scale_mux
#( parameter WIDTH = 1)
(
       	input [WIDTH-1:0] in_a,
	input [WIDTH-1:0] in_b,
	input sel_a,
	output logic  [WIDTH-1:0] out
);

timeunit 1ns;
timeprecision 100ps;

always_comb 
	out<=(sel_a)?in_a:in_b;
endmodule

