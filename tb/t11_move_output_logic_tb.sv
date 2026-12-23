// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps
module tb_t11_move_output_logic;
    logic move_valid, destinations_empty;

    logic [5:0] source_square, target_square;
    logic [63:0] pending_destinations;
    logic [11:0] generated_move;

    int passed_checks = 0;
    int failed_checks = 0;

    t11_move_output_logic dut (
        .source_sq(source_square),
        .pending_mask(pending_destinations),
        .generated_move(generated_move),
        .target_sq(target_square),
        .move_valid(move_valid),
        .mask_empty(destinations_empty)
    );

    task check_result(input logic condition_met, input string check_name);
        if (condition_met) begin
            passed_checks++;
        end else begin
            failed_checks++;
            $display("FAIL: %s (move=%h target=%0d valid=%0d empty=%0d)",
                     check_name, generated_move, target_square, move_valid, destinations_empty);
        end
    endtask

    initial begin
        //test 1: An empty mask clears move_valid and asserts destinations_empty.
        source_square = 6'd12;
        pending_destinations = '0;
        #5;
        check_result(destinations_empty && !move_valid, "empty mask");

        //test 2: Encode e2 to e4 as the only valid move.
        pending_destinations = 64'b1 << 28;
        #5;
        check_result(!destinations_empty && move_valid && target_square == 28 && generated_move == {6'd12, 6'd28},
                     "single destination");

        //test 3: Select e3 before e4 when both destinations are pending.
        pending_destinations = (64'b1 << 20) | (64'b1 << 28);
        #5;
        check_result(target_square == 20 && generated_move == {6'd12, 6'd20}, "lowest destination first");

        //test 4: Encode a1 to h8 using destination bit 63.
        source_square = 6'd0;
        pending_destinations = 64'b1 << 63;
        #5;
        check_result(move_valid && target_square == 63 && generated_move == {6'd0, 6'd63}, "destination h8");

        //test 5: Select square 0 when every destination bit is set.
        pending_destinations = '1;
        #5;
        check_result(move_valid && target_square == 0, "all bits set");

        $display("%0d passed, %0d failed", passed_checks, failed_checks);
        $finish;
    end
endmodule
