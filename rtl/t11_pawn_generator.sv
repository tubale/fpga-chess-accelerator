// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_pawn_generator (
    input  logic [5:0]  source_sq,
    input  logic [3:0]  piece_type,
    input  logic [63:0] all_occupancy,
    input  logic [63:0] enemy_occupancy,
    output logic [63:0] move_mask
);
    localparam [63:0] FILE_A = 64'h0101010101010101;
    localparam [63:0] FILE_H = 64'h8080808080808080;
    localparam [63:0] RANK_2 = 64'h000000000000FF00;
    localparam [63:0] RANK_7 = 64'h00FF000000000000;
    logic [63:0] src_bit, single_push;
    assign src_bit = 64'b1 << source_sq;


    always_comb begin
        move_mask   = 64'b0;
        single_push = 64'b0;
        if (piece_type == 4'h1) begin                                           //if white pawn
            single_push = (src_bit << 8) & ~all_occupancy;
            move_mask   = single_push;
            if ((src_bit & RANK_2) != 64'b0)                                    //if pawn is on second rank
                move_mask |= (single_push << 8) & ~all_occupancy;               //double push
            move_mask |= ((src_bit << 7) & ~FILE_H) & enemy_occupancy;          //leftward capture enemy piece
            move_mask |= ((src_bit << 9) & ~FILE_A) & enemy_occupancy;          //rightward capture enemy piece
        end else if (piece_type == 4'h7) begin                                  //if black pawn
            single_push = (src_bit >> 8) & ~all_occupancy; 
            move_mask   = single_push;
            if ((src_bit & RANK_7) != 64'b0)
                move_mask |= (single_push >> 8) & ~all_occupancy;               //double push
            move_mask |= ((src_bit >> 9) & ~FILE_H) & enemy_occupancy;          //leftward capture enemy piece
            move_mask |= ((src_bit >> 7) & ~FILE_A) & enemy_occupancy;          //rightward capture enemy piece
        end
    end
endmodule
