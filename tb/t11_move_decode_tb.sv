// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps
module tb_t11_move_decode;
    logic [11:0] candidate_move;
    logic [5:0] king_square;
    logic [5:0] ini_square, after_square, king_square_after_move;

    int passed = 0;
    int failed = 0;

    t11_move_decode dut(.candidate_move(candidate_move), .king_square(king_square),
    .ini_square(ini_square), .after_square(after_square), .king_square_after_move(king_square_after_move));

    task check(input logic correct, input string label);
        assert (correct === 1'b1) begin
            passed++;
        end else begin
            failed++;
        end
    endtask

    initial begin
        king_square = 6'd4; // King stays on e1

        // 1. Regular move: e2 -> e4.
        candidate_move = {6'd12, 6'd28}; 
        #5; //5 ns delay
        check({ini_square, after_square} === {6'd12, 6'd28},
              "regular move"); // === means checks if all bits match

        // 2. First square -> last square: a1 -> h8.
        candidate_move = {6'd0, 6'd63}; 
        #5;
        check({ini_square, after_square} === {6'd0, 6'd63},
              "first and last squares");

        // 3. Same source and destination: d4 -> d4.
        candidate_move = {6'd27, 6'd27}; 
        #5;
        check({ini_square, after_square} === {6'd27, 6'd27},
              "same square");

        $display("%0d passed, %0d failed", passed, failed);
        $finish;
    end
endmodule