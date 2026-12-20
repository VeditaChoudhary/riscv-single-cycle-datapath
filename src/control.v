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
// File     	: control.v
// Desc     	: This is an implementation of the control unit.
// -----------------------------------------------------------------------------*/

`timescale 1ns/1ps

module control (
    input [6:0] opcode,
    input [2:0] func3,
    input [6:0] func7,
    output reg [3:0] alu_ctrl
);

localparam OP_R_TYPE = 7'b0110011;

// Same encoding as alu.v
localparam ALU_AND  = 4'b0000;
localparam ALU_OR   = 4'b0001;
localparam ALU_ADD  = 4'b0010;
localparam ALU_XOR  = 4'b0011;
localparam ALU_SLL  = 4'b0100;
localparam ALU_SRL  = 4'b0101;
localparam ALU_SUB  = 4'b0110;
localparam ALU_SRA  = 4'b0111;
localparam ALU_SLT  = 4'b1000;
localparam ALU_SLTU = 4'b1001;

// RISC-V R-type: func3 picks the operation, func7 bit 5 picks SUB vs ADD and SRA vs SRL
always @(*)
begin
    alu_ctrl = ALU_ADD;
    if (opcode == OP_R_TYPE)
    begin
        case (func3)
            3'b000: alu_ctrl = func7[5] ? ALU_SUB : ALU_ADD;
            3'b001: alu_ctrl = ALU_SLL;
            3'b010: alu_ctrl = ALU_SLT;
            3'b011: alu_ctrl = ALU_SLTU;
            3'b100: alu_ctrl = ALU_XOR;
            3'b101: alu_ctrl = func7[5] ? ALU_SRA : ALU_SRL;
            3'b110: alu_ctrl = ALU_OR;
            3'b111: alu_ctrl = ALU_AND;
        endcase
    end
end

endmodule