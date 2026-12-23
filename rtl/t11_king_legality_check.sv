// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_king_legality_check (
    input logic clk, rst_n,
    input logic start,
    input logic [255:0] curr_position,
    input logic [11:0]  out_move_q1,        // {from[5:0], to[5:0]}
    input logic out_move_valid_q1,
    input logic active_turn,        // 0 = White, 1 = Black
    output logic [11:0]  candidate_move2,
    output logic is_legal,
    output logic ready
);
    logic [11:0] candidate_move;
    logic [5:0] king_square, scan_square, board_read_square;
    logic [3:0] direction;
    logic first_step;
    logic [5:0] initial_sq, after_sq, king_square_after_move;
    logic [5:0] probe_square;
    logic probe_off_board;
    logic [3:0] board_piece;
    logic probe_empty, probe_enemy;
    logic [3:0] probe_piece_type;
    logic king_attacked;
    logic on_line;
    logic [3:0] line_direction;

t11_king_legality_controller controller(.clk(clk), .rst_n(rst_n), .start(start), .active_turn(active_turn), .move_valid(out_move_valid_q1), .move1(out_move_q1), .curr_square(board_piece), .probe_square(probe_square), .probe_off_board(probe_off_board), .probe_empty(probe_empty), .king_attacked(king_attacked), .on_line(on_line), .line_direction(line_direction), .candidate_move(candidate_move), .king_square(king_square), .scan_square(scan_square), .read_square(board_read_square), .direction(direction), .first_step(first_step), .ready(ready), .is_legal(is_legal));
t11_line_check line_check(.king_square(king_square), .ini_square(out_move_q1[11:6]), .on_line(on_line), .line_direction(line_direction));
t11_board_read board_read(.curr_position(curr_position), .board_read_square(board_read_square), .board_piece(board_piece));
t11_move_decode decode(.candidate_move(candidate_move), .king_square(king_square), .ini_square(initial_sq), .after_square(after_sq), .king_square_after_move(king_square_after_move));
t11_ray_step ray_step(.direction_r(direction), .first_step_r(first_step), .king_square_after_move(king_square_after_move), .scan_square_r(scan_square), .probe_square(probe_square), .probe_off_board(probe_off_board));
t11_post_move_build postbuild(.probe_square(probe_square), .ini_square(initial_sq), .after_square(after_sq), .board_piece(board_piece), .active_turn(active_turn), .probe_enemy(probe_enemy), .probe_empty(probe_empty), .probe_piece_type(probe_piece_type));
t11_attack_check attack_check(.direction_ray(direction), .probe_piece_type(probe_piece_type), .probe_enemy(probe_enemy), .probe_off_guard(probe_off_board), .first_step(first_step), .active_turn(active_turn), .king_attacked(king_attacked));

assign candidate_move2 = candidate_move;
endmodule