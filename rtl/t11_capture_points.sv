// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_capture_points (
    input logic [3:0] captured_piece,
    output logic [9:0] points
);

    // For both black and white side
    always_comb begin
        case (captured_piece)
            4'd1, 4'd7: points = 100;  // Pawn
            4'd2, 4'd8: points = 320;  // Knight
            4'd3, 4'd9: points = 325;  // Bishop
            4'd4, 4'd10: points = 500;  // Rook
            4'd5, 4'd11: points = 900;  // Queen
            default: points = 0;
        endcase
    end

endmodule