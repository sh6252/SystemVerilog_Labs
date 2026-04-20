interface mem_if (input logic clk);
    timeunit 1ns;
    timeprecision 1ns;

    logic [4:0] addr;
    logic [7:0] data_in;
    logic [7:0] data_out;
    logic read;
    logic write;

    // Modport עבור המודול mem
    modport mem_port (
        input clk, addr, data_in, read, write,
        output data_out
    );

    // Modport עבור ה-testbench
    modport tb_port (
        input clk, data_out,
        output addr, data_in, read, write
    );
endinterface
