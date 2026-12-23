// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_piece_square_selector (
    input  logic [255:0] curr_position,
    input  logic [5:0]   current_sq,
    input  logic         active_turn,       //0 =  white, 1 = black
    output logic [5:0]   found_sq,
    output logic [3:0]   piece_type,
    output logic         found_valid
);
    logic [63:0] active_mask;
    logic [63:0] eligible_mask;

    genvar gsq;
    generate
        for (gsq = 0; gsq < 64; gsq = gsq + 1) begin : gen_active
            logic [3:0] sq_piece;
            assign sq_piece = curr_position[gsq*4 +: 4];
            assign active_mask[gsq] =
                (!active_turn && (sq_piece >= 4'h1 && sq_piece <= 4'h6)) ||
                ( active_turn && (sq_piece >= 4'h7 && sq_piece <= 4'hC));
        end
    endgenerate

    assign eligible_mask = active_mask & (64'hFFFF_FFFF_FFFF_FFFF << current_sq);

    integer sq;
    always_comb begin
        found_sq    = current_sq;
        found_valid = 1'b0;
        for (sq = 63; sq >= 0; sq = sq - 1) begin
            if (eligible_mask[sq]) begin
                found_sq    = sq[5:0];
                found_valid = 1'b1;
            end
        end
        piece_type = found_valid ? curr_position[found_sq*4 +: 4] : 4'h0;
    end
endmodule
