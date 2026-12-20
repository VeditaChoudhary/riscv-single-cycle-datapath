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
// File     	: alu.v
// Desc     	: This is an implementation of an arithmetic logic unit.
// -----------------------------------------------------------------------------*/


`timescale 1ns/1ps

module alu #(
    parameter DATA_WIDTH = 4,
    localparam OTHER_LOCALS_AS_NEEDED = 0
) (
    input [DATA_WIDTH-1:0] x,
    input [DATA_WIDTH-1:0] y,
    input [3:0] ALUctrl,
    output reg [DATA_WIDTH-1:0] out_result,
    output reg n_flag,
    output reg z_flag,
    output reg c_flag,
    output reg v_flag
);



// ALU control encoding (set by control.v)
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

localparam SHAMT_WIDTH = $clog2(DATA_WIDTH);

//Implement AND, OR, ADDER/SUB, XOR
wire [DATA_WIDTH-1:0] and_out = x & y;
wire [DATA_WIDTH-1:0] or_out  = x | y;
wire [DATA_WIDTH-1:0] xor_out = x ^ y;

// One adder does both: x - y = x + ~y + 1
wire                  is_sub  = (ALUctrl == ALU_SUB) || (ALUctrl == ALU_SLT) || (ALUctrl == ALU_SLTU);
wire [DATA_WIDTH-1:0] y_in    = is_sub ? ~y : y;
wire [DATA_WIDTH:0]   sum     = {1'b0, x} + {1'b0, y_in} + is_sub;
wire [DATA_WIDTH-1:0] add_out = sum[DATA_WIDTH-1:0];
wire                  carry   = sum[DATA_WIDTH];
// Signed overflow: operands (after inversion) share a sign that the result doesn't
wire                  overflow = (x[DATA_WIDTH-1] == y_in[DATA_WIDTH-1]) &&
                                 (add_out[DATA_WIDTH-1] != x[DATA_WIDTH-1]);

//Implement SLL, SRL, SRA (shift amount = low bits of y)
wire [SHAMT_WIDTH-1:0] shamt  = y[SHAMT_WIDTH-1:0];
wire [DATA_WIDTH-1:0] sll_out = x << shamt;
wire [DATA_WIDTH-1:0] srl_out = x >> shamt;
wire [DATA_WIDTH-1:0] sra_out = $signed(x) >>> shamt;

// Set-less-than: signed uses N xor V from the subtraction; unsigned uses the borrow
wire [DATA_WIDTH-1:0] slt_out  = {{(DATA_WIDTH-1){1'b0}}, add_out[DATA_WIDTH-1] ^ overflow};
wire [DATA_WIDTH-1:0] sltu_out = {{(DATA_WIDTH-1){1'b0}}, ~carry};

//The final result (last MUX)
always @(*)
begin
    case (ALUctrl)
        ALU_AND:  out_result = and_out;
        ALU_OR:   out_result = or_out;
        ALU_ADD:  out_result = add_out;
        ALU_SUB:  out_result = add_out;
        ALU_XOR:  out_result = xor_out;
        ALU_SLL:  out_result = sll_out;
        ALU_SRL:  out_result = srl_out;
        ALU_SRA:  out_result = sra_out;
        ALU_SLT:  out_result = slt_out;
        ALU_SLTU: out_result = sltu_out;
        default:  out_result = {DATA_WIDTH{1'b0}};
    endcase

    n_flag = out_result[DATA_WIDTH-1];
    z_flag = (out_result == {DATA_WIDTH{1'b0}});
    // Carry and overflow only mean something for add/subtract
    c_flag = (ALUctrl == ALU_ADD || ALUctrl == ALU_SUB) ? carry    : 1'b0;
    v_flag = (ALUctrl == ALU_ADD || ALUctrl == ALU_SUB) ? overflow : 1'b0;
end


endmodule