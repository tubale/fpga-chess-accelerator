// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`timescale 1ns/1ps
module tb_t11_pseudo_legal_move_gen;
    localparam logic [3:0] WHITE_PAWN = 4'h1;
    localparam logic [3:0] WHITE_KNIGHT = 4'h2;
    localparam logic [3:0] WHITE_BISHOP = 4'h3;
    localparam logic [3:0] WHITE_ROOK = 4'h4;
    localparam logic [3:0] WHITE_QUEEN = 4'h5;
    localparam logic [3:0] WHITE_KING = 4'h6;
    localparam logic [3:0] BLACK_PAWN = 4'h7;
    localparam logic [3:0] BLACK_KNIGHT = 4'h8;
    localparam logic [3:0] BLACK_BISHOP = 4'h9;
    localparam logic [3:0] BLACK_ROOK = 4'hA;
    localparam logic [3:0] BLACK_QUEEN = 4'hB;
    localparam logic [3:0] BLACK_KING = 4'hC;

    logic clk = 0;
    logic rst_n, start_scan, black_to_move, stall_scan;
    logic move_valid, scan_done;

    logic [255:0] board_position;
    logic [63:0] white_occupancy, black_occupancy;
    logic [11:0] generated_move;

    logic [11:0] recorded_moves [0:1023];
    logic [4095:0] expected_move_set; // Indexed by {source square, destination square}.
    int recorded_move_count, expected_move_count;
    int random_move_count = 0;
    int random_moves_by_piece [1:12];

    int passed_checks = 0;
    int failed_checks = 0;

    always #5 clk = ~clk;

    // Derive occupancy from the packed four-bit piece codes.
    always_comb begin
        for (int square_index = 0; square_index < 64; square_index++) begin
            white_occupancy[square_index] =
                (board_position[square_index * 4 +: 4] >= 4'h1) &&
                (board_position[square_index * 4 +: 4] <= 4'h6);
            black_occupancy[square_index] =
                (board_position[square_index * 4 +: 4] >= 4'h7) &&
                (board_position[square_index * 4 +: 4] <= 4'hC);
        end
    end

    t11_pseudo_legal_move_gen dut (
        .clk(clk),
        .rst_n(rst_n),
        .start_scan(start_scan),
        .active_turn(black_to_move),
        .stall(stall_scan),
        .curr_position(board_position),
        .all_occupancy(white_occupancy | black_occupancy),
        .own_occupancy(black_to_move ? black_occupancy : white_occupancy),
        .enemy_occupancy(black_to_move ? white_occupancy : black_occupancy),
        .out_move(generated_move),
        .out_move_valid(move_valid),
        .scan_done(scan_done)
    );

    task check_result(input logic condition_met, input string check_name);
        if (condition_met) begin
            passed_checks++;
        end else begin
            failed_checks++;
            $display("FAIL: %s (recorded_move_count=%0d)", check_name, recorded_move_count);
        end
    endtask

    task place_piece(input int square_index, input logic [3:0] piece_code);
        board_position[square_index * 4 +: 4] = piece_code;
    endtask

    task set_starting_position();
        board_position = '0;
        place_piece(0, WHITE_ROOK);
        place_piece(1, WHITE_KNIGHT);
        place_piece(2, WHITE_BISHOP);
        place_piece(3, WHITE_QUEEN);
        place_piece(4, WHITE_KING);
        place_piece(5, WHITE_BISHOP);
        place_piece(6, WHITE_KNIGHT);
        place_piece(7, WHITE_ROOK);
        for (int square_index = 8; square_index < 16; square_index++) begin
            place_piece(square_index, WHITE_PAWN);
        end
        for (int square_index = 48; square_index < 56; square_index++) begin
            place_piece(square_index, BLACK_PAWN);
        end
        place_piece(56, BLACK_ROOK);
        place_piece(57, BLACK_KNIGHT);
        place_piece(58, BLACK_BISHOP);
        place_piece(59, BLACK_QUEEN);
        place_piece(60, BLACK_KING);
        place_piece(61, BLACK_BISHOP);
        place_piece(62, BLACK_KNIGHT);
        place_piece(63, BLACK_ROOK);
    endtask

    // Record accepted moves until scan_done, with optional random stalls.
    task run_scan(input logic enable_random_stalls);
        recorded_move_count = 0;
        @(negedge clk) start_scan = 1;
        @(negedge clk) start_scan = 0;
        while (!scan_done) begin
            if (enable_random_stalls) begin
                stall_scan = $random;
            end
            if (move_valid && !stall_scan && recorded_move_count < 1024) begin
                recorded_moves[recorded_move_count] = generated_move;
                recorded_move_count++;
            end
            @(negedge clk);
        end
        stall_scan = 0;
    endtask

    function logic has_move(input int source_square, input int target_square);
        has_move = 0;
        for (int move_index = 0; move_index < recorded_move_count; move_index++) begin
            if (recorded_moves[move_index] == {source_square[5:0], target_square[5:0]}) begin
                has_move = 1;
            end
        end
    endfunction

    // The reference model steps by rank and file and omits castling and en passant.
    function logic [3:0] piece_at(input int square_index);
        piece_at = board_position[square_index * 4 +: 4];
    endfunction

    function logic is_white(input int square_index);
        is_white = piece_at(square_index) >= WHITE_PAWN && piece_at(square_index) <= WHITE_KING;
    endfunction

    function logic is_black(input int square_index);
        is_black = piece_at(square_index) >= BLACK_PAWN && piece_at(square_index) <= BLACK_KING;
    endfunction

    function logic is_empty(input int square_index);
        is_empty = !is_white(square_index) && !is_black(square_index);
    endfunction

    function logic is_own(input int square_index);
        is_own = black_to_move ? is_black(square_index) : is_white(square_index);
    endfunction

    function logic is_enemy(input int square_index);
        is_enemy = black_to_move ? is_white(square_index) : is_black(square_index);
    endfunction

    function logic is_on_board(input int board_rank, input int board_file);
        is_on_board = board_rank >= 0 && board_rank < 8 && board_file >= 0 && board_file < 8;
    endfunction

    task add_expected_move(input int source_square, input int board_rank, input int board_file);
        int target_square;
        if (is_on_board(board_rank, board_file)) begin
            target_square = board_rank * 8 + board_file;
            if (!is_own(target_square) &&
                piece_at(target_square) != (black_to_move ? WHITE_KING : BLACK_KING)) begin
                expected_move_set[source_square * 64 + target_square] = 1;
                expected_move_count++;
            end
        end
    endtask

    // Check the first occupied square for a capture before ending the ray.
    task add_sliding_moves(input int source_square, input int rank_step, input int file_step);
        int board_rank, board_file;
        board_rank = source_square / 8 + rank_step;
        board_file = source_square % 8 + file_step;
        while (is_on_board(board_rank, board_file)) begin
            add_expected_move(source_square, board_rank, board_file);
            if (!is_empty(board_rank * 8 + board_file)) begin
                break;
            end
            board_rank = board_rank + rank_step;
            board_file = board_file + file_step;
        end
    endtask

    task build_expected_moves();
        int board_rank, board_file, pawn_step;
        expected_move_set = '0;
        expected_move_count = 0;
        for (int square_index = 0; square_index < 64; square_index++) begin
            if (is_own(square_index)) begin
                board_rank = square_index / 8;
                board_file = square_index % 8;
                case (piece_at(square_index))
                    WHITE_PAWN, BLACK_PAWN: begin
                        pawn_step = black_to_move ? -1 : 1;
                        if (is_on_board(board_rank + pawn_step, board_file) &&
                            is_empty((board_rank + pawn_step) * 8 + board_file)) begin
                            add_expected_move(square_index, board_rank + pawn_step, board_file);
                            if (board_rank == (black_to_move ? 6 : 1) &&
                                is_empty((board_rank + 2 * pawn_step) * 8 + board_file)) begin
                                add_expected_move(square_index, board_rank + 2 * pawn_step, board_file);
                            end
                        end
                        if (is_on_board(board_rank + pawn_step, board_file - 1) &&
                            is_enemy((board_rank + pawn_step) * 8 + board_file - 1)) begin
                            add_expected_move(square_index, board_rank + pawn_step, board_file - 1);
                        end
                        if (is_on_board(board_rank + pawn_step, board_file + 1) &&
                            is_enemy((board_rank + pawn_step) * 8 + board_file + 1)) begin
                            add_expected_move(square_index, board_rank + pawn_step, board_file + 1);
                        end
                    end
                    WHITE_KNIGHT, BLACK_KNIGHT: begin
                        add_expected_move(square_index, board_rank + 2, board_file + 1);
                        add_expected_move(square_index, board_rank + 2, board_file - 1);
                        add_expected_move(square_index, board_rank - 2, board_file + 1);
                        add_expected_move(square_index, board_rank - 2, board_file - 1);
                        add_expected_move(square_index, board_rank + 1, board_file + 2);
                        add_expected_move(square_index, board_rank + 1, board_file - 2);
                        add_expected_move(square_index, board_rank - 1, board_file + 2);
                        add_expected_move(square_index, board_rank - 1, board_file - 2);
                    end
                    WHITE_BISHOP, BLACK_BISHOP: begin
                        add_sliding_moves(square_index, 1, 1);
                        add_sliding_moves(square_index, 1, -1);
                        add_sliding_moves(square_index, -1, 1);
                        add_sliding_moves(square_index, -1, -1);
                    end
                    WHITE_ROOK, BLACK_ROOK: begin
                        add_sliding_moves(square_index, 1, 0);
                        add_sliding_moves(square_index, -1, 0);
                        add_sliding_moves(square_index, 0, 1);
                        add_sliding_moves(square_index, 0, -1);
                    end
                    WHITE_QUEEN, BLACK_QUEEN: begin
                        add_sliding_moves(square_index, 1, 1);
                        add_sliding_moves(square_index, 1, -1);
                        add_sliding_moves(square_index, -1, 1);
                        add_sliding_moves(square_index, -1, -1);
                        add_sliding_moves(square_index, 1, 0);
                        add_sliding_moves(square_index, -1, 0);
                        add_sliding_moves(square_index, 0, 1);
                        add_sliding_moves(square_index, 0, -1);
                    end
                    WHITE_KING, BLACK_KING: begin
                        add_expected_move(square_index, board_rank + 1, board_file - 1);
                        add_expected_move(square_index, board_rank + 1, board_file);
                        add_expected_move(square_index, board_rank + 1, board_file + 1);
                        add_expected_move(square_index, board_rank, board_file - 1);
                        add_expected_move(square_index, board_rank, board_file + 1);
                        add_expected_move(square_index, board_rank - 1, board_file - 1);
                        add_expected_move(square_index, board_rank - 1, board_file);
                        add_expected_move(square_index, board_rank - 1, board_file + 1);
                    end
                    default: ;
                endcase
            end
        end
    endtask

    task fill_random_board(input int occupancy_percent);
        int occupancy_roll;
        board_position = '0;
        for (int square_index = 0; square_index < 64; square_index++) begin
            // Store the roll first to avoid an inline comparison bug in Verilator 5.048.
            occupancy_roll = $unsigned($random) % 100;
            if (occupancy_roll < occupancy_percent) begin
                place_piece(square_index, 1 + $unsigned($random) % 12);
            end
        end
    endtask

    task check_against_model(input string check_name);
        logic [4095:0] actual_move_set;
        int reported_mismatches;
        actual_move_set = '0;
        for (int move_index = 0; move_index < recorded_move_count; move_index++) begin
            actual_move_set[recorded_moves[move_index]] = 1;
        end
        // Comparing counts also catches duplicate moves.
        if (actual_move_set === expected_move_set && recorded_move_count == expected_move_count) begin
            passed_checks++;
        end else begin
            failed_checks++;
            $display("FAIL: %s: got %0d moves, expected %0d", check_name, recorded_move_count, expected_move_count);
            reported_mismatches = 0;
            for (int move_encoding = 0; move_encoding < 4096; move_encoding++) begin
                if (actual_move_set[move_encoding] !== expected_move_set[move_encoding] &&
                    reported_mismatches < 5) begin
                    $display("    %s move %0d -> %0d (piece %h)",
                             expected_move_set[move_encoding] ? "missing" : "extra",
                             move_encoding / 64, move_encoding % 64, piece_at(move_encoding / 64));
                    reported_mismatches++;
                end
            end
        end
    endtask

    initial begin
        #20_000_000;
        failed_checks++;
        $display("FAIL: TIMEOUT, scan_done never rose");
        $display("%0d passed, %0d failed", passed_checks, failed_checks);
        $finish;
    end

    initial begin
        rst_n = 0;
        start_scan = 0;
        black_to_move = 0;
        stall_scan = 0;
        board_position = '0;
        @(posedge clk);
        @(negedge clk) rst_n = 1;

        //test 1: Check 20 white opening moves, including e2-e4 and Ng1-f3.
        set_starting_position();
        black_to_move = 0;
        run_scan(0);
        check_result(recorded_move_count == 20, "start position white: 20 moves");
        check_result(has_move(12, 28) && has_move(6, 21), "start position white: e2-e4 and Ng1-f3");

        //test 2: Check 20 black opening moves, including e7-e5 and Ng8-f6.
        black_to_move = 1;
        run_scan(0);
        check_result(recorded_move_count == 20, "start position black: 20 moves");
        check_result(has_move(52, 36) && has_move(62, 45), "start position black: e7-e5 and Ng8-f6");

        //test 3: Check for 20 white opening moves, including e2-e4, under random stalls.
        black_to_move = 0;
        run_scan(1);
        check_result(recorded_move_count == 20 && has_move(12, 28),
                     "start position white with stall: 20 moves");

        //test 4: A lone white pawn on d4 can only advance to d5.
        black_to_move = 0;
        board_position = '0;
        place_piece(27, WHITE_PAWN);
        run_scan(0);
        check_result(recorded_move_count == 1 && has_move(27, 35), "pawn d4: d5");

        //test 5: A lone knight on d4 has eight moves.
        board_position = '0;
        place_piece(27, WHITE_KNIGHT);
        run_scan(0);
        check_result(recorded_move_count == 8, "knight d4: 8 moves");

        //test 6: A lone bishop on d4 has 13 moves.
        board_position = '0;
        place_piece(27, WHITE_BISHOP);
        run_scan(0);
        check_result(recorded_move_count == 13, "bishop d4: 13 moves");

        //test 7: A lone rook on d4 has 14 moves.
        board_position = '0;
        place_piece(27, WHITE_ROOK);
        run_scan(0);
        check_result(recorded_move_count == 14, "rook d4: 14 moves");

        //test 8: A lone queen on d4 has 27 moves.
        board_position = '0;
        place_piece(27, WHITE_QUEEN);
        run_scan(0);
        check_result(recorded_move_count == 27, "queen d4: 27 moves");

        //test 9: A lone king on d4 has eight moves.
        board_position = '0;
        place_piece(27, WHITE_KING);
        run_scan(0);
        check_result(recorded_move_count == 8, "king d4: 8 moves");

        //test 10: A knight on h1 can reach only f2 and g3.
        board_position = '0;
        place_piece(7, WHITE_KNIGHT);
        run_scan(0);
        check_result(recorded_move_count == 2 && has_move(7, 13) && has_move(7, 22), "knight h1: f2, g3 only");

        //test 11: A black king on h8 has three moves.
        board_position = '0;
        place_piece(63, BLACK_KING);
        black_to_move = 1;
        run_scan(0);
        check_result(recorded_move_count == 3, "black king h8 (last square): 3 moves");
        black_to_move = 0;

        //test 12: The a1 rook can capture the pawn on a4 but cannot reach a5.
        board_position = '0;
        place_piece(0, WHITE_ROOK);
        place_piece(24, BLACK_PAWN);
        run_scan(0);
        check_result(recorded_move_count == 10 && has_move(0, 24) && !has_move(0, 32),
                     "rook a1 captures a4 and stops");

        //test 13: The enemy king on a4 blocks the rook and cannot be captured.
        place_piece(24, BLACK_KING);
        run_scan(0);
        check_result(recorded_move_count == 9 && !has_move(0, 24), "rook a1 does not capture the king");

        //test 14: A blocker on e4 limits the e2 pawn to a single push.
        board_position = '0;
        place_piece(12, WHITE_PAWN);
        place_piece(28, BLACK_PAWN);
        run_scan(0);
        check_result(recorded_move_count == 1 && has_move(12, 20), "pawn e2 blocked: e3 only");

        //test 15: The e4 pawn can advance to e5 or capture on d5 and f5.
        board_position = '0;
        place_piece(28, WHITE_PAWN);
        place_piece(35, BLACK_KNIGHT);
        place_piece(37, BLACK_KNIGHT);
        run_scan(0);
        check_result(recorded_move_count == 3 && has_move(28, 36) && has_move(28, 35) && has_move(28, 37),
                     "pawn e4 captures");

        //test 16: Finish the scan with zero moves when white has no pieces.
        board_position = '0;
        place_piece(60, BLACK_KING);
        run_scan(0);
        check_result(recorded_move_count == 0 && scan_done, "no white pieces: 0 moves");

        //test 17: Compare move sets and counts on 500 random boards, alternating sides with optional stalls.
        for (int board_index = 0; board_index < 500; board_index++) begin
            fill_random_board(5 + board_index % 61);
            black_to_move = board_index % 2;
            build_expected_moves();
            run_scan(board_index % 4 >= 2);
            check_against_model($sformatf("random board #%0d", board_index));
            random_move_count += recorded_move_count;
            for (int move_index = 0; move_index < recorded_move_count; move_index++) begin
                random_moves_by_piece[piece_at(recorded_moves[move_index][11:6])]++;
            end
        end
        $display("random test: 500 boards, %0d moves compared", random_move_count);
        $display("  moves by piece: WP %0d WN %0d WB %0d WR %0d WQ %0d WK %0d | BP %0d BN %0d BB %0d BR %0d BQ %0d BK %0d",
                 random_moves_by_piece[1], random_moves_by_piece[2], random_moves_by_piece[3], random_moves_by_piece[4],
                 random_moves_by_piece[5], random_moves_by_piece[6], random_moves_by_piece[7], random_moves_by_piece[8],
                 random_moves_by_piece[9], random_moves_by_piece[10], random_moves_by_piece[11], random_moves_by_piece[12]);

        for (int piece_code = 1; piece_code <= 12; piece_code++) begin
            check_result(random_moves_by_piece[piece_code] > 0,
                         $sformatf("random test exercised piece %h", piece_code));
        end

        $display("%0d passed, %0d failed", passed_checks, failed_checks);
        $finish;
    end
endmodule
