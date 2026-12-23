# FPGA-to-ASIC Chess Accelerator

A hardware chess move generation and selection engine implemented in SystemVerilog, prototyped on a Lattice iCE40HX8K FPGA, and hardened as a custom ASIC macro for Purdue University's NEBULA VI chip. Developed by Team 11 in the 2026 STARS Design Track.

[FPGA demonstration](https://www.youtube.com/watch?v=tGzro9UOY5c) · [Physical design results](results/asic/) · [GDSII layout](results/asic/team_11.gds) · [Chip-level testbench](tb/chip/)

## Project results

| Metric | Result |
| --- | --- |
| Logic area (team-reported) | 87,110 µm² |
| Logic cell count (team-reported) | 8,317 cells |
| Flip-flops | 507 |
| ASIC macro footprint | 500 × 500 µm |
| Magic and KLayout DRC | 0 errors each |
| Layout versus schematic (LVS) | 0 errors |
| Final routing DRC and antenna violations | 0 |
| Integrated chip-level RTL simulation | Passed |
| Physical layout deliverable | GDSII, `team_11_Wrapper` |

The physical-check results come from the archived Team 11 OpenLane reports. The team-reported logic area and cell count use a different reporting scope from the archived physical-design instance totals. See [the detailed implementation notes](results/asic/README.md) for that distinction, source provenance, and timing limitations.

## RTL-to-GDSII implementation

The team took the chess engine through the ASIC implementation flow, from RTL and verification to FPGA demonstration, macro hardening and physical verification for integration into NEBULA VI.

```mermaid
flowchart TD
    A[SystemVerilog RTL] --> B[Module-level simulation]
    B --> C[FPGA prototype]
    B --> D[Chip-level RTL simulation]
    C --> E[OpenLane synthesis and hardening]
    D --> E
    E --> F[Floorplanning, placement and routing]
    F --> G[DRC, LVS and antenna checks]
    G --> H[GDSII macro delivery]
```

The macro was constrained to a 500 µm × 500 µm footprint. The archived routing metrics record an initial 181 routing DRC errors and zero final errors after routing iterations. Magic, KLayout, LVS, and antenna checks also report zero errors or violations. The archived static timing analysis still reports slow-corner setup violations, so full multi-corner timing closure is outside the demonstrated results.

![Team 11 presentation showing the hardened macro layout, chip layout and NEBULA macro placement](results/asic/evidence/tapeout-constraints.webp)

## Architecture

![Team 11 top-level RTL architecture](docs/diagrams/00_top_level_L1_Top_Level.png)

The accelerator maintains a 256-bit board, enumerates candidate moves, checks king safety, and scores legal moves with a two-stage scoring pipeline and best-move tracker. The controller accepts an opponent move, commits the new position, starts a search, and commits the selected reply.

| Block | Implementation |
| --- | --- |
| Engine control | [t11_engine_controller.sv](rtl/t11_engine_controller.sv) |
| Board state and turn tracking | [t11_position_update.sv](rtl/t11_position_update.sv), [t11_turn_reg.sv](rtl/t11_turn_reg.sv) |
| Move generation | [t11_movegen_engine.sv](rtl/t11_movegen_engine.sv), piece generators and scan controller |
| King safety | [t11_king_legality_check.sv](rtl/t11_king_legality_check.sv) and its controller |
| Move scoring and selection | [t11_move_selection_engine.sv](rtl/t11_move_selection_engine.sv), capture and positional scoring, best-move tracker |
| FPGA and chip GPIO | [fpga/](fpga/), [team_11.sv](rtl/team_11.sv) |

### Data representation

- Board: 64 squares × 4 bits, indexed from a1 (0) to h8 (63).
- Move: 12 bits (source in bits 11:6, destination in bits 5:0). The upper three bits of each square encode rank; the lower three encode file.
- Example: e2–e4 encodes as `0x31C`.
- Piece encoding: 0 = empty, 1–6 = White pawn through king, 7–12 = Black pawn through king.
- Scoring: capture value + destination-square bonus + an 800-point queen promotion bonus. The first candidate wins a tie.

The engine implements a one-ply heuristic. It supports queen promotion and updating player-entered castling moves; generated castling and en passant are unsupported. The player supplies legal opponent moves.

## Verification

### Chip-level RTL simulation

The original NEBULA VI Caravel integration test used firmware and GPIO stimulus to exercise the chess macro in the chip-level RTL environment. The observed moves were:

| Turn | Opponent | Engine reply |
| --- | --- | --- |
| 1 | e4 | d5 |
| 2 | exd5 | Qxd5 |

The simulation monitor reported **NEBULA Team 11 (RTL) Passed**.

![Chip-level RTL simulation output confirming two move exchanges and a passing monitor result](results/asic/evidence/chip-rtl-simulation.webp)

The [original chip-level testbench and firmware](tb/chip/) are retained as reference. They require the original NEBULA VI/Caravel environment and are separate from the standalone regression. This screenshot establishes an RTL pass; gate-level simulation is not established by this evidence.

### Standalone SystemVerilog regression

Requires Verilator 5, Python 3, Make and a C++ compiler. The Python script launches the SystemVerilog simulator and collects results.

```sh
make test-core   # Board updates and move selection
make test        # All standalone testbenches
make lint        # Elaborate the FPGA hierarchy
```

The board update and move selection tests passed on the portfolio owner's Mac after updating the original testbench instance names. The remaining standalone integration and unit test results are pending. Original tests exercise reset, captures, invalid candidate scoring, move decoding, destination registers, piece selection and pseudo-legal generation (including 500 randomized boards).

Compile logs, simulation logs and any generated VCD files are written under `build/`.

## FPGA demonstration

On the original FPGA board, enter E, 2, Y, E, 4, then Z. The documented expected reply is d7–d5. Reset and press 9 to request the engine's White opening d2–d4. The display uses seven-segment digits to show the selected move.

The pin constraints target the ECE270 rev-2 breakout board with the iCE40HX8K-CT256. New FPGA utilization and timing measurements for the standalone repository remain pending.

## Repository layout

```
rtl/              Chess engine RTL and GPIO adapter
fpga/             FPGA top-level, UI modules and pin map
tb/               Standalone SystemVerilog verification
tb/chip/          Archived chip-level testbench and firmware
scripts/          Verilator regression runner
docs/diagrams/    Original architecture diagrams
results/asic/     GDSII, physical-check and timing evidence
```

## Credits

Original team project: [STARS Design Track 2026, NEBULA VI, Team 11](https://github.com/STARS-Design-Track-2026/nebula-vi-team-11).

- Tanay Ubale
- Aniruddha Kumar
- Huy Ngoc Nyugen (spelling as recorded in the source project)
- Aditi Mulaka
- Peer mentor: Aadi Wu

This is a curated derivative of the collaborative team project. Original authorship, Apache 2.0 license and NOTICE are retained. The standalone regression runner, opening test and FPGA wrapper wiring adaptations were added during portfolio preparation.

Original archive snapshot: `f5355aeef484f3ee38c6a8e983ac3d8674f169ca`.
