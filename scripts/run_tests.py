#!/usr/bin/env python3
"""Run the standalone SystemVerilog testbenches with Verilator 5."""
import argparse
from pathlib import Path
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tests", nargs="*", help="Testbench stems (default: all)")
    args = parser.parse_args()
    verilator = shutil.which("verilator") or shutil.which("verilator-cli")
    if not verilator:
        parser.error("Verilator 5 is required (with a C++ compiler and make)")
    benches = sorted((ROOT / "tb").glob("*.sv"))
    if args.tests:
        unknown = set(args.tests) - {p.stem for p in benches}
        if unknown:
            parser.error("Unknown test(s): " + ", ".join(sorted(unknown)))
        benches = [p for p in benches if p.stem in args.tests]
    sources = sorted((ROOT / "rtl").glob("*.sv")) + sorted((ROOT / "fpga").glob("t11_*.sv"))
    passed = 0
    for bench in benches:
        top = re.search(r"^\s*module\s+(\w+)", bench.read_text(), re.M).group(1)
        out = ROOT / "build" / bench.stem
        out.mkdir(parents=True, exist_ok=True)
        cmd = [verilator, "--binary", "--timing", "--assert", "--trace",
               "-Wno-fatal", "-j", "2", "--top-module", top, "--Mdir", str(out),
               *map(str, sources), str(bench)]
        print(f"\n=== {bench.stem} ===", flush=True)
        try:
            with (out / "compile.log").open("w") as log:
                subprocess.run(cmd, cwd=ROOT, stdout=log, stderr=subprocess.STDOUT,
                               check=True, timeout=300)
            proc = subprocess.run([str(out / ("V" + top))], cwd=out,
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                  text=True, timeout=180)
            (out / "simulation.log").write_text(proc.stdout)
            # Original benches use either a success banner or a numeric summary.
            bad_summary = re.search(r"\b[1-9]\d*\s+(?:TESTS FAILED|failed\b)", proc.stdout, re.I)
            good_summary = re.search(r"ALL TESTS PASSED|\b[1-9]\d*\s+passed,\s*0\s+failed", proc.stdout, re.I)
            if proc.returncode or bad_summary or not good_summary or "FAIL:" in proc.stdout:
                print(f"FAIL (see {out / 'simulation.log'})")
            else:
                passed += 1
                print("PASS")
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired, OSError) as exc:
            print(f"FAIL: {exc}; logs in {out}")
    print(f"\n{passed}/{len(benches)} testbenches passed")
    return int(passed != len(benches))


if __name__ == "__main__":
    sys.exit(main())
