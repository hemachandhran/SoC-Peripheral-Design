# SoC Peripheral Design

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue)
![AMBA](https://img.shields.io/badge/AMBA-APB%20%7C%20AHB%20%7C%20AXI-orange)
![Projects](https://img.shields.io/badge/Projects-10-green)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

A collection of Verilog RTL designs and functional simulations focused on System-on-Chip (SoC) peripherals, AMBA bus interfaces and memory controllers.

The projects progress from basic memory-mapped peripherals to AMBA-integrated IP blocks and AXI4-Lite-style memory controllers.

## Project Overview

### 1. [Memory-Mapped Peripherals](./Memory-Mapped-Peripherals/)

Fundamental peripheral designs using address decoding, register mapping and read/write control.

| Project | Description |
| --- | --- |
| [ALU](./Memory-Mapped-Peripherals/ALU-Peripheral/) | Arithmetic and logical operations |
| [Adder](./Memory-Mapped-Peripherals/Adder-Peripheral/) | Register-based arithmetic addition |
| [Counter](./Memory-Mapped-Peripherals/Counter-Peripheral/) | Register-controlled counter |
| [RAM](./Memory-Mapped-Peripherals/RAM-Peripheral/) | Memory-mapped RAM access |
| [Register](./Memory-Mapped-Peripherals/Register-Peripheral/) | Addressable read/write registers |

### 2. [AMBA Peripherals](./AMBA-Peripherals/)

Integration of arithmetic IP blocks with AMBA bus interfaces, exploring protocol timing and transaction handling.

| Project | Description |
| --- | --- |
| [APB-ADDER](./AMBA-Peripherals/APB-ADDER/) | Adder with an APB slave interface |
| [AHB-ALU](./AMBA-Peripherals/AHB-ALU/) | ALU with an AHB-Lite-style slave interface |
| [AXI-ALU](./AMBA-Peripherals/AXI-ALU/) | ALU with an AXI4-Lite-style slave interface |

### 3. [AXI Memory Controllers](./AXI-Memory-Controllers/)

FSM-based memory controllers featuring 32-bit data transfers, byte-enabled writes and AXI4-Lite-style handshakes.

| Project | Description |
| --- | --- |
| [DRAM Controller](./AXI-Memory-Controllers/DRAM-Controller/) | Controller for a 32 KiB behavioral memory model |
| [SRAM Controller](./AXI-Memory-Controllers/SRAM-Controller/) | Controller for a 32 KiB SRAM model |

## Technical Focus

- Verilog RTL design and finite state machines (FSMs)
- Memory mapping and address decoding
- AMBA APB, AHB-Lite and AXI4-Lite interfaces
- Bus handshakes and transaction timing
- Memory read/write operations and byte strobes
- Testbench-based functional simulation and waveform analysis

## Simulation and Documentation

Refer to the README in each project category for design specifications, register maps and simulation waveforms.

These projects are educational RTL implementations. The simulations demonstrate selected functional scenarios rather than exhaustive protocol compliance. The DRAM design uses a behavioral memory model without physical DRAM refresh or timing control.

## License

This repository is licensed under the [MIT License](./LICENSE).
