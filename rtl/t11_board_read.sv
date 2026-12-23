// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_board_read (
    input logic [255:0] curr_position,
    input logic [5:0] board_read_square,
    output logic [3:0] board_piece
);
    assign board_piece = curr_position[{board_read_square, 2'b00} +: 4];
endmodule