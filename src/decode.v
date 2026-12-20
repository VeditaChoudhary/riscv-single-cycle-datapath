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
// File     	: decode.v
// Desc     	: This is an implementation of the decode stage.
// -----------------------------------------------------------------------------*/



`timescale 1ns/1ps

module decode #(
    parameter INST_WIDTH = 32,
    parameter DATA_WIDTH = 32,
    parameter REG_WIDTH = 64
) (
    input clk,
    input [INST_WIDTH-1:0] instruction,
    input [DATA_WIDTH-1:0] wr_data,
    output [DATA_WIDTH-1:0] rd_data_1,
    output [DATA_WIDTH-1:0] rd_data_2,
    output [3:0] alu_ctrl
);

// Split the R-type instruction into its fields
wire [6:0] opcode = instruction[6:0];
wire [4:0] rd     = instruction[11:7];
wire [2:0] func3  = instruction[14:12];
wire [4:0] rs1    = instruction[19:15];
wire [4:0] rs2    = instruction[24:20];
wire [6:0] func7  = instruction[31:25];

// Read rs1/rs2; write the result of this instruction back to rd on the next clock edge
register_file #(
    .INST_WIDTH(DATA_WIDTH),
    .REG_WIDTH(REG_WIDTH)
) RF (
    .clk(clk),
    .rd_reg_1(rs1),
    .rd_reg_2(rs2),
    .wr_reg(rd),
    .wr_data(wr_data),
    .rd_data_1(rd_data_1),
    .rd_data_2(rd_data_2)
);

control CTRL (
    .opcode(opcode),
    .func3(func3),
    .func7(func7),
    .alu_ctrl(alu_ctrl)
);

endmodule
