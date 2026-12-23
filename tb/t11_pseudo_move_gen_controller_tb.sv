// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps
module tb_t11_pseudo_move_gen_controller;
    logic clk = 0;
    logic rst_n, start_scan, black_to_move, stall_scan;
    logic move_valid, scan_done;

    logic [255:0] board_position;
    logic [63:0] white_occupancy, black_occupancy;
    logic [11:0] generated_move;

    logic [11:0] recorded_moves [0:255];
    logic [11:0] move_before_stall;
    int recorded_move_count;

    int passed_checks = 0;
    int failed_checks = 0;

    always #5 clk = ~clk;

    // Derive occupancy from the packed four-bit piece codes.
    always_comb begin
        for (int square_index = 0; square_index < 64; square_index++) begin
            white_occupancy[square_index] =
                (board_position[square_index * 4 +: 4] >= 4'h1) &&
                (board_position[square_index * 4 +: 4] <= 4'h6);
            black_occupancy[square_index] =
                (board_position[square_index * 4 +: 4] >= 4'h7) &&
                (board_position[square_index * 4 +: 4] <= 4'hC);
        end
    end

    t11_pseudo_move_gen_controller dut (
        .clk(clk),
        .rst_n(rst_n),
        .start_scan(start_scan),
        .active_turn(black_to_move),
        .stall(stall_scan),
        .curr_position(board_position),
        .all_occupancy(white_occupancy | black_occupancy),
        .own_occupancy(black_to_move ? black_occupancy : white_occupancy),
        .enemy_occupancy(black_to_move ? white_occupancy : black_occupancy),
        .out_move(generated_move),
        .out_move_valid(move_valid),
        .scan_done(scan_done)
    );

    task check_result(input logic condition_met, input string check_name);
        if (condition_met) begin
            passed_checks++;
        end else begin
            failed_checks++;
            $display("FAIL: %s (recorded_move_count=%0d)", check_name, recorded_move_count);
        end
    endtask

    task start_move_scan();
        recorded_move_count = 0;
        @(negedge clk) start_scan = 1;
        @(negedge clk) start_scan = 0;
    endtask

    task collect_moves();
        while (!scan_done) begin
            if (move_valid && !stall_scan) begin
                recorded_moves[recorded_move_count] = generated_move;
                recorded_move_count++;
            end
            @(negedge clk);
        end
    endtask

    initial begin
        #1_000_000;
        failed_checks++;
        $display("FAIL: TIMEOUT, scan_done never rose");
        $display("%0d passed, %0d failed", passed_checks, failed_checks);
        $finish;
    end

    initial begin
        //test 1: Reset clears move_valid and scan_done.
        rst_n = 0;
        start_scan = 0;
        black_to_move = 0;
        stall_scan = 0;
        board_position = '0;

        @(posedge clk);
        #1;
        check_result(!move_valid && !scan_done, "reset");
        @(negedge clk) rst_n = 1;

        //test 2: Emit the b1 knight moves in order: d2, a3, c3.
        board_position[1 * 4 +: 4] = 4'h2;
        start_move_scan();
        collect_moves();
        check_result(recorded_move_count == 3, "knight b1: 3 moves");
        check_result(recorded_moves[0] == {6'd1, 6'd11} &&
                     recorded_moves[1] == {6'd1, 6'd16} &&
                     recorded_moves[2] == {6'd1, 6'd18},
                     "knight b1: d2, a3, c3 in order");

        //test 3: Check that scan_done stays high and move_valid stays low while idle.
        repeat (3) @(negedge clk);
        check_result(scan_done && !move_valid, "scan_done held while idle");

        //test 4: Hold the first move through three stalled cycles, then collect all three moves.
        start_move_scan();
        while (!move_valid) @(negedge clk);
        move_before_stall = generated_move;
        stall_scan = 1;
        repeat (3) begin
            @(negedge clk);
            check_result(move_valid && generated_move == move_before_stall, "stall holds the move");
        end
        stall_scan = 0;
        collect_moves();
        check_result(recorded_move_count == 3 &&
                     recorded_moves[0] == {6'd1, 6'd11},
                     "stall: no move lost or repeated");

        //test 5: Ignore a second start_scan pulse while the knight scan is active.
        start_move_scan();
        while (!move_valid) @(negedge clk);
        start_scan = 1; // The DUT accepts d2 before collect_moves resumes.
        @(negedge clk) start_scan = 0;
        collect_moves();
        check_result(recorded_move_count == 2 &&
                     recorded_moves[0] == {6'd1, 6'd16} &&
                     recorded_moves[1] == {6'd1, 6'd18},
                     "start_scan ignored during a scan");

        //test 6: Finish the scan after emitting the h8 king's three moves.
        board_position = '0;
        board_position[63 * 4 +: 4] = 4'h6;
        start_move_scan();
        collect_moves();
        check_result(recorded_move_count == 3 && scan_done, "king h8: 3 moves and scan ends");

        //test 7: Emit e5 before e6 for the black pawn on e7.
        board_position = '0;
        board_position[52 * 4 +: 4] = 4'h7;
        black_to_move = 1;
        start_move_scan();
        collect_moves();
        check_result(recorded_move_count == 2 &&
                     recorded_moves[0] == {6'd52, 6'd36} &&
                     recorded_moves[1] == {6'd52, 6'd44},
                     "black pawn e7: e5, e6");

        $display("%0d passed, %0d failed", passed_checks, failed_checks);
        $finish;
    end
endmodule
