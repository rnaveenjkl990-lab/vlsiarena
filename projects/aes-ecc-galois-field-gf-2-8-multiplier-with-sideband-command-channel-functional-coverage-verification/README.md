# AES/ECC Galois-Field GF(2^8) Multiplier with Sideband Command Channel (Functional Coverage Verification)

Implement aes&#95;ecc&#95;gf256&#95;mult for an AES/ECC datapath: a 2-cycle iterative GF(2^8) multiplier/squarer (4 bits per cycle) with an error-reporting sideband command channel supporting concurrent cancellation and re

**Functional Coverage** · **Advanced** · **8/8 Verified** · **SystemVerilog**

## Control state machine

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> STAGE2 : cmd_valid && (cmd_op==0 || cmd_op==1)
    STAGE2 --> IDLE : !cmd_valid || cmd_op==2'b00 || cmd_op==2'b01
    STAGE2 --> IDLE : cmd_valid && ((cmd_op==2 && !restart_req) || cmd_op==3)
```

## Port interface

| Signal | Dir | Width | Timing | Description |
| --- | --- | --- | --- | --- |
| `clk` | input | 1 | clock | System clock (rising-edge active). |
| `rst_n` | input | 1 | synchronous | Synchronous active-low reset. |
| `cmd_valid` | input | 1 | synchronous | Sideband command valid strobe. |
| `cmd_op` | input | 2 | synchronous | Command opcode: 00=MUL, 01=SQR, 10=CANCEL, 11=ILLEGAL. |
| `restart_req` | input | 1 | synchronous | When 1 with CANCEL, immediately restarts MUL on (a&#95;in, b&#95;in). |
| `a_in` | input | 8 | synchronous | First 8-bit GF(2^8) operand. |
| `b_in` | input | 8 | synchronous | Second 8-bit GF(2^8) operand. |
| `prod_out` | output | 8 | registered | Registered 8-bit GF(2^8) product modulo 0x11B. |
| `out_valid` | output | 1 | registered | Registered 1-cycle valid pulse on 2-cycle completion. |
| `err_flag` | output | 1 | registered | Registered 1-cycle error flag on illegal cmd&#95;op=2'b11. |
| `busy` | output | 1 | registered | Registered busy status while second 4-bit GF stage is pending. |

## Functional rules

1. At posedge clk, rst&#95;n==0 clears all registers and outputs.
2. When idle, cmd&#95;valid with cmd&#95;op=00 (MUL) or 01 (SQR, b=a) computes first 4 GF bits and sets busy=1; next cycle finishes remaining 4 bits and asserts out&#95;valid=1.
3. cmd&#95;valid with cmd&#95;op=10 (CANCEL) aborts any in-flight multiply; if restart&#95;req==1, immediately launches new MUL on (a&#95;in, b&#95;in) with busy=1.
4. cmd&#95;valid with cmd&#95;op=11 (ILLEGAL) aborts active work, clears busy=0, and pulses err&#95;flag=1.
5. Close functional coverage for aes&#95;ecc&#95;gf256&#95;mult across operating modes, legal boundaries, and concurrent transaction cancellation and restart.

## Corner cases

1. Concurrent CANCEL (cmd&#95;op=2) and restart&#95;req=1 aborts the old product and starts the new multiply in the same cycle.
2. Illegal cmd&#95;op=3 overrides active computation, clears busy, and pulses err&#95;flag=1.

## Verification summary

8/8 recorded scenarios passed · Verilator.

| Scenario | Outcome |
| --- | --- |
| Correct DUT baseline | Pass |
| Coverage collector implemented | Pass |
| Required coverpoints implemented | Pass |
| Requirement-mapped bins implemented | Pass |
| Required crosses implemented | Pass |
| Transition/state coverage implemented | Pass |
| Coverage TODOs resolved | Pass |
| Coverage closure target | Pass |

## Repository contents

- [`rtl/aes_ecc_gf256_mult.sv`](rtl/aes_ecc_gf256_mult.sv) — RTL implementation
- [`tb/testbench.sv`](tb/testbench.sv) — Verification bench

## Lint locally

```sh
verilator --lint-only -Wall rtl/aes_ecc_gf256_mult.sv
```
