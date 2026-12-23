// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0
// Adapted from Team 11's FPGA top (Alex Weyer, 9/6/2026).
// Standalone port wiring; the engine and display logic are unchanged.
`default_nettype none
module top (
    input logic hwclk, reset,
    input logic [20:0] pb,
    output logic [7:0] left, right, ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0,
    output logic red, green, blue,
    output logic [7:0] txdata,
    input logic [7:0] rxdata,
    output logic txclk, rxclk,
    input logic txready, rxready
);
    logic [33:0] gpio_in, gpio_out, gpio_oeb;
    logic [11:0] opponent_move, best_move;
    logic move_valid, opponent_ready, entry_start, reply_valid, show_reply;
    logic [7:0][7:0] entry_digits, reply_digits;

    team_11 team_11_inst (
        .clk(hwclk), .nrst(~reset), .en(1'b1),
        .dft_wdata(32'b0), .dft_rdata(),
        .gpio_in(gpio_in), .gpio_out(gpio_out), .gpio_oeb(gpio_oeb)
    );

    assign gpio_in = {21'b0, move_valid, opponent_move};
    assign best_move = gpio_out[24:13];
    assign opponent_ready = gpio_out[25];
    assign reply_valid = gpio_out[26];

    assign {left, right, red, green, blue, txdata, txclk, rxclk} = '0;

    t11_io_inputs buttons (
        .hz100(hwclk), .reset(reset), .pb(pb),
        .input_enable(opponent_ready && !move_valid), .entry_start(entry_start),
        .new_move(opponent_move), .move_valid(move_valid),
        .ss7(entry_digits[7]), .ss6(entry_digits[6]), .ss5(entry_digits[5]), .ss4(entry_digits[4]),
        .ss3(entry_digits[3]), .ss2(entry_digits[2]), .ss1(entry_digits[1]), .ss0(entry_digits[0])
    );

    t11_reply_display reply (
        .clk(hwclk), .rst_n(~reset), .best_move(best_move), .reply_valid(reply_valid),
        .ss7(reply_digits[7]), .ss6(reply_digits[6]), .ss5(reply_digits[5]), .ss4(reply_digits[4]),
        .ss3(reply_digits[3]), .ss2(reply_digits[2]), .ss1(reply_digits[1]), .ss0(reply_digits[0])
    );

    always_ff @(posedge hwclk or posedge reset) begin
        if (reset)
            show_reply <= 1'b0;
        else if (reply_valid)
            show_reply <= 1'b1;
        else if (entry_start)
            show_reply <= 1'b0;
    end

    assign {ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0} =
        show_reply ? reply_digits : entry_digits;


endmodule

`default_nettype wire
