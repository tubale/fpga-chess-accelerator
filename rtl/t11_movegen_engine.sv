// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_movegen_engine (
    input logic clk,
    input logic rst_n,
    input logic [255:0] curr_position,
    input logic side_to_move, // 0 = White, 1 = Black
    input logic gen_start,
    output logic [11:0] legal_move, // {from[5:0], to[5:0]}
    output logic legal_valid,
    output logic engine_done
);
 
//state extraction int wires
logic [63:0] all_occupancy, own_occupancy, enemy_occupancy;
//stage 1 int wires
logic [11:0] candidate_move;
logic cand_valid, gen_done, stall;
//stage 1 register int wires
logic [11:0] candidate_moveq1;
logic valid_q1;
//stage 2 int wires
logic [11:0] candidate_move2;
logic is_legal, check_ready;
//stage 2 register int wires
logic [11:0] candidate_moveq2;
logic is_legal_q;
 
t11_state_extraction decode(.curr_position(curr_position), .active_turn(side_to_move), .all_occupancy(all_occupancy), .own_occupancy(own_occupancy), .enemy_occupancy(enemy_occupancy));
t11_pseudo_legal_move_gen stage1(.clk(clk), .rst_n(rst_n), .start_scan(gen_start), .stall(stall),  .active_turn(side_to_move), .curr_position(curr_position), .all_occupancy(all_occupancy), .own_occupancy(own_occupancy), .enemy_occupancy(enemy_occupancy), .out_move(candidate_move), .out_move_valid(cand_valid), .scan_done(gen_done));
t11_register_stage1 stage1reg(.clk(clk), .rst_n(rst_n), .ready(check_ready), .out_move_q(candidate_move), .out_move_valid_q(cand_valid), .out_move_q1(candidate_moveq1), .out_move_valid_q1(valid_q1), .stall(stall));
t11_king_legality_check stage2(.clk(clk), .rst_n(rst_n), .start(gen_start), .curr_position(curr_position), .out_move_q1(candidate_moveq1), .out_move_valid_q1(valid_q1), .active_turn(side_to_move), .candidate_move2(candidate_move2), .is_legal(is_legal), .ready(check_ready));
t11_register_stage2 stage2reg(.clk(clk), .rst_n(rst_n), .candidate_move2(candidate_move2), .is_legal(is_legal), .candidate_moveq2(candidate_moveq2), .is_legal_q(is_legal_q));
assign legal_move = candidate_moveq2;
assign legal_valid = is_legal_q;

logic all_done, delay1, delay2;
assign all_done = gen_done & ~valid_q1 & check_ready;
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
    delay1 <= 1'b0;
    delay2 <= 1'b0;
    end else begin
        delay1 <= all_done;
        delay2 <= delay1;
    end
end

assign engine_done = all_done && delay2;
endmodule