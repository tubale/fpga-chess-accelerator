// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_register_stage2(
    input  logic clk, rst_n, is_legal,
    input  logic [11:0] candidate_move2,
    output logic [11:0] candidate_moveq2,
    output logic is_legal_q
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            candidate_moveq2 <= 12'd0;
            is_legal_q       <= 1'b0;
        end else begin
            candidate_moveq2 <= candidate_move2;
            is_legal_q       <= is_legal;
        end
    end
endmodule
