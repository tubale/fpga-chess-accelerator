// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_pseudo_move_gen_controller (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start_scan,
    input  logic         active_turn,
    input  logic         stall,
    input  logic [255:0] curr_position,
    input  logic [63:0]  all_occupancy,
    input  logic [63:0]  own_occupancy,
    input  logic [63:0]  enemy_occupancy,
    output logic [11:0]  out_move,
    output logic         out_move_valid,
    output logic         scan_done
);
    localparam [3:0] WP = 4'h1, WN = 4'h2, WB = 4'h3,
                           WR = 4'h4, WQ = 4'h5, WK = 4'h6;
    localparam [3:0] BP = 4'h7, BN = 4'h8, BB = 4'h9,
                           BR = 4'hA, BQ = 4'hB, BK = 4'hC;


    typedef enum logic [2:0] {
        IDLE,
        S0_FIND_SOURCE,
        S1_LOAD_DESTINATION,
        S2_EMIT_MOVE,
        S3_ADVANCE
    } state_t;


    state_t state, next_state;
    logic [5:0]  curr_sq, found_sq, target_sq;
    logic [3:0]  piece_type;
    logic        found_valid, load_mask, clear_bit, mask_empty;
    logic [63:0] move_mask, pending_mask;
    logic [63:0] enemy_king_mask;


    //find next most significant square that contains active colored piece
    t11_piece_square_selector pss (
	   //inputs
        .curr_position(curr_position),
        .current_sq(curr_sq),
        .active_turn(active_turn),
	   //outputs
        .found_sq(found_sq),
        .piece_type(piece_type),
        .found_valid(found_valid)
    );


    logic [63:0] mask_pawn, mask_knight, mask_bishop;
    logic [63:0] mask_rook, mask_queen, mask_king;


    //creates piece masks
    t11_pawn_generator pg (
        .source_sq(curr_sq), .piece_type(piece_type),
        .all_occupancy(all_occupancy), .enemy_occupancy(enemy_occupancy),
        .move_mask(mask_pawn)
    );
    t11_knight_generator kg (
        .source_sq(curr_sq), .own_occupancy(own_occupancy),
        .move_mask(mask_knight)
    );
    t11_bishop_generator bg (
        .source_sq(curr_sq), .all_occupancy(all_occupancy),
        .own_occupancy(own_occupancy), .move_mask(mask_bishop)
    );
    t11_rook_generator rg (
        .source_sq(curr_sq), .all_occupancy(all_occupancy),
        .own_occupancy(own_occupancy), .move_mask(mask_rook)
    );
    assign mask_queen = mask_bishop | mask_rook;
    t11_king_generator king_gen (
        .source_sq(curr_sq), .own_occupancy(own_occupancy),
        .move_mask(mask_king)
    );


    //Filter out moves where we capture a king
    always_comb begin
        enemy_king_mask = 64'b0;
        for (int sq = 0; sq < 64; sq++) begin
            if (curr_position[sq*4 +: 4] == (active_turn ? WK : BK))
                enemy_king_mask[sq] = 1'b1;
        end
    end


    //MUX that matches piece type to which piece mask should be used
    always_comb begin
        case (piece_type)
            WP, BP:  move_mask = mask_pawn;
            WN, BN:  move_mask = mask_knight;
            WB, BB:  move_mask = mask_bishop;
            WR, BR:  move_mask = mask_rook;
            WQ, BQ:  move_mask = mask_queen;
            WK, BK:  move_mask = mask_king;
            default: move_mask = 64'b0;
        endcase
        move_mask = move_mask & ~enemy_king_mask;
    end


    //keeps track of piece mask we’re outputting moves from
    t11_destination_register dest_reg (
        .clk(clk), .rst_n(rst_n), .load_mask(load_mask),
        .clear_bit(clear_bit), .new_mask(move_mask),
        .bit_to_clear(target_sq), .pending_mask(pending_mask)
    );


    //combinationally selects a move from pending_mask bitboard
    //target_sq becomes bit_to_clear for dest_reg
    t11_move_output_logic mol (
        .source_sq(curr_sq), .pending_mask(pending_mask),
        .generated_move(out_move), .target_sq(target_sq),
        .move_valid(), .mask_empty(mask_empty)
    );


    //our move is ready when we are in emit state + moves to be emitted
    assign out_move_valid = (state == S2_EMIT_MOVE) && !mask_empty;


    //outputs corresponding to each state from STD
    //if IDLE keep default values
    //if S0 Find Source, update curr_sq to found_sq
    //if S3 Advance, check if finished or move to next square
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= IDLE;
            curr_sq   <= 6'd0;
            scan_done <= 1'b0;
        end else begin
            state <= next_state;
            case (state)
                IDLE: begin
                    if (start_scan) begin
                        curr_sq   <= 6'd0;
                        scan_done <= 1'b0;
                    end
                end
                S0_FIND_SOURCE: begin
                    if (found_valid)
                        curr_sq <= found_sq;
                end
                S3_ADVANCE: begin
                    if (curr_sq == 6'd63)
                        scan_done <= 1'b1;
                    else
                        curr_sq <= curr_sq + 6'd1;
                end
                default: ;
            endcase
        end
    end


    always_comb begin
        next_state = state;
        load_mask  = 1'b0;
        clear_bit  = 1'b0;
        case (state)
            IDLE: if (start_scan) next_state = S0_FIND_SOURCE;
            S0_FIND_SOURCE: begin
                if (scan_done)        next_state = IDLE;
                else if (found_valid) next_state = S1_LOAD_DESTINATION;
                else                  next_state = S3_ADVANCE;
            end
            S1_LOAD_DESTINATION: begin
                load_mask  = 1'b1;
                next_state = S2_EMIT_MOVE;
            end
            S2_EMIT_MOVE: begin
                if (mask_empty) begin
                    next_state = S3_ADVANCE;
                end else begin
                    clear_bit  = !stall;
                    next_state = S2_EMIT_MOVE;
                end
            end
            S3_ADVANCE: begin
                if (curr_sq == 6'd63) next_state = IDLE;
                else                  next_state = S0_FIND_SOURCE;
            end
            default: next_state = IDLE;
        endcase
    end
endmodule
