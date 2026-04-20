module counter
#(parameter WIDTH = 5)
(
    input clk,
    input rst_,  // Active-low reset
    input load,
    input enable,
    input [WIDTH-1:0] data,
    output logic [WIDTH-1:0] count
);

timeunit 1ns;
timeprecision 100ps;

always @(posedge clk or negedge rst_)
begin
    if (!rst_)  // Reset active when rst_ is low
        count <= '0;
    else begin
        if (load)
            count <= data;
        else if (enable)
            count <= count + 1;  // Use non-blocking for increment
        else
            count <= count;  // Explicitly keep value (optional)
    end
end

endmodule
