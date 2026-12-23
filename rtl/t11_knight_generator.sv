// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_knight_generator (
    input  logic [5:0]  source_sq,
    input  logic [63:0] own_occupancy,
    output logic [63:0] move_mask
);
    localparam [63:0] NOT_A  = 64'hFEFEFEFEFEFEFEFE;
    localparam [63:0] NOT_AB = 64'hFCFCFCFCFCFCFCFC;
    localparam [63:0] NOT_H  = 64'h7F7F7F7F7F7F7F7F;
    localparam [63:0] NOT_GH = 64'h3F3F3F3F3F3F3F3F;
    logic [63:0] src;
    assign src = 64'b1 << source_sq;
    assign move_mask = (((src << 17) & NOT_A ) |
                        ((src << 10) & NOT_AB) |
                        ((src >>  6) & NOT_AB) |
                        ((src >> 15) & NOT_A ) |
                        ((src << 15) & NOT_H ) |
                        ((src <<  6) & NOT_GH) |
                        ((src >> 10) & NOT_GH) |
                        ((src >> 17) & NOT_H )) & ~own_occupancy;
endmodule
