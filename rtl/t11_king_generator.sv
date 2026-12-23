// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_king_generator (
    input  logic [5:0]  source_sq,
    input  logic [63:0] own_occupancy,
    output logic [63:0] move_mask
);
    localparam [63:0] NOT_A = 64'hFEFEFEFEFEFEFEFE;
    localparam [63:0] NOT_H = 64'h7F7F7F7F7F7F7F7F;
    logic [63:0] src;
    assign src = 64'b1 << source_sq;
    assign move_mask = (((src << 8) | (src >> 8)) |
                        (((src << 1) | (src << 9) | (src >> 7)) & NOT_A) |
                        (((src >> 1) | (src >> 9) | (src << 7)) & NOT_H)) &
                        ~own_occupancy;
endmodule
