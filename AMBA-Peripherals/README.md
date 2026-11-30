# AMBA Peripherals

A collection of three Verilog RTL peripherals implementing AMBA bus interfaces for SoC design. These projects extend memory-mapped peripheral design to APB, AHB-Lite and AXI4-Lite, demonstrating register access, bus timing and handshake-based transactions.

## Protocol Overview

| Protocol | Peripheral | Address / Data Bus | Core |
|---|---|---|---|
| APB | Adder | 32-bit / 32-bit | 8-bit operands, 9-bit sum |
| AHB-Lite | ALU | 32-bit / 32-bit | 4-bit operands and result |
| AXI4-Lite | ALU | 32-bit / 32-bit | 32-bit operands and result |

## Peripheral Designs

### 1. [AHB-ALU](./AHB-ALU/)

A 4-bit ALU supporting ADD, SUB, AND and OR operations through an AHB-Lite slave interface. Address and control signals are pipelined to support the address and data phases. `HREADYOUT` is always high and `HRESP` is always OKAY in this implementation.

**Simulation:** Demonstrates operand writes and result readback, with 5 + 3 producing `0x08`.

![AHB ALU simulation waveform](./AHB-ALU/ahb-alu.png)

### 2. [APB-ADDER](./APB-ADDER/)

An 8-bit combinational adder with a 9-bit sum, accessed through an APB slave interface. The design includes a read-only result register, a 32-bit scratchpad register and error signaling for invalid writes. `PREADY` is held high.

**Simulation:** Shows APB setup and access phases, writes of operands 5 and 3, and readback of the first operand. The expected sum is 8.

![APB adder simulation waveform](./APB-ADDER/apb-adder.png)

### 3. [AXI-ALU](./AXI-ALU/)

A 32-bit ALU supporting ADD, SUB, AND and OR operations through an AXI4-Lite-style slave interface. Write address and data are captured independently using VALID/READY handshakes, with read and write response handling.

**Simulation:** Demonstrates operand writes and result readback, with 10 + 5 producing `0x0000000F` (15).

![AXI ALU simulation waveform](./AXI-ALU/axi-alu.png)

## Register Map

| Offset | APB-ADDER | AHB-ALU / AXI-ALU |
|---|---|---|
| `0x00` | Operand A (R/W) | Operand A (R/W) |
| `0x04` | Operand B (R/W) | Operand B (R/W) |
| `0x08` | Sum (R/O) | Operation select (R/W) |
| `0x0C` | Scratchpad (R/W) | ALU result (R/O) |

ALU operation encoding: `00` ADD, `01` SUB, `10` AND, `11` OR.

## Key Concepts

- AMBA bus interfaces and memory-mapped register decoding
- APB setup and access phases
- AHB address and control pipelining
- AXI independent channels and VALID/READY handshakes
- RTL design and waveform-based functional evaluation

## Implementation Scope

These are educational RTL implementations, not certified AMBA-compliant IP cores. The AXI interface omits write strobes (`WSTRB`), the AHB design does not use `HSIZE` to qualify transfers, and the APB error logic is limited to writes. The supplied waveforms illustrate selected transactions rather than exhaustive protocol verification.
