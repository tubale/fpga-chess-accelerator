// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_move_output_logic (
    input  logic [5:0]  source_sq,
    input  logic [63:0] pending_mask,       //bitboard with all the remaining pseudo-legal destinations
    output logic [11:0] generated_move,     //the pseudo-legal move that is being outputted
    output logic [5:0]  target_sq,          //which target move are we outputting? this signal gets fed back into destination register as the bit_to_clear
    output logic        move_valid,
    output logic        mask_empty          //does the bitboard still have moves that haven't been emitted
);

//this module takes the remaining pseudo-legal destinations from the bitboard (penidng_mask) and outputs a single 12-bit move

    assign mask_empty = (pending_mask == 64'b0);
    logic found_target;
    always_comb begin
        target_sq    = 6'd0;
        move_valid   = !mask_empty;
        found_target = 1'b0;
        for (int i = 0; i < 64; i++) begin                  //step through each pseudo-legal destination
            if (!found_target && pending_mask[i]) begin     //find next move, don't rewrite
                target_sq    = i[5:0];                      //set target square to first 6 bits of i
                found_target = 1'b1;                    
            end
        end
        generated_move = {source_sq, target_sq};            //move format (moved from -> moved to)
    end
endmodule