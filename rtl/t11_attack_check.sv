// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_attack_check(
    input logic [3:0] direction_ray, probe_piece_type,
    input logic probe_enemy, probe_off_guard, first_step, active_turn,
    output logic king_attacked
);
    localparam [3:0] WHITE_PAWN = 4'h1, WHITE_KNIGHT = 4'h2, WHITE_BISHOP = 4'h3,
                           WHITE_ROOK = 4'h4, WHITE_QUEEN = 4'h5, WHITE_KING = 4'h6;
    logic is_knight_direction, is_diagonal_direction;

    assign is_knight_direction = direction_ray[3];
    assign is_diagonal_direction = direction_ray[2];
    assign king_attacked = !probe_off_guard && probe_enemy && (is_knight_direction ? probe_piece_type == WHITE_KNIGHT : probe_piece_type == WHITE_QUEEN ||
                                                               (is_diagonal_direction ? probe_piece_type == WHITE_BISHOP : probe_piece_type == WHITE_ROOK ) ||
                                                               (first_step && (probe_piece_type == WHITE_KING || (is_diagonal_direction && direction_ray[1] == active_turn && probe_piece_type == WHITE_PAWN))));
endmodule
                                                               
