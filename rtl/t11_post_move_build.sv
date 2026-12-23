// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_post_move_build(
    input logic [5:0] probe_square, ini_square, after_square,
    input logic [3:0] board_piece,
    input logic active_turn,
    output logic probe_enemy, probe_empty,
    output logic [3:0] probe_piece_type
);
    localparam [3:0] WHITE_PAWN = 4'h1, WHITE_KING = 4'h6, BLACK_PAWN = 4'h7, BLACK_KING = 4'hC;
    logic is_ini_sq, is_after_sq;

    assign is_ini_sq = (probe_square == ini_square);
    assign is_after_sq = (probe_square == after_square);
    assign probe_empty = is_ini_sq | (!is_after_sq && board_piece == 4'h0);
    assign probe_enemy = !is_ini_sq && !is_after_sq && (active_turn ? (board_piece >= WHITE_PAWN && board_piece <= WHITE_KING) :
                                                                      (board_piece >= BLACK_PAWN && board_piece <= BLACK_KING));
    assign probe_piece_type = active_turn ? board_piece : board_piece - 4'd6;

endmodule