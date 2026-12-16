
# APB-Controlled Low-Power Asynchronous FIFO

**Design | Functional Verification | Physical Design | Static Timing Analysis**

An end-to-end digital design project covering the development and verification of an APB-controlled asynchronous FIFO using SystemVerilog, followed by synthesis and physical design implementation using open-source EDA tools.

## System Architecture

<p align="center">
  <img src="docs/system_architecture.png" width="800">
</p>

## 1. Project Overview

The design supports independent write and read clock domains and uses Gray-coded pointers with clock-domain synchronizers for asynchronous FIFO operation.

## 2. Key Features

- Parameterized asynchronous FIFO architecture
- APB interface for FIFO control and data access
- Independent write and read clock domains
- Gray-coded read and write pointers
- Clock-domain crossing synchronizers
- FIFO status and control registers
- APB read request/acknowledgement handshake

## 3. Functional Verification

Verification was performed using Verilator.

Test coverage includes:

- FIFO write and read operations
- Full and empty conditions
- Overflow and underflow handling
- Pointer wrap-around
- Reset and randomized testing
- Different clock ratios
- APB register access and integration

**APB Integration Test: 27/27 checks passed.**

## 4. Physical Design

Implemented using the ASAP7 predictive PDK platform and an OpenROAD-based physical design flow.

Flow stages:
1. Logic synthesis
2. Placement
3. Clock Tree Synthesis (CTS)
4. Global routing
5. Detailed routing
6. Final design generation

### Final Results

| Metric | Result |
|---|---:|
| Final design area | 198 µm² |
| Placement utilization | 67% |
| Detailed-routing DRC violations | 0 |
| Logic Equivalence Check | Passed |
| Setup violations | 0 |
| Hold violations | 0 |

## 5. Tools & Technologies

- SystemVerilog
- Verilator
- Yosys
- OpenROAD
- ASAP7 Predictive PDK
- Static Timing Analysis

## 6. Project Structure

```text
.
├── README.md
├── rtl/
├── verification/
├── constraints/
├── physical_design/
│   └── final_results/
└── docs/
    ├── verification/
    └── physical_design/
```

## 7. Technical Notes

This project uses an open-source predictive technology platform for educational and portfolio purposes.

Timing constraints include project-level assumptions and are not equivalent to foundry-qualified sign-off constraints.

No silicon tape-out or production sign-off is claimed.

## 8. Project Evidence

### Functional Verification

**FIFO Core Simulation**

![FIFO Core Waveform](docs/verification/image003.png)

**APB Integration Verification**

![APB Integration Test](docs/verification/image019.png)

**CDC Clock Ratio Verification**

![CDC Clock Ratio Test](docs/verification/image011.png)

### Physical Design

**ASAP7 Standard Cell Placement**

![Placement](docs/physical_design/image025.png)

**Final Routed Layout**

![Final Routed Layout](docs/physical_design/image033.png)

## Author

**Jaah Lam**

GitHub: [jaah2004](https://github.com/jaah2004)
