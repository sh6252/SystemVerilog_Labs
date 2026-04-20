import drvr::*;
import monitor::*;

module tb ();
   reg clk;
   reg rstn;

   localparam NUM_ITEMS = 10;

   
   int cnt_error;

   
   data_in mbus_in(clk);
   data_out mbus_out(clk);

   driver     drv;
   out_monitor mon_out;
   in_monitor  mon_in;

   //-----
   // Clock generator
   //-----
   initial begin
      clk = '0;
      forever #1ns clk = ~clk;
   end

   //-----
   // Reset generator
   //-----
   initial begin
      rstn = 1'b0;
      #15ns rstn = 1'b1;
   end

   //-----
   // Signal driver
   //-----
   initial begin

      drv     = new(mbus_in.dvr);
      mon_out = new(mbus_out.mntr);
      mon_in  = new(mbus_in.dut);

      drv.vif.load <= '0;

      @ (posedge rstn); // wait for reset to be raised

      repeat (NUM_ITEMS) begin

         drv.rand_and_send();
         
         repeat (8) begin @ (posedge clk);
                  mon_out.unit_outputs();   
         end
         @(posedge clk);
         if (mon_in.vif.parallel_in !=mon_out.parallel_out) begin
            $error("ERROR: EXPECTED: %b ACTUAL: %b",
                   mon_in.vif.parallel_in,
                   mon_out.parallel_out);
            cnt_error++;
         end
      end

      $finish;
   end

   
   //-----
   // DUT instance
   //-----
   parallel_to_serial dut (
      .mbus_in(mbus_in),
      .mbus_out(mbus_out)
   );

endmodule
