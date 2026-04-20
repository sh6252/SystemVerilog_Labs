package monitor;

class out_monitor;
	virtual data_out vif;
	logic [7:0] parallel_out;

	function new(virtual data_out vif);
		this.vif=vif;
		parallel_out='b0;
	endfunction

	task unit_outputs;
         parallel_out <= {vif.serial_out, parallel_out[7:1]};
	endtask

endclass

class in_monitor;
	virtual data_in vif;
	function new (virtual data_in vif);
		this.vif=vif;
	endfunction
endclass

endpackage
