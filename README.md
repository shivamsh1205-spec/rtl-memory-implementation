# RTL Memory Implementation

A collection of memory-design projects implemented in Verilog HDL, beginning with synchronous RAM architectures and their functional verification using simulation.

## Project 1: Synchronous Simple Dual-Port RAM

### Overview

This project implements a **16 × 8-bit synchronous Simple Dual-Port RAM** using Verilog.

The memory has:
- 16 memory locations
- 8-bit data width
- 4-bit read address
- 4-bit write address
- One common clock
- Independent read and write enables

It supports simultaneous read and write operations through separate ports.

### Design Specifications

| Parameter | Description |
|---|---|
| Memory depth | 16 |
| Data width | 8 bits |
| Read address width | 4 bits |
| Write address width | 4 bits |
| Clock | Single, positive-edge triggered |
| Read operation | Synchronous |
| Write operation | Synchronous |
| Reset | Not implemented |

### Functional Behaviour

**1. Read Operation**

When `re = 1` and `we = 0`, the data stored at `rd_addr` is transferred to `rd_data` on the rising edge of the clock.

**2. Write Operation**

When `re = 0` and `we = 1`, the input data is written into the memory location specified by `wr_addr` on the rising edge of the clock.

**3. Simultaneous Read and Write**

When both enables are asserted, the RAM performs a read and a write operation during the same clock cycle.

- Different addresses: Read and write operations occur independently.
- Same address: The design follows **read-first behaviour**. The read output captures the old memory value while the new value is written into that location.

**4. Hold Operation**

When both enables are deasserted, the memory contents and read output remain unchanged.

### Verification

A Verilog testbench (`tb_ram.v`) was developed to verify the following:

- Write operations across all 16 memory locations.
- Readback verification of stored data.
- Simultaneous read and write operations.
- Same-address read/write collision.
- Verification of read-first behaviour.
- Output retention when read enable is disabled.

### Simulation

The design was simulated using Icarus Verilog.

Compile the design and testbench:

```bash
iverilog -o ram_test dual_port_ram.v tb_ram.v
```

Run the simulation:

```bash
vvp ram_test
```

View the generated waveform:

```bash
gtkwave ram.vcd
```

### Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Ubuntu 24.04 (WSL)

### Repository Structure

```text
rtl-memory-implementation/
│
├── dual_port_ram.v
├── tb_ram.v
└── README.md
```

### Future Work

- True Dual-Port RAM implementation.
- FIFO architecture and design.
- Asynchronous FIFO with clock-domain crossing.
- Synthesis and memory-inference analysis using Yosys.

---

**Note:** This project is a functional RTL implementation and simulation exercise. Hardware synthesis and physical implementation results are not yet included.
