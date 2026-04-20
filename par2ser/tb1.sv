import drvr::*;
import monitor::*;
module tb ();
   reg clk;
   reg load;
   reg [7:0] parallel_in;
   reg rstn;
   wire	     serial_out;
   
   localparam NUM_ITEMS = 10;
   
   //-----
   // Clock generator
   //----
   initial begin
      clk = '0;
      forever clk = #10ns ~clk;      
   end

   //-----
   // Reset generator
   //----
initial begin
rstn='1;
#10ns rstn='0;
   //-----
   // Generator
   //----
      
   //reg [NUM_ITEMS-1:0] [7:0] parallel_in_gen;
//
   //initial begin
   //   // Generate here all random inputs at time = 0
   //   //  This is NOT ideal, since uses lots of storage, but is required in Verilog TB
   //   for (int i = 0; i < NUM_ITEMS; i++)
	//parallel_in_gen [i] = $random () % (2^8);
   //   
   //end

   //-----
   // Signal driver
   //----
//   int item_cntr = 0;
   data_in mbus_in(clk);
   data_out mbus_out(clk);
   driver drv;
   out_monitor mon_out;
   in_monitor mon_in;
   int cnt_error;
   
   initial begin
      // Give legal initial state to all inputs at time = 0
      
      drv=new(mbus_in.dvr);
      mon_out=new(mbus_out.mntr);
      mon_in=new(mbus_in.mntr);


      drv.vif.cb.load = '0;
      //parallel_in = '0; // not strictly required. But cleaner
      @ (posedge rstn); // wait for reset to be raised
      repeat (5) @ (posedge clk); 

      repeat (NUM_ITEMS) begin
	 @ (posedge clk); // Good to ensure that drive at a clock edge. 
	 //#1; // We won't discuss this here, but is required 
	 drv.vif.cb.load = '1;
    drv.rand_and_send();
	 @ (posedge clk);
	 drv.vif.cb.load = '0;	 
	 
	 // Design assumption is that no new parallel data while is being serialized
	 repeat (8) @ (posedge clk);
	 if(mon_in.vif.cb.parallel_in!==mon_out.parallel_out) begin 
      $error("ERROR: EXPECTED: %b ACTUAL: %b",mon_in.vif.cb.parallel_in,mon_out.parallel_in);
      cnt_error++;
    end
   end // repeat (NUM_ITEMS)

      repeat (10) @ (posedge clk);  // flush time for design
      $finish ();      // End the simulation when stimuli are done
   end // initial begin

   
   //-----
   // Signal monitor
   //----
   reg [NUM_ITEMS-1:0] [7:0] parallel_in_mon;
   int			     mon_item_cnt = 0;
   
   reg [NUM_ITEMS-1:0] [7:0] serial_in_mon;
   int			     mon_cycle_cnt = 0;   
   
   initial begin
      forever begin // monitor is always on. Never controls simulation execution
	 @ (posedge clk);
	 if (load == 1'b1) begin
	    parallel_in_mon [mon_item_cnt] <= parallel_in;
	 
`ifdef MONITOR_LOG_ON
	 $display ("TIME [%0t] : ITEM %0d : Received parallel in: %h", $time (), mon_item_cnt, parallel_in);	 
`endif
	 
	    @ (posedge clk); // According to design spec, serial output starts on next cycle
	    mon_cycle_cnt = 0;	 
	    repeat (8) begin
	       serial_in_mon [mon_item_cnt] [mon_cycle_cnt++] <= serial_out;
`ifdef MONITOR_LOG_ON	        
	       $display ("TIME [%0t] : Received serial out [%0d] = %b", $time (), (mon_cycle_cnt - 1),serial_out );	    
`endif	    
	       @ (posedge clk); // move to next serial output	    
	    end
	    ++mon_item_cnt;
	 end // if (load == 1'b1)	 	 
      end // forever begin      
   end // initial begin   

   //-----
   // Scoreboard
   //----
   int error_cnt = 0;
   
   final begin  // executes after $finish
      for (int i = 0; i < NUM_ITEMS; i++) begin
	 for (int j =0; j < 8; j++) // order of output starts from LSB
	   if (serial_in_mon [i] [j] !== parallel_in_mon [i] [j]) begin  // use !== to capture 'x'
	      $error ("Error in item %0d, bit %0d : EXPECTED : %b, ACTUAL : %b", i, j, parallel_in_mon [i] [j], serial_in_mon [i] [j]);
	      error_cnt++;
	   end
      end

      if (error_cnt != 0) $display ("TEST FAIL");
      else $display ("\n\nTEST PASS\n\n");
   end

   
   parallel_to_serial
     dut
       (mbus_in(mbus_in.dut),
       mbus_out(mbus_out.dut));
   

endmodule


