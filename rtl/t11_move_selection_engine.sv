// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0


module t11_move_selection_engine (
    input logic clk, rst_n, start,
    input logic [255:0] current_board,
    input logic [11:0] move_i,
    input logic valid, last,

    output logic [11:0] best_move,
    output logic found_move, ready
);

    // Capture piece or not
    logic [11:0] s1_move;
    logic [3:0] s1_captured_piece;
    logic s1_valid, s1_last, s1_promotion;

    // Positions points
    logic [11:0] s2_move;
    logic [10:0] s2_points;
    logic s2_valid, s2_last;

    // Scoring
    logic [9:0] capture_score;
    logic [4:0] position_score;
    localparam [10:0] PROMOTION_BONUS = 11'd800; //queen (900) - pawn (100)
    logic [10:0] total_score;

    // Board lookup
    logic [3:0] moving_piece, target_piece;
    logic is_capture, is_promotion;

    assign moving_piece =
        current_board[{move_i[11:6], 2'b00} +: 4];

    assign target_piece =
        current_board[{move_i[5:0], 2'b00} +: 4];

    assign is_promotion = (moving_piece == 4'h1 && move_i[5:3] == 3'd7) ||
                          (moving_piece == 4'h7 && move_i[5:3] == 3'd0);

    //White taking a black piece or black taking a white piece
    assign is_capture =
        ((moving_piece >= 4'd1 && moving_piece <= 4'd6) &&
         (target_piece >= 4'd7 && target_piece <= 4'd12)) ||
        ((moving_piece >= 4'd7 && moving_piece <= 4'd12) &&
         (target_piece >= 4'd1 && target_piece <= 4'd6));

    // Register incoming move
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s1_move <= 0;
            s1_captured_piece <= 0;
            s1_promotion <= 0;
            s1_valid <= 0;
            s1_last <= 0;
        end
        else if (start) begin
            s1_move <= 0;
            s1_captured_piece <= 0;
            s1_promotion <= 0;
            s1_valid <= 0;
            s1_last <= 0;
        end
        else begin
            s1_move <= move_i;
            s1_captured_piece <= is_capture ? target_piece : 4'd0;
            s1_promotion <= is_promotion;
            s1_valid <= valid;
            s1_last <= last;
        end
    end

    // Calculate scores
    t11_capture_points u_capture (
        .captured_piece(s1_captured_piece),
        .points(capture_score)
    );

    t11_position_points u_position (
        .move_i(s1_move),
        .points(position_score)
    );

    assign total_score = {1'b0, capture_score} + {6'b0, position_score}
                       + (s1_promotion ? PROMOTION_BONUS : 11'd0);
                       
    // Register total score
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s2_move <= 0;
            s2_points <= 0;
            s2_valid <= 0;
            s2_last <= 0;
        end
        else if (start) begin
            s2_move <= 0;
            s2_points <= 0;
            s2_valid <= 0;
            s2_last <= 0;
        end
        else begin
            s2_move <= s1_move;
            s2_points <= total_score;
            s2_valid <= s1_valid;
            s2_last <= s1_last;
        end
    end

    // Store highest-scoring move
    t11_best_move_tracker u_tracker (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .move_i(s2_move),
        .points(s2_points),
        .valid(s2_valid),
        .last(s2_last),
        .best_move(best_move),
        .found_move(found_move),
        .ready(ready)
    );

endmodule
