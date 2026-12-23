// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

//will record which side to move since white always move first
module t11_turn_reg (
    input logic clk,
    input logic rst_n,
    input logic move_valid,
    output logic side_to_move // 0 = White, 1 = Black
);
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        side_to_move <= 1'b0;
    else if (move_valid)
        side_to_move <= ~side_to_move;
end
endmodule
