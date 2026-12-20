/* -----------------------------------------------------------------------------
MIT License

Copyright (c) 2025 Drexel Distributed, Intelligent, and Scalable COmputing (DISCO) Lab

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
// Author   	: 
// Email    	: 
// Date     	: 
// File     	: execute.v
// Desc     	: This is an implementation of execute stage.
// -----------------------------------------------------------------------------*/



`timescale 1ns/1ps

module execute #(
    parameter INST_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter SHIFT = 2  
) (
    input [INST_WIDTH-1:0] instruction,
    input [DATA_WIDTH-1:0] rd_data_1,   
    input [DATA_WIDTH-1:0] rd_data_2,
    input  [3:0] ALUctrl,
    output [DATA_WIDTH-1:0] alu_result,
    output n_flag,
    output z_flag,
    output c_flag,
    output v_flag
);

// R-type: both ALU operands come from the register file
alu #(
    .DATA_WIDTH(DATA_WIDTH)
) ALU (
    .x(rd_data_1),
    .y(rd_data_2),
    .ALUctrl(ALUctrl),
    .out_result(alu_result),
    .n_flag(n_flag),
    .z_flag(z_flag),
    .c_flag(c_flag),
    .v_flag(v_flag)
);

endmodule

