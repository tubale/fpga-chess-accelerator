// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_line_check(
    input logic [5:0] king_square,
    input logic [5:0] ini_square,
    output logic on_line,
    output logic [3:0] line_direction
);
logic [3:0] x, y, abs_x, abs_y;
logic same_x, same_y, same_diagonal;
assign x = {1'b0, ini_square[2:0]} - {1'b0, king_square[2:0]};
    assign y = {1'b0, ini_square[5:3]} - {1'b0, king_square[5:3]};
    assign abs_x = x[3] ? -x : x;
    assign abs_y = y[3] ? -y : y;
    assign same_x = (x == 4'd0) & (y != 4'd0);
    assign same_y = (y == 4'd0) & (x != 4'd0);
    assign same_diagonal = (abs_x == abs_y) & (x != 4'd0);
    assign on_line = same_x | same_y | same_diagonal;
    // 0-3 N,S,E,W  4-7 NE,NW,SE,SW (same numbering as t11_ray_step)
    always_comb begin
        if (same_x) line_direction = y[3] ? 4'd1 : 4'd0;
        else if (same_y) line_direction = x[3] ? 4'd3 : 4'd2;
        else line_direction = {2'b01, y[3], x[3]};
    end
endmodule
