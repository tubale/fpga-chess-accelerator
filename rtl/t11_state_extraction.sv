// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_state_extraction (
    input  logic [255:0] curr_position,
    input  logic         active_turn,
    output logic [63:0]  all_occupancy,
    output logic [63:0]  own_occupancy,
    output logic [63:0]  enemy_occupancy
);
    logic [63:0] white_occ, black_occ;
    logic [3:0] piece;

    always_comb begin
        for (int i = 0; i < 64; i++) begin
            piece = curr_position[i*4 +: 4];
            white_occ[i] = (piece >= 4'h1) && (piece <= 4'h6);
            black_occ[i] = (piece >= 4'h7) && (piece <= 4'hC);
        end
    end

    assign all_occupancy   = white_occ | black_occ;
    assign own_occupancy   = active_turn ? black_occ : white_occ;
    assign enemy_occupancy = active_turn ? white_occ : black_occ;
endmodule