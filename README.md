# FPGA-to-ASIC Chess Accelerator

**Purdue University | STARS Design Track 2026 | NEBULA VI, Team 11**

## Project Overview

A hardware-based chess accelerator implemented in SystemVerilog that generates, evaluates, and selects chess moves directly in digital logic.

The design was prototyped on a Lattice iCE40HX8K FPGA and hardened as a custom ASIC macro for Purdue University's NEBULA VI chip.

The accelerator accepts an opponent's move, updates its internal chessboard, generates candidate moves, verifies their legality, and selects the highest-scoring response using a hardware-based evaluation engine.

The project encompasses the complete digital hardware development process, including:

- RTL design and implementation
- Functional verification
- FPGA prototyping
- Chip-level integration and simulation
- ASIC synthesis and physical design
- DRC, LVS, and antenna verification
- GDSII layout generation

[FPGA Demonstration Video](https://www.youtube.com/watch?v=tGzro9UOY5c)

## FPGA Demonstration

The accelerator was prototyped on the Lattice iCE40HX8K FPGA using pushbuttons for move entry and seven-segment displays to communicate the engine's response.

The FPGA implementation allows users to play against the hardware chess engine in real time.

[FPGA Implementation](fpga/)

## System Architecture

![Top-Level Architecture](docs/diagrams/00_top_level_L1_Top_Level.png)

The accelerator consists of five primary subsystems:

| Module              | Function                                                           |
| ------------------- | ------------------------------------------------------------------ |
| Engine Controller   | Coordinates engine operation and manages the search process        |
| Position Update     | Maintains the chessboard state and tracks player turns             |
| Move Generation     | Generates candidate moves based on piece movement rules            |
| King Legality Check | Rejects moves that leave the king in check                         |
| Move Selection      | Evaluates candidate moves and selects the highest-scoring response |

### Position Update

![Position Update](docs/diagrams/02_position_update_L2_Position_Update.png)

Maintains a 256-bit representation of the chessboard, updates piece positions, handles captures, and tracks the active player.

### Move Generation

![Move Generation](docs/diagrams/03_movegen_engine_L2_Move_Gen_Engine.png)

Generates candidate moves based on piece movement rules, board occupancy, and the current game state. Candidate moves are subsequently evaluated for king safety.

### Move Selection

![Move Selection](docs/diagrams/04_move_selection_engine_L2_Move_Selection_Engine.png)

Evaluates legal candidate moves using a pipelined scoring architecture that incorporates capture values, positional bonuses, and pawn promotion.

The highest-scoring move is retained by the best-move tracker and returned to the engine controller.

### Data Representation

| Parameter            | Specification                                      |
| -------------------- | -------------------------------------------------- |
| Board representation | 256 bits                                           |
| Board dimensions     | 64 squares × 4 bits                                |
| Move encoding        | 12 bits                                            |
| Source square        | 6 bits                                             |
| Destination square   | 6 bits                                             |
| Move evaluation      | Capture value + positional bonus + promotion bonus |
| Search depth         | One ply                                            |

The engine supports queen promotion and updating player-entered castling moves. Generated castling and en passant are currently unsupported.

## Verification

### Module-Level Verification

SystemVerilog testbenches were developed to verify individual hardware modules, including:

- Board initialization and reset
- Piece movement and captures
- Move decoding
- Destination register operation
- Piece selection
- Move generation
- Move scoring and selection
- Randomized board configurations

| Testbench                       | Status          |
| ------------------------------- | --------------- |
| Position Update                 | PASS            |
| Move Selection Engine           | PASS            |
| Remaining standalone regression | Results pending |

### Chip-Level RTL Simulation

The accelerator was integrated into the NEBULA VI chip-level RTL simulation environment using the Caravel harness.

The integration test verified communication through the GPIO interface, board state updates, and consecutive chess move exchanges.

| Turn | Opponent Move | Engine Response |
| ---- | ------------- | --------------- |
| 1    | e4            | d5              |
| 2    | exd5          | Qxd5            |

**Simulation Result: NEBULA Team 11 (RTL) Passed**

![Chip-Level RTL Simulation](results/asic/evidence/chip-rtl-simulation.webp)

[Chip-Level Testbench and Firmware](tb/chip/)

## ASIC Physical Implementation

Following FPGA prototyping and functional verification, the accelerator was hardened using OpenLane for integration into the NEBULA VI ASIC.

The physical implementation process included:

- Logic synthesis and technology mapping
- Floorplanning
- Standard-cell placement
- Clock tree synthesis
- Physical routing
- Design rule verification
- Layout versus schematic verification
- Antenna verification
- GDSII layout generation

### Physical Layout

![ASIC Physical Layout](results/asic/evidence/tapeout-constraints.webp)

The accelerator was implemented within a fixed 500 × 500 µm macro footprint for integration into the larger NEBULA VI chip.

### ASIC Implementation Results

| Metric                           |       Result |
| -------------------------------- | -----------: |
| Logic Area (team-reported)       |   87,110 µm² |
| Logic Cell Count (team-reported) |        8,317 |
| Flip-Flops                       |          507 |
| Macro Dimensions                 | 500 × 500 µm |
| Magic DRC Errors                 |            0 |
| KLayout DRC Errors               |            0 |
| LVS Errors                       |            0 |
| Final Routing DRC Errors         |            0 |
| Antenna Violations               |            0 |
| GDSII Generation                 |    Completed |

The archived OpenLane reports document zero final physical verification errors. Slow-corner setup timing violations remained in the archived static timing analysis.

Additional details about the reported metrics, timing results, and GDSII provenance are available in the physical design documentation.

- [GDSII Layout](results/asic/team_11.gds)
- [Physical Implementation Reports](results/asic/)
- [Implementation Metrics](results/asic/metrics.csv)
- [Timing Analysis](results/asic/timing-summary.rpt)

## Running Simulations

### Requirements

- Verilator 5
- Python 3
- C++ compiler
- Make

### Run Core Testbenches

```bash
make test-core
```

### Run Full Regression

```bash
make test
```

### Run FPGA Hierarchy Lint

```bash
make lint
```

Simulation logs and waveform files are generated in the `build/` directory.

The Python test runner automates the execution of the SystemVerilog testbenches. Chip-level simulation requires the original NEBULA VI Caravel environment.

## Repository Structure

```text
fpga-chess-accelerator/
├── rtl/                # SystemVerilog accelerator modules
├── fpga/               # FPGA interface and pin constraints
├── tb/                 # SystemVerilog testbenches
│   └── chip/           # Chip-level testbench and firmware
├── scripts/            # Automated regression testing
├── docs/
│   └── diagrams/       # RTL architecture diagrams
├── results/
│   └── asic/           # GDSII, layout and verification reports
├── Makefile
├── LICENSE
└── README.md
```

## Team

Developed as part of Purdue University's 2026 STARS Design Track, NEBULA VI, Team 11.

- Tanay Ubale

[Original Team Repository](https://github.com/STARS-Design-Track-2026/nebula-vi-team-11)
