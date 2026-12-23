// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

// $Id: $
// File name:   team_11.sv
// Created:     
// Author:      
// Description: 

`default_nettype none

module team_11 (
    `ifdef USE_POWER_PINS
        inout vccd1,	// User area 1 1.8V supply
        inout vssd1,	// User area 1 digital ground
    `endif
    // HW
    input logic clk, nrst,
    
    input logic en, //This signal is an enable signal for your chip. Your design should disable if this is low.
    
    // Logic Analyzer - Grant access to all 128 LA
    // input logic [31:0] la_data_in,
    // output logic [31:0] la_data_out,
    // input logic [31:0] la_oenb,


    // Wishbone master interface
    // output wire [31:0] ADR_O,
    // output wire [31:0] DAT_O,
    // output wire [3:0]  SEL_O,
    // output wire        WE_O,
    // output wire        STB_O,
    // output wire        CYC_O,
    // input wire [31:0]  DAT_I,
    // input wire         ACK_I,

    //DFT ports (DO NOT MODIFY)
    input  logic [31:0] dft_wdata,
    output logic [31:0] dft_rdata,

    // 34 out of 38 GPIOs (Note: if you need up to 38 GPIO, discuss with a TA)
    input  logic [33:0] gpio_in, // Breakout Board Pins
    output logic [33:0] gpio_out, // Breakout Board Pins
    output logic [33:0] gpio_oeb // Active Low Output Enable
    
    /*
    * Add other I/O ports that you wish to interface with the
    * Wishbone bus to the management core. For examples you can 
    * add registers that can be written to with the Wishbone bus
    */

    // You can also have input registers controlled by the Caravel Harness's on chip processor
);
    assign dft_rdata = dft_wdata; //DO NOT MODIFY

    logic [11:0] best_move;
    logic opponent_ready, reply_valid, no_legal_move;

    t11_engine_controller engine (
        .clk(clk), .rst_n(nrst && en),
        .opponent_move(gpio_in[11:0]), .opponent_valid(gpio_in[12]),
        .opponent_ready(opponent_ready), .best_move(best_move),
        .reply_valid(reply_valid), .no_legal_move(no_legal_move)
    );

    assign gpio_out = {6'b0, no_legal_move, reply_valid, opponent_ready, best_move, 13'b0};
    assign gpio_oeb = {6'b111111, {15{!en}}, {13{1'b1}}};


endmodule