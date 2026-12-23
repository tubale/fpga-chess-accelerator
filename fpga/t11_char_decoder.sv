// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

`default_nettype none

// Converts a character code into a seven-segment display pattern
module t11_char_decoder (
    input logic [4:0] char_code,
    output logic [7:0] segments
);

    always_comb begin
        case (char_code)
            1: segments = 8'b00000110;
            2: segments = 8'b01011011;
            3: segments = 8'b01001111;
            4: segments = 8'b01100110;
            5: segments = 8'b01101101;
            6: segments = 8'b01111101;
            7: segments = 8'b00000111;
            8: segments = 8'b01111111;
            9: segments = 8'b01101111;
            10: segments = 8'b01110111;
            11: segments = 8'b01111100;
            12: segments = 8'b00111001;
            13: segments = 8'b01011110;
            14: segments = 8'b01111001;
            15: segments = 8'b01110001;
            16: segments = 8'b00111101;
            17: segments = 8'b01110110;
            18: segments = 8'b01000110;
            default: segments = 8'b00000000;
        endcase
    end

endmodule
