///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : mem_test.sv
// Title       : Memory Testbench Module
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Defines the Memory testbench module
// Notes       :
// 
///////////////////////////////////////////////////////////////////////////
module mem_test (mem_if.tb_port mbus);
    timeunit 1ns;
    timeprecision 1ns;

    bit debug = 1;
    logic [7:0] rdata; // stores data read from memory for checking

    // Monitor Results
    initial begin
        $timeformat(-9, 0, " ns", 9);
        #40000ns $display("MEMORY TEST TIMEOUT");
        $finish;
    end

    initial begin: memtest
        int error_status;

        $display("Clear Memory Test");

        // כתיבה של 0 לכל כתובת
        for (int i = 0; i < 32; i++) begin
            write_mem(i, 8'h00, debug);
        end
       
        // קריאה ובדיקה
        error_status = 0; // איפוס
        for (int i = 0; i < 32; i++) begin 
            read_mem(i, rdata, debug);
            error_status = checkit(i, rdata, 8'h00); // בדיקה מול 0
        end

        // print results of test
        prints_status(error_status);

        $display("Data = Address Test");

        // כתיבה של i לכל כתובת i
        for (int i = 0; i < 32; i++) begin
            write_mem(i, i[7:0], debug);
        end
       
        // קריאה ובדיקה
        error_status = 0; // איפוס
        for (int i = 0; i < 32; i++) begin
            read_mem(i, rdata, debug);
            if (rdata != i[7:0]) begin
                $display("Error at addr %d: expected %h, got %h", i, i, rdata);
                error_status++;
            end
        end

        // print results of test
        prints_status(error_status);

        $display("All tests completed");
        $finish;
    end

    // tasks
    task write_mem(
        input [4:0] addr_in,
        input [7:0] data_val,
        input logic dbg = 0
    );
        @(negedge mbus.clk); // סנכרון
        mbus.write <= 1'b1;
        mbus.read <= 1'b0;
        mbus.addr <= addr_in;
        mbus.data_in <= data_val;
        @(negedge mbus.clk); // המתן מחזור נוסף לכתיבה
        if (dbg)
            $display("Write: address %h, data %h", addr_in, data_val);
        mbus.write <= 1'b0; // אפס את write
    endtask

    task read_mem(
        input [4:0] addr_in,
        output [7:0] rdata,
        input logic dbg = 0
    );
        @(negedge mbus.clk); // סנכרון
        mbus.read <= 1'b1;
        mbus.write <= 1'b0;
        mbus.addr <= addr_in;
        @(posedge mbus.clk); // המתן לעדכון של data_out
        rdata = mbus.data_out; // קרא את הערך לאחר העדכון
        mbus.read <= 1'b0;
        if (dbg)
            $display("Read: address %h, data %h", addr_in, rdata);
    endtask

    function int checkit (
        input [4:0] address,
        input [7:0] actual, expected
    );
        static int error_status;
        if (actual !== expected) begin
            $display("ERROR: Address: %h Data: %h Expected: %h", address, actual, expected);
            error_status++;
        end
        return (error_status);
    endfunction

    function void prints_status(input int status);
        if (status == 0) begin
            $display("Test PASSED: No errors encountered");
        end else begin
            $display("Test FAILED: %d errors encountered", status);
        end
    endfunction
endmodule
