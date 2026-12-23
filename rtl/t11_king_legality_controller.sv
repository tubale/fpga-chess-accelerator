// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_king_legality_controller(
    input logic clk, rst_n, start, active_turn, move_valid,
    input logic [11:0] move1,
    input logic [3:0] curr_square,
    input logic [5:0] probe_square,
    input logic probe_off_board, probe_empty, king_attacked,
    input logic on_line,
    input logic [3:0] line_direction,
    output logic [11:0] candidate_move,
    output logic [5:0] king_square,
    output logic [5:0] scan_square,
    output logic [5:0] read_square,
    output logic [3:0] direction,
    output logic first_step,
    output logic ready, is_legal
);
    localparam [3:0] WHITE_KING = 4'h6, BLACK_KING = 4'hC;
    typedef enum logic [1:0] {
        FIND_KING,
        CHECK_KING,
        IDLE,
        PROBE
    } state_t;

    state_t state, next_state;
    logic prev_start, new_position, king_found, square_has_our_king, direction_done;
    logic in_check, single_ray, king_move, skip_probe, last_direction;

    assign new_position = start & ~prev_start;
    assign ready = (state == IDLE) & ~new_position;
    assign read_square = (state == FIND_KING) ? scan_square : probe_square;
    assign square_has_our_king = (curr_square == (active_turn ? BLACK_KING : WHITE_KING));
    assign direction_done = probe_off_board || !probe_empty || direction[3];
    assign king_move = (move1[11:6] == king_square);
    assign skip_probe = !king_found || (!in_check && !king_move && !on_line);
    assign last_direction = direction_done && (single_ray || direction == 4'd15);

    always_comb begin
        next_state = state;
        case (state)
        FIND_KING: if (square_has_our_king) next_state = CHECK_KING;
                   else if (scan_square == 6'd63) next_state = IDLE;
        CHECK_KING: if (king_attacked || last_direction)
                 next_state = IDLE;
        IDLE: if(move_valid && !skip_probe)
                 next_state = PROBE;
        PROBE: if(king_attacked || last_direction)
                 next_state = IDLE;
        default: next_state = IDLE;
        endcase
        if(new_position) next_state = FIND_KING;
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state <= FIND_KING;
            prev_start <= 1'b0;
            king_found <= 1'b0;
            king_square <= 6'd0;
            scan_square <= 6'd0;
            direction <= 4'd0;
            first_step <= 1'b1;
            candidate_move <= 12'd0;
            is_legal <= 1'b0;
            in_check <= 1'b0;
            single_ray <= 1'b0;
        end else begin
            state <= next_state;
            prev_start <= start;
            is_legal <= 1'b0;
            if (new_position) begin
                scan_square <= 6'd0;
                king_found <= 1'b0;
                in_check <= 1'b0;
            end else begin
                case(state)
                FIND_KING: begin
                    if(square_has_our_king) begin
                        king_square <= scan_square;
                        king_found <= 1'b1;
                        candidate_move <= {scan_square, scan_square};
                        direction <= 4'd0;
                        first_step <= 1'b1;
                        single_ray <= 1'b0;
                    end else if (scan_square != 6'd63)
                        scan_square <= scan_square + 6'd1;
                end
                CHECK_KING, PROBE: begin
                    if(king_attacked) begin
                        if (state == CHECK_KING) in_check <= 1'b1;
                    end else if (direction_done) begin
                        if (last_direction) begin
                            if (state == PROBE) is_legal <= 1'b1;
                        end else begin
                            direction <= direction + 4'b1;
                            first_step <= 1'b1;
                        end
                    end else begin
                        scan_square <= probe_square;
                        first_step <= 1'b0;
                    end
                end
                IDLE: begin
                    if(move_valid) begin
                        candidate_move <= move1;
                        first_step <= 1'b1;
                        if (skip_probe) is_legal <= 1'b1;
                        else if (!in_check && !king_move) begin
                            direction <= line_direction;
                            single_ray <= 1'b1;
                        end else begin
                            direction <= 4'd0;
                            single_ray <= 1'b0;
                        end
                    end
                end
                default: ;
                endcase
            end
        end
    end

endmodule
