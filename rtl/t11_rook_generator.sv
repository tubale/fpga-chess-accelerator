// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0

module t11_rook_generator (
    input  logic [5:0]  source_sq,
    input  logic [63:0] all_occupancy,
    input  logic [63:0] own_occupancy,
    output logic [63:0] move_mask
);
    //exact same function used for bishop ray gen
    //function calls use different df dr to get north, south, east, west rays
    function automatic logic [63:0] trace_ray (
        input logic [5:0]  src,
        input logic [63:0] occupied,
        input integer     dr,
        input integer     df
    );
        logic [63:0] bits;
        logic blocked;
        integer r, f, sq;
        begin
            bits    = 64'b0;
            blocked = 1'b0;
            r       = 0;
            f       = 0;
            sq      = 0;
            for (int step = 1; step < 8; step++) begin
                r = (int'(src) / 8) + dr*step;
                f = (int'(src) % 8) + df*step;
                if (!blocked && r >= 0 && r < 8 && f >= 0 && f < 8) begin
                    sq = 8*r + f;
                    bits[sq] = 1'b1;
                    if (occupied[sq]) blocked = 1'b1;
                end
            end
            trace_ray = bits;
        end
    endfunction


    assign move_mask = (trace_ray(source_sq, all_occupancy,  1,  0) |
                        trace_ray(source_sq, all_occupancy, -1,  0) |
                        trace_ray(source_sq, all_occupancy,  0,  1) |
                        trace_ray(source_sq, all_occupancy,  0, -1)) &
                        ~own_occupancy;
endmodule
