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
// File     	: inst_mem.v
// Desc     	: This is an implementation of instruction memory.
// -----------------------------------------------------------------------------*/


`timescale 1ns/1ps

module inst_mem #(
    parameter INST_WIDTH = 32,
    parameter MEM_SIZE = 16
    )
    (
    input clk,
    input rd_en,
    input [$clog2(MEM_SIZE)-1:0] rd_addr,
    output reg [INST_WIDTH-1:0] instruction
);

(*ram_style = "block" *) reg [INST_WIDTH-1:0] memory [0:MEM_SIZE-1]; 

//read a memory file using readmemh
initial
begin
    $readmemh("instructions.mem", memory);
end    

// Instruction Memory
always @(posedge clk)
begin
    if(rd_en)
    begin
        instruction <= memory[rd_addr];
    end     
end

endmodule



