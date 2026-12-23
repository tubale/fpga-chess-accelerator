// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_pseudo_legal_move_gen (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start_scan,
    input  logic         active_turn, // 0 White, 1 Black
    input  logic         stall,
    input  logic [255:0] curr_position,
    input  logic [63:0]  all_occupancy,
    input  logic [63:0]  own_occupancy,
    input  logic [63:0]  enemy_occupancy,
    output logic [11:0]  out_move,
    output logic         out_move_valid,
    output logic         scan_done
);
    t11_pseudo_move_gen_controller pseudo_move_gen_ctrl (
        .clk(clk),
        .rst_n(rst_n),
        .start_scan(start_scan),
        .active_turn(active_turn),
        .curr_position(curr_position),
        .all_occupancy(all_occupancy),
        .own_occupancy(own_occupancy),
        .enemy_occupancy(enemy_occupancy),
        .out_move(out_move),
        .out_move_valid(out_move_valid),
        .scan_done(scan_done),
        .stall(stall)
    );
endmodule
