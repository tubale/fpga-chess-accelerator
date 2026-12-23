# ASIC physical implementation and verification

Team 11 hardened the chess accelerator in OpenLane for the NEBULA VI ASIC.

## Physical constraints and results

| Check or metric | Result | Evidence |
| --- | --- | --- |
| Macro dimensions | 500 × 500 µm | Supplied GDSII top-level coordinate extent and archived OpenLane configuration |
| Logic area | 87,110 µm² | Team-reported |
| Logic cells | 8,317 | Team-reported |
| Flip-flops | 507 | Team-reported; matches archived sequential cell count |
| Final routing DRC errors | 0 | metrics.csv |
| Magic DRC errors | 0 | evidence/magic-drc.rpt |
| KLayout DRC errors | 0 | evidence/klayout-drc.json and metrics.csv |
| LVS errors | 0 | metrics.csv |
| Antenna violating nets / pins | 0 / 0 | metrics.csv |
| Chip-level RTL simulation | PASS | evidence/chip-rtl-simulation.webp |
| Layout delivery | GDSII | team_11.gds |

The total macro footprint is 250,000 µm². The 87,110 µm² number is the team-reported logic area. The archived OpenLane metrics separately report 43,523 total instances, 27,086 standard-cell instances, 132,612 µm² of standard-cell area, and 232,536 µm² of core area. These counts should not be conflated with the team-reported logic cell count and area; the original report for those two team-reported numbers was not supplied.

The routing metrics show DRC error counts of 181, 20, 8, 5, 5, and 0 in iterations 0–5, and 45, 30, 30, and 0 in iterations 6–9.

## GDSII artifact

- File: [team_11.gds](team_11.gds)
- Top structure: `team_11_Wrapper`
- GDS library: 124 structure definitions
- Database unit: 1 nm
- Top-level XY coordinate extent: 0 to 500 µm in both axes
- File size: 28,483,252 bytes
- SHA-256: `c082a7576b2dc5d5a97a36f0059e4c3213abbc3b890ca98f0cba5cf7c358eecc`

The GDS record structure, top structure and coordinates were inspected directly. The newly supplied GDSII is a different binary from the GDSII inside the original repository archive (SHA-256 after decompression: `bc5a9cfc89baa39457a9533757738cbba1a537390395949f456a79179bb2c247`). The archived reports document the original macro implementation; they do not independently establish that the supplied GDSII binary was checked in the same run. No new DRC or LVS run was performed.

## Static timing

The source OpenLane configuration specified a 25 ns clock period (40 MHz target).

| Metric | Reported value |
| --- | ---: |
| Nominal-corner setup worst slack | +4.7948 ns |
| Overall setup worst slack | −10.4078 ns |
| Overall hold worst slack | +0.1080 ns |
| Overall setup violation count | 908 |

The archived timing report demonstrates nominal-corner setup closure and positive overall hold margin but shows slow-corner setup violations. Full timing closure and fabricated-silicon operation are not established by the evidence.

## Source reports and evidence

- [Original OpenLane metrics](metrics.csv)
- [Original timing summary](timing-summary.rpt)
- [Original OpenLane configuration](evidence/openlane-config.json) (archived reference; full original paths and dependencies are outside this curated repository)
- [Magic DRC report](evidence/magic-drc.rpt)
- [KLayout DRC results](evidence/klayout-drc.json)
- [Antenna summary](evidence/antenna-summary.rpt)
- [Tape-out constraints and macro placement slide](evidence/tapeout-constraints.webp)
- [Integrated RTL simulation output](evidence/chip-rtl-simulation.webp)
