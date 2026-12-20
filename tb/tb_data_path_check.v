`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// tb_data_path_check.v: self-checking testbench for the R-type datapath.
//
// Runs the 16-instruction program in instructions.mem and checks, for every
// instruction, (1) the ALU result and (2) that the result was written back to rd.
// Expected values come from a reference model of the RISC-V ISA (see README).
// Prints PASS/FAIL per instruction and a summary.
// -----------------------------------------------------------------------------
module tb_data_path_check;

localparam INST_WIDTH = 32;
localparam DATA_WIDTH = 32;
localparam REG_WIDTH  = 64;
localparam MEM_SIZE   = 16;
localparam N_INSTR    = 16;

reg clk = 0;
reg reset = 1;
reg rd_en = 1;
wire [DATA_WIDTH-1:0] alu_result;

always #5 clk = ~clk;

data_path #(
    .INST_WIDTH(INST_WIDTH),
    .DATA_WIDTH(DATA_WIDTH),
    .REG_WIDTH(REG_WIDTH),
    .MEM_SIZE(MEM_SIZE)
) DUT (
    .clk(clk),
    .reset(reset),
    .rd_en(rd_en),
    .alu_result(alu_result)
);

reg [DATA_WIDTH-1:0] expected [0:N_INSTR-1];
reg [8*24-1:0]       asm      [0:N_INSTR-1];
integer i, errors;
reg [4:0] rd;

initial begin
    expected[0] = 32'h00000038; asm[0] = "add x5, x6, x7";
    expected[1] = 32'hffffffec; asm[1] = "sub x28, x29, x30";
    expected[2] = 32'hffffffec; asm[2] = "sll x31, x28, x29";
    expected[3] = 32'h00000033; asm[3] = "or x8, x9, x18";
    expected[4] = 32'h00000008; asm[4] = "and x19, x20, x21";
    expected[5] = 32'h00000005; asm[5] = "xor x22, x23, x24";
    expected[6] = 32'h00000001; asm[6] = "slt x25, x26, x27";
    expected[7] = 32'h00000000; asm[7] = "srl x13, x14, x15";
    expected[8] = 32'h00000001; asm[8] = "sra x16, x17, x10";
    expected[9] = 32'h00000024; asm[9] = "add x6, x5, x31";
    expected[10] = 32'hfffffffc; asm[10] = "or x29, x30, x31";
    expected[11] = 32'h00000000; asm[11] = "and x21, x22, x23";
    expected[12] = 32'h00000019; asm[12] = "xor x12, x11, x10";
    expected[13] = 32'h0000000e; asm[13] = "sll x23, x24, x25";
    expected[14] = 32'hfffffff7; asm[14] = "sub x20, x19, x18";
    expected[15] = 32'hffffffff; asm[15] = "or x26, x27, x28";
end

initial begin
    $dumpfile("data_path.vcd");
    $dumpvars(0, tb_data_path_check);
    errors = 0;

    // Hold reset for one rising edge, then release
    #12 reset = 0;

    // The first instruction reaches the ALU after the next rising edge (synchronous memory read).
    // Each clock: check this instruction's ALU result, and that the previous one was written to its rd.
    @(posedge clk);
    for (i = 0; i <= N_INSTR; i = i + 1) begin
        @(negedge clk);                                  // signals have settled
        if (i > 0) begin
            if (DUT.DECODE.RF.registers[rd][DATA_WIDTH-1:0] !== expected[i-1]) begin
                $display("FAIL  %0s  x%0d = %h after write-back, expected %h",
                         asm[i-1], rd, DUT.DECODE.RF.registers[rd][DATA_WIDTH-1:0], expected[i-1]);
                errors = errors + 1;
            end else
                $display("PASS  %-20s -> %h", asm[i-1], expected[i-1]);
        end
        if (i < N_INSTR) begin
            rd = DUT.instruction[11:7];
            if (alu_result !== expected[i]) begin
                $display("FAIL  %0s  ALU = %h, expected %h", asm[i], alu_result, expected[i]);
                errors = errors + 1;
            end
        end
    end

    if (errors == 0) $display("\nALL %0d INSTRUCTIONS PASSED", N_INSTR);
    else             $display("\n%0d CHECK(S) FAILED", errors);
    $finish;
end

endmodule
