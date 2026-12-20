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
// File     	: register_file.v
// Desc     	: This is an implementation of register file.
// -----------------------------------------------------------------------------*/



`timescale 1ns/1ps
module register_file #(
    parameter INST_WIDTH = 32,
    parameter REG_WIDTH  = 64
)
(   input clk,
    input [4:0] rd_reg_1,
    input [4:0] rd_reg_2,
    input [4:0] wr_reg,
    input [INST_WIDTH-1:0] wr_data,
    output reg [INST_WIDTH-1:0] rd_data_1,
    output reg [INST_WIDTH-1:0] rd_data_2
);

reg [REG_WIDTH-1:0] registers [0:31];
integer i;

initial
begin
    $readmemh("registers.mem", registers);
end

always @(*)
begin
    rd_data_1 = registers[rd_reg_1];
end

always @(*)
begin
    rd_data_2 = registers[rd_reg_2];
end

always @(posedge clk)
begin
    registers[wr_reg] <= wr_data;
end

endmodule
