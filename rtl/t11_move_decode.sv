// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_move_decode (
    input logic [11:0] candidate_move,
    input logic [5:0] king_square,
    output logic [5:0] ini_square, after_square,
    output logic [5:0] king_square_after_move
);
    assign ini_square = candidate_move[11:6];
    assign after_square = candidate_move[5:0];
    assign king_square_after_move = (ini_square == king_square) ? after_square : king_square;
endmodule