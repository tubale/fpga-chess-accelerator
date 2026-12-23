// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`default_nettype none

module t11_io_inputs (
    input logic hz100, reset,
    input logic [20:0] pb,

    output logic [7:0] ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0,

    output logic [11:0] new_move,
    output logic move_valid,
    input logic input_enable,
    output logic entry_start
);

    // Give each button character a 5 bit value
    localparam [4:0]
        CHAR_1 = 5'd1,
        CHAR_2 = 5'd2,
        CHAR_3 = 5'd3,
        CHAR_4 = 5'd4,
        CHAR_5 = 5'd5,
        CHAR_6 = 5'd6,
        CHAR_7 = 5'd7,
        CHAR_8 = 5'd8,
        CHAR_A = 5'd10,
        CHAR_B = 5'd11,
        CHAR_C = 5'd12,
        CHAR_D = 5'd13,
        CHAR_E = 5'd14,
        CHAR_F = 5'd15,
        CHAR_G = 5'd16,
        CHAR_H = 5'd17,
        ENTER = 5'd18,
        DONE = 5'd19,
        CLEAR = 5'd31;

    // Characters shown on the displays
    logic [4:0] d4, d3, d2, d1, d0;

    // Track button presses
    logic [20:0] pb_prev, pressed;

    logic key_valid;
    logic [4:0] key_code;

    // Track which character is being entered
    logic [2:0] input_count;
    logic entry_complete;

    //Does input match expected format (file, rank, separator, file, rank)
    assign entry_complete = (input_count == 3'd5) &&
                            (d4 >= CHAR_A && d4 <= CHAR_H) &&
                            (d3 >= CHAR_1 && d3 <= CHAR_8) &&
                            (d2 == ENTER) &&
                            (d1 >= CHAR_A && d1 <= CHAR_H) &&
                            (d0 >= CHAR_1 && d0 <= CHAR_8);


    // Square addresses
    logic [5:0] from_sq, to_sq;

    // Convert chess coordinates into 6-bit square addresses
    assign from_sq = {3'(d3 - CHAR_1), 3'(d4 - CHAR_A)};
    assign to_sq = {3'(d0 - CHAR_1), 3'(d1 - CHAR_A)};

    // Detect new button presses
    // Make sure held keys don't replay on enable
    assign pressed = input_enable ? (pb & ~pb_prev) : 21'd0;
    assign entry_start = (input_count == 3'd0) && key_valid && !pressed[0] && !pressed[19];



    always_comb begin
        key_valid = 1'b1;
        key_code = CLEAR;

        if (pressed[1]) key_code = CHAR_1;
        else if (pressed[2]) key_code = CHAR_2;
        else if (pressed[3]) key_code = CHAR_3;
        else if (pressed[4]) key_code = CHAR_4;
        else if (pressed[5]) key_code = CHAR_5;
        else if (pressed[6]) key_code = CHAR_6;
        else if (pressed[7]) key_code = CHAR_7;
        else if (pressed[8]) key_code = CHAR_8;
        else if (pressed[10]) key_code = CHAR_A;
        else if (pressed[11]) key_code = CHAR_B;
        else if (pressed[12]) key_code = CHAR_C;
        else if (pressed[13]) key_code = CHAR_D;
        else if (pressed[14]) key_code = CHAR_E;
        else if (pressed[15]) key_code = CHAR_F;
        else if (pressed[16]) key_code = CHAR_G;
        else if (pressed[17]) key_code = CHAR_H;
        else if (pressed[18]) key_code = ENTER;
        else if (pressed[19]) key_code = DONE;
        else key_valid = 1'b0;
    end

    // Store characters and send the move
    always_ff @(posedge hz100 or posedge reset) begin
        if (reset) begin
            pb_prev <= 21'b0;

            d4 <= CLEAR;
            d3 <= CLEAR;
            d2 <= CLEAR;
            d1 <= CLEAR;
            d0 <= CLEAR;

            input_count <= 3'd0;

            new_move <= 12'd0;
            move_valid <= 1'b0;
        end
        else begin
            pb_prev <= pb;
            move_valid <= 1'b0;

            // Clear the input
            if (pressed[0]) begin
                input_count <= 3'd0;

                d4 <= CLEAR;
                d3 <= CLEAR;
                d2 <= CLEAR;
                d1 <= CLEAR;
                d0 <= CLEAR;
            end

            // Done clears entry and submits if format is complete
            else if (pressed[19]) begin

                if (entry_complete) begin
                    new_move <= {from_sq, to_sq};
                    move_valid <= 1'b1;
                end


                input_count <= 3'd0;

                d4 <= CLEAR;
                d3 <= CLEAR;
                d2 <= CLEAR;
                d1 <= CLEAR;
                d0 <= CLEAR;
            end

            // Button 9 requests the engine's opening move on an empty entry.
            else if (pressed[9] && input_count == 0 && !key_valid) begin
                new_move <= 12'h000; // a1-a1 is reserved; never a chess move.
                move_valid <= 1'b1;
            end


            // Store each character in its display
            else if (key_valid && input_count < 3'd5) begin
                case (input_count)
                    3'd0: d4 <= key_code; // Letter of starting point 
                    3'd1: d3 <= key_code; // Number of starting point
                    3'd2: d2 <= key_code; // Enter (>)
                    3'd3: d1 <= key_code; // Letter of final point
                    3'd4: d0 <= key_code; // Number of final point
                    default: begin end
                endcase

                input_count <= input_count + 1'b1;
            end
        end
    end
    // Seven-segment displays
    assign {ss7, ss6, ss5} = 24'd0;
    t11_char_decoder dec4 (.char_code(d4), .segments(ss4));
    t11_char_decoder dec3 (.char_code(d3), .segments(ss3));
    t11_char_decoder dec2 (.char_code(d2), .segments(ss2));
    t11_char_decoder dec1 (.char_code(d1), .segments(ss1));
    t11_char_decoder dec0 (.char_code(d0), .segments(ss0));

endmodule

