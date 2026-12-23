PYTHON ?= python3
VERILATOR ?= verilator
RTL := $(sort $(wildcard rtl/*.sv))
FPGA := $(sort $(wildcard fpga/*.sv))

.PHONY: test test-core lint clean
test:
	$(PYTHON) scripts/run_tests.py

test-core:
	$(PYTHON) scripts/run_tests.py position_update_tb move_selection_tb

lint:
	$(VERILATOR) --lint-only --timing -Wno-fatal --top-module ice40hx8k $(RTL) $(FPGA)

clean:
	rm -rf build
