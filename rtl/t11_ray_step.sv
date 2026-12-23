// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_ray_step(
    input logic [3:0] direction_r, //0-3 N,S,E,W  4-7 NE,NW,SE,SW  8-15 knight jumps
    input logic first_step_r,
    input logic [5:0] king_square_after_move, scan_square_r,
    output logic [5:0] probe_square, // next square
    output logic probe_off_board //stepped off the board
);
    logic [5:0] step_origin_sq;
    logic [3:0] x, y, next_x, next_y;

    assign step_origin_sq = first_step_r ? king_square_after_move : scan_square_r;

    always_comb begin
         case(direction_r)
         4'd0: {x, y} = {4'h0,4'h1};
         4'd1:    {x, y} = {4'h0, 4'hF};   // S
         4'd2:    {x, y} = {4'h1, 4'h0};   // E
         4'd3:    {x, y} = {4'hF, 4'h0};   // W
         4'd4:    {x, y} = {4'h1, 4'h1};   // NE
         4'd5:    {x, y} = {4'hF, 4'h1};   // NW
         4'd6:    {x, y} = {4'h1, 4'hF};   // SE
         4'd7:    {x, y} = {4'hF, 4'hF};   // SW
         4'd8:    {x, y} = {4'h1, 4'h2};
         4'd9:    {x, y} = {4'hF, 4'h2};
         4'd10:   {x, y} = {4'h1, 4'hE};
         4'd11:   {x, y} = {4'hF, 4'hE};
         4'd12:   {x, y} = {4'h2, 4'h1};
         4'd13:   {x, y} = {4'hE, 4'h1};
         4'd14:   {x, y} = {4'h2, 4'hF};
        default: {x, y} = {4'hE, 4'hF};
         endcase
    end

    assign next_x = {1'b0, step_origin_sq[2:0]} + x;
    assign next_y = {1'b0, step_origin_sq[5:3]} + y;

    assign probe_off_board = next_x [3] | next_y[3];
    assign probe_square = {next_y[2:0], next_x[2:0]};
endmodule