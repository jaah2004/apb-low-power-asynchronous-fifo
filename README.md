\# APB-Controlled Low-Power Asynchronous FIFO



\*\*Design | Functional Verification | Physical Design | Static Timing Analysis\*\*



\## Overview



This project focuses on the design and verification of an APB-controlled asynchronous FIFO using SystemVerilog, followed by synthesis and physical design implementation using open-source EDA tools.



The design supports independent write and read clock domains and uses Gray-coded pointers with clock-domain synchronizers for asynchronous FIFO operation.



\## Key Features



\- Parameterized asynchronous FIFO architecture

\- APB interface for FIFO control and data access

\- Independent write and read clock domains

\- Gray-coded read and write pointers

\- Clock-domain crossing synchronizers

\- FIFO status and control registers

\- APB read request/acknowledgement handshake



\## Verification



Functional verification was performed using Verilator.



The verification covered:



\- FIFO write and read operations

\- Full and empty conditions

\- Overflow and underflow handling

\- Pointer wrap-around

\- Reset and randomized testing

\- Different clock ratios

\- APB integration and register access



\*\*APB Integration Test: 27/27 checks passed.\*\*



\## Physical Design



The design was implemented using the ASAP7 predictive PDK platform and an OpenROAD-based physical design flow.



The flow included:



\- Logic synthesis

\- Placement

\- Clock Tree Synthesis (CTS)

\- Global routing

\- Detailed routing

\- Final design generation



\### Final Results



| Metric | Result |

|---|---:|

| Final design area | 198 µm² |

| Placement utilization | 67% |

| Detailed-routing DRC violations | 0 |

| Logic Equivalence Check | Passed |

| Final setup violations | 0 |

| Final hold violations | 0 |



\## Tools \& Technologies



\- SystemVerilog

\- Verilator

\- Yosys

\- OpenROAD

\- ASAP7 Predictive PDK

\- Static Timing Analysis



\## Project Structure



```text

.

├── rtl/

├── verification/

├── constraints/

├── physical\_design/

│   └── final\_results/

└── docs/

&#x20;   ├── verification/

&#x20;   └── physical\_design/

```



\## Notes



This project uses an open-source predictive technology platform for educational and portfolio purposes. Timing constraints include project-level assumptions and are not equivalent to foundry-qualified sign-off constraints.



No silicon tape-out or production sign-off is claimed.



\## Author



\*\*Jaah Lam\*\*



GitHub: https://github.com/jaah2004



