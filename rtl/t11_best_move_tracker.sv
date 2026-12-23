// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0


module t11_best_move_tracker (
    input logic clk,
    input logic rst_n,
    input logic start,

    input logic [11:0] move_i,
    input logic [10:0] points,
    input logic valid,
    input logic last,

    output logic [11:0] best_move,
    output logic found_move,
    output logic ready
);

    logic [10:0] best_points;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            best_move <= 0;
            best_points <= 0;
            found_move <= 0;
            ready <= 0;
        end
        else if (start) begin
            best_move <= 0;
            best_points <= 0;
            found_move <= 0;
            ready <= 0;
        end
        else if (!ready) begin
            if (valid) begin
                if (!found_move || points > best_points) begin
                    best_move <= move_i;
                    best_points <= points;
                    found_move <= 1;
                end
            end

            if (last)
                ready <= 1;
        end
    end

endmodule
