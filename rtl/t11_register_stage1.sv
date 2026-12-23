// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_register_stage1(
    input logic clk, rst_n,
    input logic ready,
    input logic [11:0] out_move_q,
    input logic out_move_valid_q,
    output logic [11:0] out_move_q1,
    output logic out_move_valid_q1,
    output logic stall   
);               
assign stall = out_move_valid_q1 & ~ready;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        out_move_q1 <= 12'd0;
        out_move_valid_q1 <= 1'b0;
    end else if (!stall) begin
        out_move_q1 <= out_move_q;
        out_move_valid_q1 <= out_move_valid_q;
    end
end
endmodule
