///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : top.sv
// Title       : top module for Memory labs 
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Defines the top module for memory labs
// Notes       :
// Memory Lab - top-level 
// A top-level module which instantiates the memory and mem_test modules
// 
///////////////////////////////////////////////////////////////////////////
module top;
    timeunit 1ns;
    timeprecision 1ns;

    // הגדרת השעון בלבד
    bit clk;

    // יצירת ה-interface עם clk
    mem_if mbus (.clk(clk));

    // חיבור המודולים עם modport
    mem_test test (.mbus(mbus.tb_port));

    mem memory (.mbus(mbus.mem_port));

    // יצירת השעון
    always #5 clk = ~clk;
endmodule
