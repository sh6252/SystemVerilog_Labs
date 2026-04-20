///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : flipflop_test.sv
// Title       : Flipflop Testbench Module
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Defines the Flipflop testbench module
// Notes       :
// 
///////////////////////////////////////////////////////////////////////////
module testflop ();
  timeunit 1ns;
  timeprecision 1ps;

  // Clock & signals
  logic clk = 1'b1;
  logic reset;
  logic [7:0] qin, qout;

  `define PERIOD 10

  // Clock generation
  always
    #(`PERIOD/2) clk = ~clk;

  // Device Under Test
  flipflop DUV (
    .clk(clk),
    .reset(reset),
    .qin(qin),
    .qout(qout)
  );

  // Clocking block
  clocking cb @(posedge clk);
    default input #1 output #4;
    output reset;
    output qin;
    input  qout;
  endclocking

  // Simulation sequence
  initial begin
    static logic [7:0] seq_data = 8'h00;

    // Waveform dumping for GUI
    $dumpfile("flipflop.vcd");
    $dumpvars(0, testflop);

    // Reset high for 3 clock cycles
    cb.reset <= 1'b1;
    repeat (3) @(posedge clk);
    cb.reset <= 1'b0;

    // Apply sequence to qin each cycle
    repeat (10) begin
      @(posedge clk);
      seq_data = seq_data + 1;
      cb.qin <= seq_data;
      $display("Cycle %0d: Driven qin=%0h, qout=%0h at time %0t",
               $time/`PERIOD, seq_data, cb.qout, $time);
    end

    #50 $finish;
  end

  // Monitor qout
  always @(posedge clk) begin
    #1;
    $display("Monitored: qout=%0h at time %0t", qout, $time);
  end

endmodule

