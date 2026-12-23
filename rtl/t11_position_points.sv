// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0


module t11_position_points (
    input  logic [11:0] move_i,
    output logic [4:0] points
);

    logic [5:0] to_sq;
    logic [2:0] rank, file_idx;

    assign to_sq = move_i[5:0];

    // Assuming square 0 = a1, square 63 = h8
    assign rank = to_sq[5:3];
    assign file_idx = to_sq[2:0];

    always_comb begin
        points = 0;

        // Four central squares
        if ((rank == 3 || rank == 4) &&
            (file_idx == 3 || file_idx == 4))
            points = 20;

        // Extended center
        else if ((rank >= 2 && rank <= 5) &&
                 (file_idx >= 2 && file_idx <= 5))
            points = 10;
    end

endmodule
