# Memory-Mapped Peripherals

A collection of five Verilog RTL peripherals implementing a simple memory-mapped register interface for SoC design. These projects demonstrate address decoding, synchronous read/write transactions, peripheral control and simulation-based functional verification.

## Common Interface

| Signal | Width | Description |
|---|---:|---|
| `clk` | 1 | System clock |
| `rst` | 1 | Active-high reset |
| `sel` | 1 | Peripheral select |
| `wen` / `wren` | 1 | Write enable (0 for read) |
| `addr` | 20 | Register address |
| `wr_data` | 32 | Write data |
| `rd_data` | 32 | Read data |

## Peripheral Designs

### 1. [ALU Peripheral](./ALU-Peripheral/)

An 8-bit ALU supporting 16 arithmetic and logical operations, selected through a 4-bit command, with a 16-bit result. Operands are mapped to `0x00` and `0x04`, command to `0x08`, and result to `0x0C`.

**Simulation:** Demonstrates command-based operations, including multiplication of 10 and 5, producing `0x32` (50).

![ALU simulation waveform](./ALU-Peripheral/alu_ip.png)

### 2. [Adder Peripheral](./Adder-Peripheral/)

An 8-bit combinational adder with a 9-bit result to accommodate carry-out. Operands are mapped to `0x00` and `0x04`, and the sum to `0x08`.

**Simulation:** 1 + 255 = 256 and 1 + 16 = 17.

![Adder simulation waveform](./Adder-Peripheral/adder_ip.png)

### 3. [Counter Peripheral](./Counter-Peripheral/)

A 4-bit up-counter with register-controlled enable and rollover from 15 to 0. The enable bit is mapped to `0x00` and the count output to `0x04`.

**Simulation:** Demonstrates counting, disabling and re-enabling the counter.

![Counter simulation waveform](./Counter-Peripheral/counter_ip.png)

### 4. [RAM Peripheral](./RAM-Peripheral/)

A 256 × 32-bit RAM (1 KiB) with synchronous read/write access through memory-mapped control, address and data registers.

**Simulation:** Writes `0xDEADBEEF` to memory address `0x0A` and reads it back through register `0x10`.

![RAM simulation waveform](./RAM-Peripheral/memory_ip.png)

### 5. [Register Peripheral](./Register-Peripheral/)

Four 32-bit read/write registers mapped to `0x00`, `0x04`, `0x08` and `0x0C`, demonstrating basic address decoding and register access.

**Simulation:** Writes and reads back `0xAAAA1111`, `0xBBBB2222`, `0xCCCC3333` and `0xDDDD4444`.

![Register simulation waveform](./Register-Peripheral/reg_rd_wr.png)

## Key Concepts

- Memory-mapped I/O and register address decoding
- RTL design and modular IP implementation
- Clocked read/write interfaces and reset logic
- Simulation-based functional verification

These designs use a custom register interface and serve as a foundation for AMBA-based peripheral development.
