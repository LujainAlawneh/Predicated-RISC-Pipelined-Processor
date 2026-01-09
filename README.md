# Predicated RISC Pipelined Processor

This project implements a 32-bit predicated RISC processor using Verilog as part of the **Computer Architecture (ENCS4370)** course. The processor is designed following a classic **5-stage pipelined architecture** (Instruction Fetch, Instruction Decode, Execute, Memory Access, and Write Back), with full support for predicated execution. Each instruction is conditionally executed based on the value of a predicate register, allowing efficient control flow without excessive branching. The design emphasizes modularity, clear separation between pipeline stages, and correct handling of data and control hazards through forwarding and stalling mechanisms. The processor functionality is verified through simulation using a custom RTL testbench and multiple test programs.

---

## Project Contents

- **SrcCode/**  
  Contains the complete Verilog implementation and verification environment of the processor:
  
  - **CPU.v**  
    Top-level processor module integrating all pipeline stages, control logic, and pipeline buffers.
  
  - **tb_cpu.v**  
    RTL testbench used to simulate and verify the processor functionality through waveform analysis.
  
  - **InstFile.dat**  
    Instruction memory initialization file containing binary test programs executed by the processor.
  
  - **IF/**  
    Instruction Fetch stage modules, including the Program Counter (PC), instruction memory, and IF/ID pipeline buffer.
  
  - **ID/**  
    Instruction Decode stage modules, including:
    - Control Unit  
    - Register File  
    - Immediate generation logic  
    - Hazard detection and forwarding units  
    - ID/EX pipeline buffer
  
  - **EX_MEM_WB/**  
    Execute, Memory Access, and Write Back stage modules, including:
    - ALU and execution logic  
    - Data memory access  
    - Write-back selection logic  
    - Pipeline buffers (EX/MEM and MEM/WB)

- **DataPath.pdf**  
  Datapath diagram illustrating the processor microarchitecture, pipeline stages, and data flow.

- **Report.pdf**  
  Detailed project report including datapath and control path descriptions, control signals, instruction set explanation, test programs, and simulation results.

---

## Processor Features

- 32-bit instruction and word size  
- 32 general-purpose registers  
- Predicated execution support  
- R-Type, I-Type, and J-Type instructions  
- Separate instruction and data memories  
- Pipeline hazard handling using forwarding and stalling mechanisms  

---

## Verification

The processor was verified using a custom RTL testbench that executes multiple test programs stored in the instruction memory. Simulation waveforms were analyzed to ensure correct instruction execution, proper pipeline behavior, and correct handling of hazards and control flow changes.
