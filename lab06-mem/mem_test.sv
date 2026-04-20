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
module mem_test ( input logic clk, 
                  output logic read, 
                  output logic write, 
                  output logic [4:0] addr, 
                  output logic [7:0] data_in,     // data TO memory
                  input  wire [7:0] data_out     // data FROM memory
                );
// SYSTEMVERILOG: timeunit and timeprecision specification
timeunit 1ns;
timeprecision 1ns;

// SYSTEMVERILOG: new data types - bit ,logic
bit         debug = 1;
logic [7:0] rdata;      // stores data read from memory for checking

// Instance of the memory module (DUT)
mem dut (
    .clk(clk),
    .read(read),
    .write(write),
    .addr(addr),
    .data_in(data_in),
    .data_out(data_out)
);

// Monitor Results
initial begin
    $timeformat ( -9, 0, " ns", 9 );
    #40000ns $display ( "MEMORY TEST TIMEOUT" );
    $finish;
end

initial
  begin: memtest
    int error_status;

    $display("Clear Memory Test");

    // כתיבה של 0 לכל כתובת
    for (int i = 0; i < 32; i++) begin
        write_mem(i, 8'h00, 1);
    end
       
    // קריאה ובדיקה
    error_status = 0;  // איפוס
    for (int i = 0; i < 32; i++) begin 
        read_mem(i, 1);
        if (rdata != 8'h00) begin
            $display("Error at addr %d: expected 00, got %h", i, rdata);
            error_status++;  // ספירת שגיאות
        end
    end

    // print results of test
    prints_status(error_status);

    $display("Data = Address Test");

    // כתיבה של i לכל כתובת i
    for (int i = 0; i < 32; i++) begin
        write_mem(i, i[7:0], 1);
    end
       
    // קריאה ובדיקה
    error_status = 0;  // איפוס
    for (int i = 0; i < 32; i++) begin
        read_mem(i, 1);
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
    input logic dbg = 0  // ברירת מחדל ללא הדפסה
);
    @(posedge clk);  // סנכרון
    write = 1'b1;
    read = 1'b0;
    addr = addr_in;
    data_in = data_val;
    if (dbg)
        $display("Write: address %h, data %h", addr_in, data_val);
    @(posedge clk);
    #1ns;  // המתנה ל-#1ns בזיכרון
    write = 1'b0;  // איפוס
endtask

task read_mem(
    input [4:0] addr_in,
    input logic dbg = 0  // ברירת מחדל ללא הדפסה
);
    @(posedge clk);  // סנכרון
    read = 1'b1;
    write = 1'b0;
    addr = addr_in;
    data_in = 8'h00;
    if (dbg)
        $display("Read: address %h", addr_in);
    @(posedge clk);  // המתנה לקריאה
    #1ns;  // המתנה נוספת ל-non-blocking assignment בסוף posedge
    rdata = data_out;  // עכשיו data_out מעודכן
    if (dbg)
        $display("Read: address %h, data %h", addr_in, rdata);
    read = 1'b0;  // איפוס
endtask

function void prints_status(input int status);
    if (status == 0) begin
        $display("Test PASSED: No errors encountered");
    end else begin
        $display("Test FAILED: %d errors encountered", status);
    end
endfunction

endmodule
