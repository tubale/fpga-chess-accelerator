// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps

module tb_position_update;

    logic clk = 0;
    logic rst_n = 1;
    logic move_valid = 0;
    logic [11:0] new_move = 0;
    logic [255:0] current_board;

    integer errors = 0;

    // Clock - 10 ns period
    always #5 clk = ~clk;

    // DUT
    t11_position_update dut (
        .clk(clk),
        .rst_n(rst_n),
        .move_valid(move_valid),
        .new_move(new_move),
        .current_board(current_board)
    );

    // Check the piece stored at a particular square
    task automatic check_square(
        input logic [5:0] square,
        input logic [3:0] expected
    );
        logic [3:0] actual;
        begin
            actual = current_board[{square, 2'b00} +: 4];

            if (actual !== expected) begin
                $display("FAIL: Square %0d expected %h, got %h",
                         square, expected, actual);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Square %0d = %h", square, actual);
            end
        end
    endtask

    // Apply one move on the next rising clock edge
    task automatic make_move(
        input logic [5:0] from_sq,
        input logic [5:0] to_sq
    );
        begin
            @(negedge clk);
            new_move = {from_sq, to_sq};
            move_valid = 1;

            @(negedge clk);
            move_valid = 0;
        end
    endtask

    initial begin
        $dumpfile("position_update.vcd");
        $dumpvars(0, tb_position_update);

        // Test 1 - Reset and initial board
        $display("\nTEST 1: Initial Board");

        // Apply reset
        rst_n = 1;
        #2;
        rst_n = 0;
        #2;
        rst_n = 1;

        @(negedge clk);

        check_square(6'd0, 4'h4);   // a1 white rook
        check_square(6'd4, 4'h6);   // e1 white king
        check_square(6'd12, 4'h1);  // e2 white pawn
        check_square(6'd28, 4'h0);  // e4 empty
        check_square(6'd52, 4'h7);  // e7 black pawn
        check_square(6'd60, 4'hC);  // e8 black king

        // Test 2 - White pawn e2 -> e4
        $display("\nTEST 2: White Pawn e2 -> e4");

        make_move(6'd12, 6'd28);

        check_square(6'd12, 4'h0);
        check_square(6'd28, 4'h1);

        // Test 3 - Black pawn d7 -> d5
        $display("\nTEST 3: Black Pawn d7 -> d5");

        make_move(6'd51, 6'd35);

        check_square(6'd51, 4'h0);
        check_square(6'd35, 4'h7);

        // Test 4 - White pawn e4 captures d5
        $display("\nTEST 4: Capture e4 -> d5");

        make_move(6'd28, 6'd35);

        check_square(6'd28, 4'h0);
        check_square(6'd35, 4'h1);

        // Test 5 - move_valid = 0
        $display("\nTEST 5: Move Valid Disabled");

        @(negedge clk);
        new_move = {6'd35, 6'd43};
        move_valid = 0;

        @(negedge clk);

        check_square(6'd35, 4'h1);
        check_square(6'd43, 4'h0);

        // Test 6 - Reset board again
        $display("\nTEST 6: Reset");

        rst_n = 0;
        #1;

        check_square(6'd12, 4'h1);
        check_square(6'd28, 4'h0);
        check_square(6'd35, 4'h0);
        check_square(6'd51, 4'h7);

        if (errors == 0)
            $display("\nALL TESTS PASSED!");
        else
            $display("\n%0d TESTS FAILED!", errors);

        $finish;
    end

endmodule
