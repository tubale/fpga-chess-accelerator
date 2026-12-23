// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_engine_controller (
    input  logic        clk, 
    input logic         rst_n,
    input  logic [11:0] opponent_move,
    input  logic        opponent_valid,
    output logic        opponent_ready,
    output logic [11:0] best_move,
    output logic        reply_valid, // Sample best_move on this rising edge.
    output logic        no_legal_move
);
    typedef enum logic [2:0] {WAIT_OPPONENT, START_SEARCH, WAIT_RESULT, GAME_OVER, OPENING} state_t;
    state_t state;
    logic [255:0] current_board;
    logic side_to_move, start_search, selection_ready, found_move;
    logic [11:0] legal_move, board_move;
    logic legal_valid, generation_done, accept_opponent, board_write;

    localparam [11:0] PLAY_WHITE = 12'h000;
    assign opponent_ready = rst_n && (state == OPENING || state == WAIT_OPPONENT);
    assign accept_opponent = opponent_ready && opponent_valid && opponent_move != PLAY_WHITE;
    assign start_search = state == START_SEARCH;
    assign reply_valid = rst_n && state == WAIT_RESULT && selection_ready && found_move;
    assign no_legal_move = state == GAME_OVER;
    assign board_write = accept_opponent || reply_valid;
    assign board_move = reply_valid ? best_move : opponent_move;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= OPENING;
        else begin
            case (state)
                OPENING:       if (opponent_valid) state <= START_SEARCH;
                WAIT_OPPONENT: if (accept_opponent) state <= START_SEARCH;
                START_SEARCH:  state <= WAIT_RESULT;
                WAIT_RESULT:   if (selection_ready)
                                   if (found_move) state <= WAIT_OPPONENT; else state <= GAME_OVER;
                GAME_OVER:     state <= GAME_OVER;
            endcase
        end
    end

    t11_position_update position (
        .clk(clk), .rst_n(rst_n), .move_valid(board_write), .new_move(board_move),
        .current_board(current_board), .side_to_move(side_to_move)
    );

    t11_movegen_engine generator (
        .clk(clk), .rst_n(rst_n), .gen_start(start_search),
        .curr_position(current_board), .side_to_move(side_to_move),
        .legal_move(legal_move), .legal_valid(legal_valid), .engine_done(generation_done)
    );

    t11_move_selection_engine selector (
        .clk(clk), .rst_n(rst_n), .start(start_search), .current_board(current_board),
        .move_i(legal_move), .valid(legal_valid), .last(generation_done),
        .best_move(best_move), .found_move(found_move), .ready(selection_ready)
    );
endmodule
