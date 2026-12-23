// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_reply_display (
    input  logic clk, 
    input  logic rst_n,
    input  logic [11:0] best_move,
    input  logic reply_valid,
    output logic [7:0] ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0
);
    localparam [4:0] CHAR_A = 5'd10, CHAR_1 = 5'd1,
                           ENTER = 5'd18, CLEAR = 5'd31;
    logic [11:0] displayed_move;
    logic has_reply;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            displayed_move <= 12'd0;
            has_reply <= 1'b0;
        end else if (reply_valid) begin
            displayed_move <= best_move;
            has_reply <= 1'b1;
        end
    end

    // Each square is {rank[2:0], file[2:0]}, with a1 encoded as zero.
    logic [4:0] from_file, from_rank, to_file, to_rank;
    assign from_file = CHAR_A + {2'b0, displayed_move[8:6]};
    assign from_rank = CHAR_1 + {2'b0, displayed_move[11:9]};
    assign to_file   = CHAR_A + {2'b0, displayed_move[2:0]};
    assign to_rank   = CHAR_1 + {2'b0, displayed_move[5:3]};

    assign {ss7, ss6, ss5} = 24'd0;
    t11_char_decoder dec4 (.char_code(has_reply ? from_file : CLEAR), .segments(ss4));
    t11_char_decoder dec3 (.char_code(has_reply ? from_rank : CLEAR), .segments(ss3));
    t11_char_decoder dec2 (.char_code(has_reply ? ENTER : CLEAR), .segments(ss2));
    t11_char_decoder dec1 (.char_code(has_reply ? to_file : CLEAR), .segments(ss1));
    t11_char_decoder dec0 (.char_code(has_reply ? to_rank : CLEAR), .segments(ss0));
endmodule
