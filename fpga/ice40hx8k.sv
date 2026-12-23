// SPDX-FileCopyrightText: 2026 Purdue University
// SPDX-License-Identifier: Apache-2.0


module ice40hx8k (hwclk,pb,ss7,ss6,ss5,ss4,ss3,ss2,ss1,ss0,left,right,red,green,blue,
                  Rx, Tx, CTSn, DCDn);
    input hwclk;
    input [20:0] pb;
    output [7:0] ss7,ss6,ss5,ss4,ss3,ss2,ss1,ss0;
    output [7:0] left,right;
    output red,green,blue;
    input Rx;
    output Tx, CTSn, DCDn;

    wire reset;
    reset_on_start ros (reset, hwclk, pb[3] && pb[0] && pb[16]);
    // Named connections include the unused UART ports explicitly.
    top top_inst (
      .hwclk(hwclk), .reset(reset), .pb(pb),
      .left(left), .right(right),
      .ss7(ss7), .ss6(ss6), .ss5(ss5), .ss4(ss4),
      .ss3(ss3), .ss2(ss2), .ss1(ss1), .ss0(ss0),
      .red(red), .green(green), .blue(blue),
      .txdata(), .rxdata(8'b0), .txclk(), .rxclk(),
      .txready(1'b0), .rxready(1'b0)
    );
    // Serial links are unused by the chess accelerator.
    assign Tx = 1'b1;
    assign CTSn = 1'b1;
    assign DCDn = 1'b1;

endmodule

module reset_on_start(
    output logic reset,
    input logic clk,
    input logic manual
);
  logic [2:0] startup = 4;
  assign reset = startup[2] | manual;    // MSB drives the reset signal
  always @ (posedge clk, posedge manual)
    if (manual == 1)
      startup <= 4;             // start with reset low to get a rising edge
    else begin
        case(startup)
            4: startup <= 5;
            5: startup <= 6;
            6: startup <= 7;
            7: startup <= 0;    // pull reset low here
        endcase
    end
endmodule
