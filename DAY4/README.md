# RISC-V MYTH Workshop – Day 4

## Building a Simple RISC-V Processor Using TL-Verilog

This repository documents my Day 4 learning and implementation work from the **RISC-V MYTH (Microprocessor for You in Thirty Hours) Workshop** conducted using the Makerchip IDE.

The session focused on understanding the internal architecture of a RISC-V processor and implementing its basic functionality using TL-Verilog.

---

## 1. Objective

The objective of Day 4 was to understand how a RISC-V processor executes instructions through different stages:

- Instruction Fetch
- Instruction Decode
- Immediate Generation
- Register File Read
- ALU Execution
- Register File Write-Back
- Conditional Branching

## 2. Tools and Technologies

- TL-Verilog
- Makerchip IDE
- RISC-V Architecture
- Simulation and Waveform Analysis

## 3. RISC-V Processor Architecture

The major functional blocks of the processor include:

| Component | Function |
|---|---|
| Program Counter (PC) | Stores the address of the next instruction |
| Instruction Memory | Stores program instructions |
| Instruction Decoder | Decodes instructions |
| Register File | Stores register values |
| ALU | Performs arithmetic and logical operations |
| Branch Logic | Controls program flow |
| Data Memory | Stores and retrieves data |

### Processor Execution Flow

```text
Program Counter
      |
      v
Instruction Memory
      |
      v
Instruction Decode
      |
      v
Register File Read
      |
      v
      ALU
      |
      v
Register File Write-Back
```

## 4. RISC-V Instruction Formats

The six basic RISC-V instruction formats studied were:

1. R-Type – Register operations
2. I-Type – Immediate operations
3. S-Type – Store operations
4. B-Type – Conditional branch operations
5. U-Type – Upper immediate operations
6. J-Type – Jump operations

## 5. Implementation Details

### 5.1 Program Counter and Instruction Fetch

- Implemented Program Counter logic.
- Initialized PC during reset.
- Incremented PC by 4 bytes during sequential execution.
- Connected instruction memory read address.

### 5.2 Instruction Identification

Implemented instruction-type identification using opcode patterns.

Studied R-Type, I-Type, S-Type, B-Type, U-Type and J-Type instructions.

### 5.3 Immediate Generation

Implemented immediate extraction and reconstruction for different instruction formats.

Studied sign extension and immediate bit positions.

### 5.4 Instruction Field Extraction

Extracted the following instruction fields:

| Field | Bit Positions |
|---|---|
| opcode | [6:0] |
| rd | [11:7] |
| funct3 | [14:12] |
| rs1 | [19:15] |
| rs2 | [24:20] |
| funct7 | [31:25] |

### 5.5 Instruction Decoding

Studied instruction decoding using opcode, funct3 and funct7 fields.

Implemented decoding for arithmetic and conditional branch instructions.

### 5.6 Register File Read

- Connected source register addresses.
- Implemented register-file read enables.
- Observed source operand values.

### 5.7 ALU Operations

Studied and implemented:

- ADD – Register-register addition.
- ADDI – Register-immediate addition.

### 5.8 Register File Write-Back

Implemented destination register selection and write-back logic.

Also understood why register x0 is hardwired to zero.

### 5.9 Conditional Branching

Studied six conditional branch instructions:

| Instruction | Operation |
|---|---|
| BEQ | Branch if Equal |
| BNE | Branch if Not Equal |
| BLT | Branch if Less Than |
| BGE | Branch if Greater Than or Equal |
| BLTU | Branch if Less Than Unsigned |
| BGEU | Branch if Greater Than or Equal Unsigned |

Implemented branch decision logic and PC redirection.

## 6. Sum of 1 to 9 – Verification

The processor exercise used a program to calculate the sum of integers from 1 to 9.

Expected result:

```text
1 + 2 + 3 + 4 + 5 + 6 + 7 + 8 + 9 = 45
```

Decimal result: **45**

Hexadecimal result: **0x2D**

The final result is expected in register a0 (x10).

## 7. Makerchip Implementation Screenshots

### Screenshot 01 – Arithmetic Operations

![Arithmetic Operations](Screenshots/day4-01.jpeg)

### Screenshot 02 – Arithmetic Datapath and Waveform

![Arithmetic Datapath](Screenshots/day4-02.jpeg)

### Screenshot 03 – Multi-Stage Calculation

![Calculation](Screenshots/day4-03.jpeg)

### Screenshot 04 – Program Counter Implementation

![Program Counter](Screenshots/day4-04.jpeg)

### Screenshot 05 – RISC-V Processor Architecture

![Processor Architecture](Screenshots/day4-05.jpeg)

### Screenshot 06 – Instruction Fetch and Decode

![Instruction Decode](Screenshots/day4-06.jpeg)

### Screenshot 07 – Processor Diagram and Waveform

![Processor Diagram](Screenshots/day4-07.jpeg)

## 8. Key Learning Outcomes

- Understood the internal architecture of a RISC-V processor.
- Learned instruction fetch and decode operations.
- Understood different RISC-V instruction formats.
- Implemented immediate generation concepts.
- Studied register-file read and write operations.
- Explored ALU arithmetic operations.
- Understood conditional branching.
- Observed processor execution using Makerchip waveforms.
- Analyzed processor datapath visualization.

## 9. Repository Structure

```text
RISC-V-MYTH-Workshop-Day4/
│
├── README.md
│
└── Screenshots/
    ├── day4-01.jpeg
    ├── day4-02.jpeg
    ├── day4-03.jpeg
    ├── day4-04.jpeg
    ├── day4-05.jpeg
    ├── day4-06.jpeg
    ├── day4-07.jpeg
    └── ABOUT.md
```

## 10. Conclusion

Day 4 provided hands-on experience in understanding the fundamental building blocks of a RISC-V processor using TL-Verilog and Makerchip.

Through this implementation, I explored instruction fetching, decoding, register-file operations, ALU execution, write-back and conditional branching.

This session strengthened my understanding of processor architecture and established a foundation for learning more advanced RISC-V processor implementations.

---

**Workshop:** RISC-V MYTH Workshop  
**Day:** 04  
**HDL:** TL-Verilog  
**Platform:** Makerchip IDE
