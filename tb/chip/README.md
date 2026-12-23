# Original NEBULA VI chip-level verification

These original sources were extracted from the Team 11 Caravel DV environment:

- `team_11_tb.v` — chip-level Verilog testbench using the Caravel instance and GPIO interface.
- `team_11.c` — firmware for the integrated test.

The supplied [simulation screenshot](../../results/asic/evidence/chip-rtl-simulation.webp) shows the RTL run completing the e4/d5 and exd5/Qxd5 move exchanges and printing the passing monitor result.

These files are archived reference sources and require the original chip harness, its firmware build and memory image, and simulation models. The standalone Makefile intentionally runs only the self-contained SystemVerilog testbenches in the parent directory. Gate-level pass evidence was not supplied.
