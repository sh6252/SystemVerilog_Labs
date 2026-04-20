interface data_in(input logic clk);
  logic load;
  logic [7:0] parallel_in;
  logic serial_out;

  modport dvr( input  clk, serial_out,
               output load, parallel_in );

  modport dut( input  clk, load, parallel_in,
               output serial_out );

  default clocking cb @(posedge clk);
    output load;
    output parallel_in;
    input  serial_out;
  endclocking
endinterface
interface data_out(input logic clk);
  logic serial_out;

  modport dut ( input  clk,
                output serial_out);

  modport mntr( input clk, serial_out);

  default clocking cb @(posedge clk);
    
    input serial_out;
  endclocking
endinterface
