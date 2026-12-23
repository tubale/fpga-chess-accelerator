# FPGA Chess Accelerator

A SystemVerilog chess move generation and selection engine developed by Team 11 in Purdue University's 2026 STARS Design Track (NEBULA VI). The design was demonstrated on a Lattice iCE40HX8K FPGA and hardened for ASIC integration in the original team project.

[Demo video](https://www.youtube.com/watch?v=tGzro9UOY5c) · [Architecture diagrams](docs/diagrams/) · [Original ASIC results](results/asic/)

## Architecture

![Team 11 top-level RTL architecture](docs/diagrams/00_top_level_L1_Top_Level.png)

The engine maintains a 256-bit board, enumerates candidate moves, checks king safety, and scores legal moves to select a reply. Its controller accepts an opponent move, commits the new position, starts a search, and commits the selected reply.

| Block | Implementation |
| --- | --- |
| Engine controller | [t11_engine_controller.sv](rtl/t11_engine_controller.sv) |
| Board state | [t11_position_update.sv](rtl/t11_position_update.sv), [t11_turn_reg.sv](rtl/t11_turn_reg.sv) |
| Move generation | [t11_movegen_engine.sv](rtl/t11_movegen_engine.sv), piece generators, scan controller |
| King legality | [t11_king_legality_check.sv](rtl/t11_king_legality_check.sv) and its controller |
| Move scoring | [t11_move_selection_engine.sv](rtl/t11_move_selection_engine.sv), capture and position points |
| FPGA interface | [fpga/](fpga/) (button entry, display, board wrapper, pin map) |

### Data representation

- Board: 64 squares × 4 bits, indexed from a1 (0) to h8 (63).
- Move: 12 bits, source in bits 11:6 and destination in bits 5:0. In each square, rank is the upper three bits and file the lower three bits.
- Example: e2–e4 encodes as `0x31C`.
- Piece encoding: 0 = empty, 1–6 = White pawn through king, 7–12 = Black pawn through king.
- Scoring: capture value + destination-square bonus + an 800-point queen promotion bonus. The first candidate wins a tie.

This is a one-ply heuristic engine. It supports queen promotion and updates player-entered castling moves. Generated castling and en passant are unsupported. The player is responsible for submitting legal opponent moves.

## Repository layout

```
rtl/           Chess engine RTL and GPIO adapter
fpga/          FPGA top-level, UI modules, iCE40HX8K pin map
tb/            Original unit testbenches and standalone opening test
scripts/       Verilator regression runner
docs/diagrams/ Original Team 11 architecture diagrams
results/asic/  Selected archived Team 11 OpenLane reports
```

## Verification

Requires Verilator 5, Python 3, Make and a C++ compiler.

```sh
make test-core   # Board updates and move selection
make test        # All available standalone testbenches
make lint        # Elaborate the iCE40HX8K hierarchy
```

Individual tests can be run with `python3 scripts/run_tests.py engine_opening_tb`. Compile and simulation logs and any generated VCD files are written under `build/`.

The original tests cover board reset, moves and captures, invalid move scoring, destination registers, move decoding, piece selection and pseudo-legal generation (including 500 randomized boards). A new standalone opening test checks the expected demonstration replies. No simulator was available when this repository was extracted, so the reorganized build and tests have not yet been executed.

## Hardware demonstration

On the original FPGA board, reset and enter E, 2, Y, E, 4, then Z. The documented expected reply is d7–d5. Reset and press 9 to request the engine's White opening d2–d4. The display uses seven-segment digits to show the selected move.

The pin constraints are for the ECE270 rev-2 breakout board using the iCE40HX8K-CT256 package. A fresh FPGA bitstream and resource/timing report have not yet been generated for this standalone layout.

## ASIC implementation evidence

Selected original OpenLane metrics and timing summary are included in [results/asic/](results/asic/README.md). The original design targeted a 25 ns clock period. The archived report shows positive nominal-corner setup slack but negative slow-corner setup slack; full timing closure was not achieved in that report.

## Credits

Original team project: [STARS Design Track 2026, NEBULA VI, Team 11](https://github.com/STARS-Design-Track-2026/nebula-vi-team-11).

- Tanay Ubale
- Aniruddha Kumar
- Huy Ngoc Nyugen (spelling as recorded in the source project)
- Aditi Mulaka
- Peer mentor: Aadi Wu

This repository is a curated derivative of the collaborative team project. The original authorship, Apache 2.0 license, and NOTICE are retained. Personal contributions will be documented separately once confirmed by the portfolio owner. The standalone test runner, opening test and FPGA wrapper wiring adaptations were added during repository preparation.

Source project snapshot: `f5355aeef484f3ee38c6a8e983ac3d8674f169ca`.
