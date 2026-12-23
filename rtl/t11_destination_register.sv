// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_destination_register (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        load_mask,      //replace stored mask with new mask when high
    input  logic        clear_bit,      //clears destination bit when high
    input  logic [63:0] new_mask,       //the mask from piece generators with whichever moves have already been emitted eliminated
    input  logic [5:0]  bit_to_clear,   //index of destination bit to clear
    output logic [63:0] pending_mask    //the new mask with the destination bit cleared once emitted from move emitter
);

//register stores remaining pseudo-legal destination for currently selected piece


    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pending_mask <= 64'b0;
        else if (load_mask)
            pending_mask <= new_mask;
        else if (clear_bit) //clear the move you just outputted from the move emitter
            pending_mask[bit_to_clear] <= 1'b0;
    end
endmodule

