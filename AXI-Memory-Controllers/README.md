# AXI Memory Controllers

A collection of Verilog RTL memory controllers using AXI4-Lite-style interfaces for SoC design. These exercises demonstrate memory-mapped read/write transactions, FSM-based control, synchronous memory access and byte-enabled writes.

## Design Overview

| Exercise | Controller | Memory Capacity | Data Width |
|---|---|---|---|
| 9 | [DRAM Controller](./DRAM-Controller/) | 32 KiB (8192 × 32 bits) | 32-bit |
| 10 | [SRAM Controller](./SRAM-Controller/) | 32 KiB (8192 × 32 bits) | 32-bit |

## Memory Controller Designs

### 1. [DRAM Controller — Exercise 9](./DRAM-Controller/)

An AXI4-Lite-style controller interfacing with a single-bank behavioral DRAM memory array. The design uses independent write address and data buffering, byte write strobes, a dedicated read capture state and address range/alignment checks.

**Simulation:** Demonstrates full-word writes, readback and partial byte writes. Writing `0xAABBCCDD` with `WSTRB = 0011` updates the original `0x12345678` to `0x1234CCDD`.

![DRAM controller simulation waveform](./DRAM-Controller/dram-controller.png)

### 2. [SRAM Controller — Exercise 10](./SRAM-Controller/)

An AXI4-Lite-style controller interfacing with a separate synchronous SRAM memory module. The design includes independent write channel buffering, byte-enabled writes, FSM-based memory access and read/write response handling.

**Simulation:** Shows writes and successful readback of `0x12345678` and `0xDEADBEEF`, followed by a partial byte update producing `0x1234CCDD`.

![SRAM controller simulation waveform](./SRAM-Controller/sram-controller.png)

## Memory Interface

| Parameter | Specification |
|---|---|
| AXI address width | 32-bit |
| Memory word address | 13-bit |
| Data width | 32-bit |
| Write strobe | 4-bit (`WSTRB`) |
| Intended byte address range | `0x00000000`–`0x00007FFF` |
| Aligned word addresses | `0x00000000`–`0x00007FFC` |

## Simulation Results

The supplied waveforms show the following readback values for both controllers:

| Operation | Address | Write Data | WSTRB | Readback |
|---|---|---|---|---|
| Full-word write and read | `0x00` | `0x12345678` | `1111` | `0x12345678` |
| Full-word write and read | `0x04` | `0xDEADBEEF` | `1111` | `0xDEADBEEF` |
| Partial write and read | `0x00` | `0xAABBCCDD` | `0011` | `0x1234CCDD` |

## Key Concepts

- AXI VALID/READY handshakes and independent write channels
- FSM-based memory control and synchronous read latency
- Byte-to-word address conversion and byte-enabled writes
- Read/write response handling and waveform-based functional evaluation

## Implementation Scope

These are educational RTL implementations. The DRAM array is a behavioral model and does not implement refresh, row activation, precharge or physical DRAM timing. The SRAM controller uses address slicing without full range/alignment validation. The supplied waveforms demonstrate selected transactions, not exhaustive AXI protocol compliance.
