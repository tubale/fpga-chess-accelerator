// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps

module move_selection_tb;

    logic clk = 0;
    logic rst_n = 1;
    logic start = 0;

    logic [255:0] current_board = 0;
    logic [11:0] move_i = 0;
    logic valid = 0;
    logic last = 0;

    logic [11:0] best_move;
    logic found_move, ready;

    integer errors = 0;

    // 10 ns clock period
    always #5 clk = ~clk;

    // Device Under Test
    t11_move_selection_engine dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .current_board(current_board),
        .move_i(move_i),
        .valid(valid),
        .last(last),
        .best_move(best_move),
        .found_move(found_move),
        .ready(ready)
    );

    // Put a piece at a square
    task automatic set_square(
        input logic [5:0] square,
        input logic [3:0] piece
    );
        begin
            current_board[{square, 2'b00} +: 4] = piece;
        end
    endtask

    // Send one candidate move into the pipeline
    task automatic send_move(
        input logic [5:0] from_sq,
        input logic [5:0] to_sq,
        input logic is_valid,
        input logic is_last
    );
        begin
            @(negedge clk);
            move_i = {from_sq, to_sq};
            valid = is_valid;
            last = is_last;
        end
    endtask

    // Start a fresh search
    task automatic begin_search;
        begin
            @(negedge clk);
            start = 1;
            valid = 0;
            last = 0;

            @(negedge clk);
            start = 0;
        end
    endtask

    // Wait for pipeline to finish and check result
    task automatic check_result(
        input logic [11:0] expected_move,
        input logic expected_found
    );
        integer cycles;
        begin
            @(negedge clk);
            valid = 0;
            last = 0;

            cycles = 0;
            while (!ready && cycles < 10) begin
                @(negedge clk);
                cycles = cycles + 1;
            end

            if (!ready) begin
                $display("FAIL: ready never asserted");
                errors = errors + 1;
            end
            else if (found_move !== expected_found) begin
                $display("FAIL: found_move expected %b, got %b",
                         expected_found, found_move);
                errors = errors + 1;
            end
            else if (expected_found &&
                     best_move !== expected_move) begin
                $display("FAIL: best_move expected %h, got %h",
                         expected_move, best_move);
                errors = errors + 1;
            end
            else begin
                $display("PASS: best_move=%h found=%b ready=%b",
                         best_move, found_move, ready);
            end
        end
    endtask

    initial begin
        $dumpfile("move_selection_engine.vcd");
        $dumpvars(0, move_selection_tb);

        // Reset
        #2 rst_n = 0;
        #2 rst_n = 1;

        // Set up test board
        // White rook on a1
        set_square(6'd0, 4'h4);

        // White bishop on c4
        set_square(6'd26, 4'h3);

        // White knight on g1
        set_square(6'd6, 4'h2);

        // Black pawn on f7
        set_square(6'd53, 4'h7);

        // Black rook on f8
        set_square(6'd61, 4'hA);

        // TEST 1 - Multiple moves
        $display("\nTEST 1: Select highest-scoring move");

        begin_search();

        // Move A: a1 -> a3, 0 points
        send_move(6'd0, 6'd16, 1, 0);

        // Move B: g1 -> f3, 10 points
        send_move(6'd6, 6'd21, 1, 0);

        // Move C: c4 -> f7, captures pawn
        // 100 capture points + 0 position = 100
        send_move(6'd26, 6'd53, 1, 0);

        // Move D: a1 -> f8, captures rook
        // 500 capture points + 0 position = 500
        // This tests scoring, not chess legality
        send_move(6'd0, 6'd61, 1, 1);

        check_result({6'd0, 6'd61}, 1);

        // TEST 2 - Invalid move is ignored

        $display("\nTEST 2: Invalid move ignored");

        begin_search();

        // Valid move: g1 -> f3 (10 points)
        send_move(6'd6, 6'd21, 1, 0);

        // Invalid move: a1 -> f8 (500 points)
        send_move(6'd0, 6'd61, 0, 1);

        check_result({6'd6, 6'd21}, 1);

        // TEST 3 - No valid moves

        $display("\nTEST 3: No valid moves");

        begin_search();

        send_move(6'd0, 6'd16, 0, 1);

        check_result(12'd0, 0);

        // Final summary
        if (errors == 0)
            $display("\nALL TESTS PASSED!");
        else
            $display("\n%0d TESTS FAILED!", errors);

        $finish;
    end

endmodule
