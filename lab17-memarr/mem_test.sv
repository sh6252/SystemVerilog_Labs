///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : mem_test.sv
// Title       : Memory Testbench Module
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Defines the Memory interface testbench module with 
// clk port, modport and methods
// Notes       :
// Memory Specification: 8x32 memory
//   Memory is 8-bits wide and address range is 0 to 31.
//   Memory access is synchronous.
//   The Memory is written on the positive edge of clk when "write" is high.
//   Memory data is driven onto the "data" bus when "read" is high.
//   The "read" and "write" signals should not be simultaneously high.
//
///////////////////////////////////////////////////////////////////////////
//
module mem_test (
    mem_intf.tb mbus1,
    mem_intf.tb mbus2
);
// SYSTEMVERILOG: timeunit and timeprecision specification
timeunit 1ns;
timeprecision 1ns;

// SYSTEMVERILOG: new data types - bit, logic
bit         debug = 1;
logic [7:0] rdata;      // stores data read from memory for checking
//logic [7:0] addr_vec[logic[4:0]];
logic [12:0] addr_vec[$];
int size;
logic [12:0] tmp;


class mem_class;
    randc bit [4:0] addr;
    rand bit [7:0] data;
    bit [7:0] rdata;
   

    virtual interface mem_intf vif;

    covergroup cg ;
    address: coverpoint this.addr;
    d_in: coverpoint this.data {
        bins uc_in = {[8'h41:8'h5a]};
        bins lc_in = {[8'h61:8'h7a]};
        bins other_in[] = default;
    }
    d_out: coverpoint this.rdata {
        bins uc_out = {[8'h41:8'h5a]};
        bins lc_out = {[8'h61:8'h7a]};
        bins other_out[] = default;
    }
endgroup


    function new(input bit[4:0] addr, input bit[7:0] data);
        this.addr = addr;
        this.data = data;
	cg=new();
    endfunction

    function void configure(virtual interface mem_intf aif);
        vif = aif;
        if (vif == null) $display("vif configure error");
    endfunction

    // Constraint עבור טווח כתובות
    constraint address_range {
        addr inside {[5'h00:5'h1f]};
    }

    // Constraint עבור אותיות בלבד (ASCII אותיות גדולות וקטנות)
    constraint letters_only {
        data dist { [8'h41 : 8'h5A] :/ 80, [8'h61 : 8'h7A] :/ 20 };
    }

    // SYSTEMVERILOG: default task input argument values
    task write_mem(input debug = 0);
        @(negedge vif.clk);
        vif.write <= 1;
        vif.read  <= 0;
        vif.addr  <= this.addr;
        vif.data_in  <= this.data;
        @(negedge vif.clk);
        vif.write <= 0;
        if (debug == 1)
            $display("Write - Address:%d  Data:%c", this.addr, this.data);
    endtask
  
    // SYSTEMVERILOG: default task input argument values
    task read_mem(input debug = 0,input bit[4:0]  addr=this.addr);
        @(negedge vif.clk);
        vif.write <= 0;
        vif.read  <= 1;
        vif.addr  <= addr;
        @(negedge vif.clk);
        vif.read <= 0;
        this.rdata = vif.data_out;
        if (debug == 1) 
            $display("Read  - Address:%d  Data:%c", addr, this.rdata);
    endtask
endclass



// יצירת אובייקט מהקלאס
mem_class mem_cls;



// ניטור תוצאות
initial begin
    $timeformat(-9, 0, " ns", 9);
    // SYSTEMVERILOG: Time Literals
    #40000ns $display("MEMORY TEST TIMEOUT");
    $finish;
end

initial begin: memtest
    int error_status, ok;
    mem_cls = new(0, 0);
    mem_cls.configure(mbus1);

//addr_vec=new[32];
//foreach(addr_vec[i]) addr_vec[i] = 8'bx;

mem_cls.cg.start();
    $display("Data = Address Test");
    // SYSTEMVERILOG: enhanced for loop
    
    for (int i = 0; i < 32; i++) begin
        ok = mem_cls.randomize();
        if (!ok)
            $error("Randomization Failed");
        mem_cls.write_mem(1);
	@(posedge mem_cls.vif.clk);
        //mem_cls.read_mem(1);
	mem_cls.cg.sample();
	addr_vec.push_back({mem_cls.addr,mem_cls.data});
	//addr_vec[mem_cls.addr]=mem_cls.data;
	//error_status = checkit(i, mem_cls.rdata,mem_cls.rdata);
      
    end

size=addr_vec.size();
for(int i=0;i<size;i++)begin
	tmp=addr_vec[i];
	mem_cls.read_mem(1,tmp[12:8]);

        error_status = checkit(tmp[12:8], mem_cls.rdata,tmp[7:0]);

end
    


 //to assosiative array   
//if(addr_vec.first(index))
//	do begin
	//	mem_cls.read_mem(1,index);
          //      error_status = checkit(index, mem_cls.rdata,addr_vec[index]);
	//end
	//while(addr_vec.next(index));

//to dynamic array
    //for(int i=0;i<32;i++)begin
//	    if(addr_vec[i]!==8'bx)begin
  //  		    mem_cls.read_mem(1,i);
//	            @(posedge mem_cls.vif.clk);
//		    mem_cls.cg.sample();
  //                  error_status = checkit(i, mem_cls.rdata,addr_vec[i]);
//	    end
  //  end
    mem_cls.cg.stop();
    // SYSTEMVERILOG: void function
    printstatus(error_status);

    $finish;
end

function int checkit(input [4:0] address, input [7:0] actual, expected);
    static int error_status;   // static variable
    if (actual !== expected) begin
        $display("ERROR: Address:%0d  Data:%c  Expected:%c", address, actual, expected);
        // SYSTEMVERILOG: post-increment
        error_status++;
    end
    // SYSTEMVERILOG: function return
    return (error_status);
endfunction: checkit

// SYSTEMVERILOG: void function
function void printstatus(input int status);
    if (status == 0)
        $display("Test Passed - No Errors!");
    else
        $display("Test Failed with %d Errors", status);
endfunction

endmodule
