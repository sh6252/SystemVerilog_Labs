///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : counter.sv
// Title       : Simple class
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Simple counter class
// Notes       :
// 
///////////////////////////////////////////////////////////////////////////

virtual class counter;
    protected int count;
    protected int min;
    protected int max;

    function new(input int initial_value=0,val1=-100,val2=100);
     begin
            check_limit(val1,val2);
	    check_set(initial_value);
    end
    endfunction : new
    local function void check_limit(input int val1,val2);
	begin
	    max = (val1 > val2) ? val1 : val2;
            min = (val1 > val2) ? val2 : val1;
	end
     endfunction: check_limit

    function void check_set(input int value);
	    if(value < min || value > max)begin
		    count=min;
		    $display("Warning: Value %0d is out of range [%0d, %0d]. Setting count to min_limit (%0d).", value, min, max, min);
	    end
	    else
		    count=value;
    endfunction: check_set

    function void load(input int val);
        begin
            check_set(val);
        end
    endfunction : load

    function int getcount();
        begin
            return count;
        end
    endfunction : getcount

    virtual function void next();
	    $display("COUNTER_NEXT");
    endfunction

endclass : counter
class downcounter extends counter;
	local bit borrow;
	static local int count_down;
	function new(input int initial_value=0,min=-100,max=100);
		super.new(initial_value,min,max);
		borrow=0;
		count_down++;
	endfunction

	static function int get_count_down();
		return (count_down);
	endfunction : get_count_down

	function void next(); begin
		if(count == min)begin 
			count=max;
			borrow=1;
		end else begin
			load(count-1);
			borrow=0;
		end
		$display("the new value is: %0d",count);
	end
	endfunction:next

	function bit get_borrow();
		return borrow;
	endfunction : get_borrow

endclass :downcounter

class upcounter extends counter;
	local bit carry;
	static local int count_up=0;
	function new(input int initial_value=0,min=-100,max=100);
		super.new(initial_value,min,max);
		carry=0;
		count_up++;
	endfunction

	virtual function void next(); begin
		if(count == max) begin
			count = min;
			carry=1;
		end
		else begin
			load(count+1);
			carry=0;
		end
		$display("the new value is: %0d",count);
	end

endfunction:next

	function bit get_carry();
		return carry;
	endfunction : get_carry

	static function int get_count_up();
		return (count_up);
	endfunction : get_count_up

endclass :upcounter


class timer;
     local upcounter hours;
     local upcounter minutes;
     local upcounter seconds;

     function new(input int hour=0,minute=0,second=0);
	     hours=new(hour,0,23);
	     minutes=new(minute,0,59);
	     seconds=new(second,0,59);
     endfunction

     function void load(input int hour=0,minute=0,second=0);
	     hours.check_set(hour);
	     minutes.check_set(minute);
	     seconds.check_set(second);
     endfunction :load

     function void showval();
	     $display("HOUR: %0d:%0d:%0d",hours.getcount(),minutes.getcount(),seconds.getcount());
     endfunction : showval

     function void next();
	     seconds.next();
	     if(!seconds.get_carry())
	     begin
		     showval();
		     return;
	     end
	     minutes.next();
	     if(!minutes.get_carry())
	     begin
		     showval();
		     return;
	     end
	     hours.next();
	     showval();
		

     endfunction : next


endclass:timer

module counterclass;
counter c;
upcounter uc;
upcounter uc2;
    initial begin
	    uc=new();
	c=uc;
	c.next();
	$cast(uc2,uc);
	uc2.next();
    $display("count : %0d",uc2.getcount());	
    end
endmodule : counterclass
