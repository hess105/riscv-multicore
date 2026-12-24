# RISC-V Multicore Processor

A dual-core, 5-stage pipelined RV32 processor with coherent L1 caches, written in SystemVerilog.

This processor was built over a semester in ECE 437 at Purdue. We started with a single-cycle core, pipelined it, added instruction and data caches, and then connected two cores with a coherent memory system.

## Features

- 5-stage pipeline (fetch, decode, execute, memory, write-back)
- Data forwarding and load-use hazard detection
- Predict-not-taken branches
- Private instruction and data caches for each core
- MSI snooping cache coherence
- `lr.w` / `sc.w` atomics for synchronization between cores

## Caches and Coherence

- **Instruction cache:** 64 B, direct-mapped, 16 one-word blocks
- **Data cache:** 128 B, 2-way set associative, 8 sets, two-word blocks, write-back, LRU

The memory controller is a snooping bus that runs one transaction at a time, taking turns between the cores. On a miss it snoops the other core's data cache; a modified block is sent to the requester and written back to RAM. A write to a shared block first invalidates the other copy. Cache hits complete in one cycle. The `lr.w` reservation covers a whole 8-byte block.

## Supported Instructions

- Arithmetic and logic: `add` `sub` `and` `or` `xor` `sll` `srl` `sra` `slt` `sltu` and their immediate forms
- Memory: `lw` `sw`
- Branches and jumps: `beq` `bne` `blt` `bge` `bltu` `bgeu` `jal` `jalr`
- Other: `lui` `auipc` `lr.w` `sc.w` and a custom `halt`

## Test Programs

The `asmFiles/` folder has tests for individual instructions, pipeline hazards, coherence and atomics. The two larger ones are:

- `dual.mergesort.asm` - merge sort split across both cores
- `par.asm` - one core produces CRC32 values onto a shared stack while the other consumes them, using a lock built from `lr.w` / `sc.w`

## Running the Tests

With [Verilator](https://verilator.org) and Python 3:

```bash
python3 testbench/run_tests.py
```

```bash
python3 testbench/run_tests.py --fuzz 1000
```

The first runs every program in `asmFiles/` and compares final RAM against a reference instruction model. The second does the same with random single- and dual-core programs.

## Project Structure

```
source/      processor, caches and memory controller
include/     interfaces and shared types
testbench/   SystemVerilog testbenches
asmFiles/    assembly test programs
scripts/     waveform scripts
```

The top level of the dual-core design is `source/multicore.sv`.

## Authors

- Jeffrey Hess ([@hess105](https://github.com/hess105))
- Grayson Dufilho

Parts of the framework (RAM model, system wrapper, types package and some file skeletons) were provided by the course.
