// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps
module tb_t11_destination_register;
    logic clk = 0;
    logic rst_n, load_destinations, clear_destination;

    logic [63:0] new_destinations, pending_destinations;
    logic [5:0] square_to_clear;

    int passed_checks = 0;
    int failed_checks = 0;

    always #5 clk = ~clk;

    t11_destination_register dut (
        .clk(clk),
        .rst_n(rst_n),
        .load_mask(load_destinations),
        .clear_bit(clear_destination),
        .new_mask(new_destinations),
        .bit_to_clear(square_to_clear),
        .pending_mask(pending_destinations)
    );

    task check_result(input logic condition_met, input string check_name);
        if (condition_met) begin
            passed_checks++;
        end else begin
            failed_checks++;
            $display("FAIL: %s (pending_destinations=%h)", check_name, pending_destinations);
        end
    endtask

    // Sample one nanosecond after the rising edge.
    task wait_for_clock_edge();
        @(posedge clk);
        #1;
    endtask

    initial begin
        //test 1: Reset clears the pending mask.
        rst_n = 0;
        load_destinations = 0;
        clear_destination = 0;
        new_destinations = '0;
        square_to_clear = 0;
        wait_for_clock_edge();
        check_result(pending_destinations === 64'h0, "reset");
        rst_n = 1;

        //test 2: Load destinations 0, 16, and 18.
        new_destinations = 64'h0000_0000_0005_0001;
        load_destinations = 1;
        wait_for_clock_edge();
        load_destinations = 0;
        check_result(pending_destinations === 64'h0000_0000_0005_0001, "load");

        //test 3: Clear bit 16 and preserve bits 0 and 18.
        clear_destination = 1;
        square_to_clear = 16;
        wait_for_clock_edge();
        clear_destination = 0;
        check_result(pending_destinations === 64'h0000_0000_0004_0001, "clear bit 16");

        //test 4: Hold the mask when only new_destinations changes.
        new_destinations = '1;
        wait_for_clock_edge();
        check_result(pending_destinations === 64'h0000_0000_0004_0001, "hold");

        //test 5: Give load priority over a simultaneous clear.
        load_destinations = 1;
        clear_destination = 1;
        square_to_clear = 0;
        wait_for_clock_edge();
        load_destinations = 0;
        clear_destination = 0;
        check_result(pending_destinations === 64'hFFFF_FFFF_FFFF_FFFF, "load has priority over clear");

        //test 6: Clear bit 63 and preserve the lower bits.
        clear_destination = 1;
        square_to_clear = 63;
        wait_for_clock_edge();
        clear_destination = 0;
        check_result(pending_destinations === 64'h7FFF_FFFF_FFFF_FFFF, "clear bit 63");

        //test 7: Assert reset between clock edges and check that the mask clears.
        #2 rst_n = 0;
        #1;
        check_result(pending_destinations === 64'h0, "async reset");

        $display("%0d passed, %0d failed", passed_checks, failed_checks);
        $finish;
    end
endmodule
