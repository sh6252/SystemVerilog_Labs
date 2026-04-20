class downcounter extends counter;
	function new(input int initial_value=0);
		super.new(initial_value);
	endfunction

	function void next(); begin
		load(count-1);
		$display("the down new value is: %0d",count);
	end
	endfunction:next
endclass :downcounter
