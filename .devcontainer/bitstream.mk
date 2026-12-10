# Incremental iCE40 bitstream build: synthesis -> place & route -> pack.
#
# Invoked from the %.bin rule in Makefile, which passes the file lists taken
# from the project's dependencies.mk:
#   BIN   = product to build (e.g. products/risc-v-delay.bin)
#   SV    = SystemVerilog sources
#   PCF   = pin constraints file
#   EXTRA = other inputs that affect synthesis (e.g. ROM images loaded with $readmemh)
#
# Each step only re-runs when its own inputs changed, so e.g. a .pcf-only edit
# skips yosys, and an unchanged design skips everything.

SHELL := bash
.ONESHELL:
.SHELLFLAGS := -eu -o pipefail -c
.DELETE_ON_ERROR:
MAKEFLAGS += --no-builtin-rules
.RECIPEPREFIX = >

THIS_MK := $(lastword $(MAKEFILE_LIST))

EXTRA ?=
BASE  := $(BIN:.bin=)
SYNTH := $(BASE).json
STATS := $(BASE).stats.json
ASC   := $(BASE).asc

$(BIN): $(ASC)
>     icepack $(ASC) $@

$(ASC): $(SYNTH) $(PCF)
>     nextpnr-ice40 --up5k --package sg48 --pcf $(PCF) --json $(SYNTH) --asc $@

# Re-synthesize if any source, extra input (ROM), or these build rules change
$(SYNTH): $(SV) $(EXTRA) $(THIS_MK)
>     yosys -p "read_verilog -sv $(SV) ; hierarchy -auto-top; synth_ice40 -spram -json $@; tee -q -o $(STATS) stat -json;"
