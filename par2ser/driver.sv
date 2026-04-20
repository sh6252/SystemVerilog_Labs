package drvr;
import gen::*;

class driver;
	generator gen_parallel;
	virtual data_in.dvr vif;
	int ok;
	function new(virtual data_in vif);
		gen_parallel=new();
		this.vif=vif;
	endfunction

	task rand_and_send();
			ok=gen_parallel.randomize();
			if(!ok) $display("Randomization Faild");
			vif.load <= 1'b1;
			@ (posedge vif.clk);
			vif.parallel_in<=gen_parallel.parallel_data;
			@ (posedge vif.clk);
			vif.load <= 1'b0;
	endtask

endclass

endpackage
