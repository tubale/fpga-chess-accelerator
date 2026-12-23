// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps
module tb_t11_piece_square_selector;
    logic black_to_move, piece_found;

    logic [255:0] board_position;
    logic [5:0] search_start_square, selected_square;
    logic [3:0] selected_piece_type;

    int passed_checks = 0;
    int failed_checks = 0;

    t11_piece_square_selector dut (
        .curr_position(board_position),
        .current_sq(search_start_square),
        .active_turn(black_to_move),
        .found_sq(selected_square),
        .piece_type(selected_piece_type),
        .found_valid(piece_found)
    );

    task check_result(input logic condition_met, input string check_name);
        if (condition_met) begin
            passed_checks++;
        end else begin
            failed_checks++;
            $display("FAIL: %s (piece_found=%0d selected_square=%0d piece_type=%h)",
                     check_name, piece_found, selected_square, selected_piece_type);
        end
    endtask

    initial begin
        //test 1: An empty board produces no valid piece.
        board_position = '0;
        search_start_square = 0;
        black_to_move = 0;
        #5;
        check_result(piece_found === 1'b0, "empty board");

        //test 2: Include the rook on a1 when the search starts on a1.
        board_position[0 * 4 +: 4] = 4'h4;
        #5;
        check_result(piece_found && selected_square == 0 && selected_piece_type == 4'h4,
                     "white rook on start square");

        //test 3: Skip the black pawn on e7 when white is to move.
        board_position = '0;
        board_position[52 * 4 +: 4] = 4'h7;
        #5;
        check_result(piece_found === 1'b0, "white skips black piece");

        //test 4: Find the same e7 pawn when black is to move.
        black_to_move = 1;
        #5;
        check_result(piece_found && selected_square == 52 && selected_piece_type == 4'h7,
                     "black finds pawn on e7");

        //test 5: From c1, skip b1 and find the g1 knight before the h1 rook.
        board_position = '0;
        board_position[1 * 4 +: 4] = 4'h2;
        board_position[6 * 4 +: 4] = 4'h2;
        board_position[7 * 4 +: 4] = 4'h4;
        black_to_move = 0;
        search_start_square = 2;
        #5;
        check_result(piece_found && selected_square == 6 && selected_piece_type == 4'h2,
                     "nearest piece after the search start");

        //test 6: Find the white king when the search starts on h8.
        board_position = '0;
        board_position[63 * 4 +: 4] = 4'h6;
        search_start_square = 63;
        #5;
        check_result(piece_found && selected_square == 63 && selected_piece_type == 4'h6, "white king on h8");

        $display("%0d passed, %0d failed", passed_checks, failed_checks);
        $finish;
    end
endmodule
