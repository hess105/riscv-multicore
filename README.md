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

The memory controller arbitrates between the two cores. On a read miss it snoops the other core's data cache, and a modified line is written back to RAM before the read is served. A write invalidates the other core's copy.

## Supported Instructions

- Arithmetic and logic: `add` `sub` `and` `or` `xor` `sll` `srl` `sra` `slt` `sltu` and their immediate forms
- Memory: `lw` `sw`
- Branches and jumps: `beq` `bne` `blt` `bge` `bltu` `bgeu` `jal` `jalr`
- Other: `lui` `auipc` `lr.w` `sc.w` and a custom `halt`

## Test Programs

The `asmFiles/` folder has tests for individual instructions, pipeline hazards, coherence and atomics. The two larger ones are:

- `dual.mergesort.asm` - merge sort split across both cores
- `par.asm` - one core produces CRC32 values onto a shared stack while the other consumes them, using a lock built from `lr.w` / `sc.w`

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
