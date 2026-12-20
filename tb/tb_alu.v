`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// tb_alu.v: exhaustive ALU test at 4-bit width.
// Every operation is checked for every pair of 4-bit inputs (16 x 16 x 10 cases),
// including the N, Z, C and V flags, against a reference written independently.
// -----------------------------------------------------------------------------
module tb_alu;

localparam W = 4;
reg  [W-1:0] x, y;
reg  [3:0]   ctrl;
wire [W-1:0] result;
wire n, z, c, v;

alu #(.DATA_WIDTH(W)) DUT (
    .x(x), .y(y), .ALUctrl(ctrl),
    .out_result(result), .n_flag(n), .z_flag(z), .c_flag(c), .v_flag(v)
);

integer xi, yi, k, errors, checks;
reg [W-1:0] exp_r;
reg exp_c, exp_v;
reg [W:0] wide;
reg [3:0] ops [0:9];

initial begin
    ops[0]=4'b0000; ops[1]=4'b0001; ops[2]=4'b0010; ops[3]=4'b0011; ops[4]=4'b0100;
    ops[5]=4'b0101; ops[6]=4'b0110; ops[7]=4'b0111; ops[8]=4'b1000; ops[9]=4'b1001;
    errors = 0; checks = 0;
    for (k = 0; k < 10; k = k + 1)
    for (xi = 0; xi < 16; xi = xi + 1)
    for (yi = 0; yi < 16; yi = yi + 1) begin
        x = xi; y = yi; ctrl = ops[k];
        exp_c = 0; exp_v = 0;
        case (ctrl)
            4'b0000: exp_r = x & y;
            4'b0001: exp_r = x | y;
            4'b0010: begin wide = x + y; exp_r = wide[W-1:0]; exp_c = wide[W];
                           exp_v = ($signed(x) + $signed(y) > 7) || ($signed(x) + $signed(y) < -8); end
            4'b0011: exp_r = x ^ y;
            4'b0100: exp_r = x << y[1:0];
            4'b0101: exp_r = x >> y[1:0];
            4'b0110: begin exp_r = x - y; exp_c = (x >= y);   // carry = no borrow
                           exp_v = ($signed(x) - $signed(y) > 7) || ($signed(x) - $signed(y) < -8); end
            4'b0111: exp_r = $signed(x) >>> y[1:0];
            4'b1000: exp_r = ($signed(x) < $signed(y)) ? 1 : 0;
            4'b1001: exp_r = (x < y) ? 1 : 0;
        endcase
        #1;
        checks = checks + 1;
        if (result !== exp_r || n !== exp_r[W-1] || z !== (exp_r == 0) || c !== exp_c || v !== exp_v) begin
            if (errors < 10)
                $display("FAIL ctrl=%b x=%h y=%h: got r=%h nzcv=%b%b%b%b, expected r=%h nzcv=%b%b%b%b",
                         ctrl, x, y, result, n, z, c, v, exp_r, exp_r[W-1], exp_r == 0, exp_c, exp_v);
            errors = errors + 1;
        end
    end
    if (errors == 0) $display("ALU: all %0d cases passed", checks);
    else             $display("ALU: %0d of %0d cases failed", errors, checks);
    $finish;
end

endmodule
