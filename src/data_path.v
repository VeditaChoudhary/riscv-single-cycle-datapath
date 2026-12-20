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
// File     	: data_path.v
// Desc     	: This is an implementation of R-Type instruction datapath.
// -----------------------------------------------------------------------------*/


`timescale 1ns/1ps

module data_path #(
    parameter INST_WIDTH = 32,
    parameter MEM_SIZE = 16,
    parameter REG_WIDTH = 64,
    parameter DATA_WIDTH = 32
) (
    input clk,
    input reset,
    input rd_en,
    output [DATA_WIDTH-1:0] alu_result
);

wire [$clog2(MEM_SIZE)-1:0] pc;
wire [INST_WIDTH-1:0]       instruction;
wire [DATA_WIDTH-1:0]       rd_data_1, rd_data_2, wr_data;
wire [3:0]                  alu_ctrl;
wire                        n_flag, z_flag, c_flag, v_flag;

// Fetch: program counter
fetch #(
    .INST_WIDTH(INST_WIDTH),
    .MEM_SIZE(MEM_SIZE)
) FETCH (
    .clk(clk),
    .reset(reset),
    .pc(pc)
);

// Instruction memory (synchronous read: the instruction at pc appears one clock later)
inst_mem #(
    .INST_WIDTH(INST_WIDTH),
    .MEM_SIZE(MEM_SIZE)
) IMEM (
    .clk(clk),
    .rd_en(rd_en),
    .rd_addr(pc),
    .instruction(instruction)
);

// Decode: register file read/write and control unit
decode #(
    .INST_WIDTH(INST_WIDTH),
    .DATA_WIDTH(DATA_WIDTH),
    .REG_WIDTH(REG_WIDTH)
) DECODE (
    .clk(clk),
    .instruction(instruction),
    .wr_data(wr_data),
    .rd_data_1(rd_data_1),
    .rd_data_2(rd_data_2),
    .alu_ctrl(alu_ctrl)
);

// Execute: ALU
execute #(
    .INST_WIDTH(INST_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
) EXECUTE (
    .instruction(instruction),
    .rd_data_1(rd_data_1),
    .rd_data_2(rd_data_2),
    .ALUctrl(alu_ctrl),
    .alu_result(alu_result),
    .n_flag(n_flag),
    .z_flag(z_flag),
    .c_flag(c_flag),
    .v_flag(v_flag)
);

// Write back: result goes to rd
write_back #(
    .INST_WIDTH(DATA_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
) WB (
    .alu_result(alu_result),
    .wr_data_reg(wr_data)
);

endmodule