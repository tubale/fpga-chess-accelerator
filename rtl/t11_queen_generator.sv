// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

//queen's move_mask is just be rook move_mask OR bishop move_mask 

module t11_queen_generator (
    input  logic [5:0]  source_sq,
    input  logic [63:0] all_occupancy,
    input  logic [63:0] own_occupancy,
    output logic [63:0] move_mask
);
    logic [63:0] bishop_mask, rook_mask;
    t11_bishop_generator bg (
        .source_sq(source_sq), .all_occupancy(all_occupancy),
        .own_occupancy(own_occupancy), .move_mask(bishop_mask)
    );
    t11_rook_generator rg (
        .source_sq(source_sq), .all_occupancy(all_occupancy),
        .own_occupancy(own_occupancy), .move_mask(rook_mask)
    );
    assign move_mask = bishop_mask | rook_mask;
endmodule
