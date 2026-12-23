// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_position_update (
    input logic clk,
    input logic rst_n,
    input logic move_valid, // One cycle write enable for an accepted move
    input logic [11:0] new_move, // [11:6] = old spot, [5:0] = new spot
    output logic [255:0] current_board,
    output logic side_to_move //0 = white, 1 = black
);

    // Make intial board - Square 0 (a1) occupies bits [3:0], so each rank is h through a
    //0=Empty, 1= white pawn, 2=white knight, 3=white bishop, 4=white rook, 5=white queen, 6=white king
    // 7=black pawn, 8=black knight, 9= black bishop, A=black rook, B=black queen, C=black king
    
    localparam [255:0] INITIAL_BOARD = {
        4'hA, 4'h8, 4'h9, 4'hC, 4'hB, 4'h9, 4'h8, 4'hA, // Rank 8 (Black backrank)
        4'h7, 4'h7, 4'h7, 4'h7, 4'h7, 4'h7, 4'h7, 4'h7, // Rank 7 (Black pawns)
        32'h0, 32'h0, 32'h0, 32'h0, // Ranks 6 to 3 (Empty)
        4'h1, 4'h1, 4'h1, 4'h1, 4'h1, 4'h1, 4'h1, 4'h1, // Rank 2 (White pawns)
        4'h4, 4'h2, 4'h3, 4'h6, 4'h5, 4'h3, 4'h2, 4'h4  // Rank 1 (White backrank)
    };

    // Split accepted move into source and destination
    logic [5:0] old_spot, new_spot;
    assign old_spot = new_move[11:6]; 
    assign new_spot = new_move[5:0];

    // Compute Offsets
    logic [7:0] from_offset, to_offset;
    assign from_offset = {old_spot, 2'b00}; // Equivalent to old_spot * 4
    assign to_offset = {new_spot, 2'b00}; // Equivalent to new_spot * 4

    // Combinational Next State Logic
    logic [255:0] next_board;
    logic [3:0] moving_piece;

    always_comb begin
        next_board = current_board;
        moving_piece = current_board[from_offset +: 4];

        // Clear old square
        next_board[from_offset +: 4] = 4'b0000;

        // Check for queening, put piece on new square
        if (moving_piece == 4'h1 && new_spot[5:3] == 3'd7)
            next_board[to_offset +: 4] = 4'h5; // White queen
        else if (moving_piece == 4'h7 && new_spot[5:3] == 3'd0)
            next_board[to_offset +: 4] = 4'hB; // Black queen
        else
            next_board[to_offset +: 4] = moving_piece;
        
        // If castle detected add a rook to where it's supposed to be
        case ({moving_piece, old_spot, new_spot})
            {4'h6, 6'd4, 6'd6}: if (current_board[7*4 +: 4] == 4'h4) begin // e1-g1
                next_board[7*4 +: 4] = 4'h0;
                next_board[5*4 +: 4] = 4'h4;
            end
            {4'h6, 6'd4, 6'd2}: if (current_board[0*4 +: 4] == 4'h4) begin // e1-c1
                next_board[0*4 +: 4] = 4'h0;
                next_board[3*4 +: 4] = 4'h4;
            end
            {4'hC, 6'd60, 6'd62}: if (current_board[63*4 +: 4] == 4'hA) begin // e8-g8
                next_board[63*4 +: 4] = 4'h0;
                next_board[61*4 +: 4] = 4'hA;
            end
            {4'hC, 6'd60, 6'd58}: if (current_board[56*4 +: 4] == 4'hA) begin // e8-c8
                next_board[56*4 +: 4] = 4'h0;
                next_board[59*4 +: 4] = 4'hA;
            end
            default: ;
        endcase

    end

    //Both position registers get move on same clock edge 
    t11_turn_reg turn_reg (
        .clk(clk),
        .rst_n(rst_n),
        .move_valid(move_valid),
        .side_to_move(side_to_move)
    );


    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_board <= INITIAL_BOARD;
        end else if (move_valid) begin
            current_board <= next_board;
        end
    end

endmodule

