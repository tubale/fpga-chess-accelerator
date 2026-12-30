`timescale 1ns/1ps
// Standalone integration test added for the portfolio repository.
module engine_opening_tb;
    logic clk = 0;
    always #5 clk = ~clk;
    logic rst_n, opponent_valid;
    logic [11:0] opponent_move, best_move;
    logic opponent_ready, reply_valid, no_legal_move;

    t11_engine_controller dut (.*);

    task automatic reset_engine;
        @(negedge clk);
        rst_n = 0;
        opponent_valid = 0;
        opponent_move = 0;
        repeat (3) @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        if (!opponent_ready) $fatal(1, "Engine not ready after reset");
    endtask

    task automatic opening(input logic [11:0] move,
                           input logic [11:0] expected_reply);
        opponent_move = move;
        opponent_valid = 1;
        @(negedge clk);
        opponent_valid = 0;
        // The response is committed on a rising edge while reply_valid is high.
        for (int cycles = 0; cycles < 100000; cycles++) begin
            if (no_legal_move) $fatal(1, "Unexpected no-legal-move");
            if (reply_valid) begin
                $display("Reply after %0d cycles", cycles + 1);
                if (best_move !== expected_reply)
                    $fatal(1, "Expected %h, got %h", expected_reply, best_move);
                @(negedge clk);
                if (!opponent_ready) $fatal(1, "Engine did not return to ready");
                return;
            end
            @(negedge clk);
        end
        $fatal(1, "Timed out waiting for opening reply");
    endtask

    initial begin
        rst_n = 0;
        opponent_valid = 0;
        opponent_move = 0;
        reset_engine();
        opening({6'd12, 6'd28}, {6'd51, 6'd35}); // e2-e4, d7-d5
        reset_engine();
        opening(12'h000, {6'd11, 6'd27}); // Request White, d2-d4
        $display("ALL TESTS PASSED!");
        $finish;
    end
endmodule
