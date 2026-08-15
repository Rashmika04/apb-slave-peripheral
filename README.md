# APB Slave Peripheral

A synthesizable RTL implementation of an **AMBA APB-style slave peripheral** with memory-mapped control and data registers, APB setup/access phase handling, read/write operations, ready signaling, and self-checking verification.

The design was implemented in Verilog and verified using **Icarus Verilog** with waveform analysis in **GTKWave**.

---

## Overview

The Advanced Peripheral Bus (APB) is a low-complexity synchronous bus commonly used for connecting low-bandwidth peripherals to a processor or system interconnect.

This project implements a single-cycle APB slave peripheral with a small memory-mapped register interface.

The peripheral accepts APB read and write transfers and provides register-based access to control, transmit data, receive data, and status information.

---

## Architecture

```text
                         APB MASTER
                              |
                              |
          +-------------------+-------------------+
          |                   |                   |
        PADDR               PWDATA              PWRITE
          |                   |                   |
          +-------------------+-------------------+
                              |
                              v
                    +-------------------+
                    |    APB SLAVE      |
                    |                   |
                    |  Setup / Access   |
                    |     Control       |
                    +---------+---------+
                              |
                    +---------+---------+
                    |                   |
                    v                   v
              Address Decode       Read / Write
                    |                   |
                    +---------+---------+
                              |
              +---------------+---------------+
              |               |               |
              v               v               v
         CONTROL          TX_DATA          RX_DATA
         REGISTER         REGISTER         REGISTER
              |                               |
              +---------------+---------------+
                              |
                              v
                        STATUS REGISTER

                    PREADY = 1
                    PSLVERR = 0
```

---

## APB Transfer Phases

The design follows the standard two-phase APB transfer structure.

### Setup Phase

During the setup phase:

```text
PSEL    = 1
PENABLE = 0
```

The master places the address and control information on the bus.

### Access Phase

During the access phase:

```text
PSEL    = 1
PENABLE = 1
```

The slave performs the requested read or write operation.

This design is a single-cycle peripheral and therefore asserts:

```text
PREADY = 1
```

during the transfer.

---

## Register Map

The peripheral provides four memory-mapped registers.

| Address | Register | Description |
|---|---|---|
| `0x00` | CONTROL | Peripheral control register |
| `0x04` | TX_DATA | Transmit data register |
| `0x08` | RX_DATA | Receive data register |
| `0x0C` | STATUS | Peripheral status register |

### CONTROL — `0x00`

```text
Bit 0 : Control enable
Bits 31:1 : Reserved
```

### TX_DATA — `0x04`

```text
Bits 31:0 : Transmit data
```

### RX_DATA — `0x08`

```text
Bits 31:0 : Receive data
```

### STATUS — `0x0C`

```text
Bit 0 : Status flag
Bits 31:1 : Reserved
```

---

## APB Interface

| Signal | Direction | Description |
|---|---|---|
| `PCLK` | Input | APB clock |
| `PRESETn` | Input | Active-low reset |
| `PSEL` | Input | Peripheral select |
| `PENABLE` | Input | APB access-phase indicator |
| `PWRITE` | Input | Read/write control |
| `PADDR[31:0]` | Input | APB address |
| `PWDATA[31:0]` | Input | Write data |
| `PRDATA[31:0]` | Output | Read data |
| `PREADY` | Output | Transfer completion |
| `PSLVERR` | Output | APB error indication |

---

## Key Features

- APB-style synchronous slave interface
- Setup and access phase handling
- 32-bit address bus
- 32-bit write data bus
- 32-bit read data bus
- Memory-mapped register interface
- Four programmable registers
- Read and write transaction support
- Single-cycle transfer completion
- `PREADY` generation
- `PSLVERR` handling
- Synchronous register updates
- Active-low reset
- Synthesizable RTL
- Self-checking testbench
- GTKWave waveform verification

---

# RTL Implementation

The main RTL module is:

```text
rtl/apb_slave.v
```

The implementation contains:

1. APB access detection
2. Address decoding
3. Register write logic
4. Register read logic
5. `PREADY` generation
6. `PSLVERR` generation
7. Reset handling

---

## APB Access Detection

An APB transfer reaches the access phase when:

```text
PSEL = 1
PENABLE = 1
```

The design therefore uses:

```verilog
apb_access = PSEL && PENABLE;
```

Writes are performed when:

```text
apb_access = 1
PWRITE     = 1
```

Reads are performed when:

```text
apb_access = 1
PWRITE     = 0
```

---

## Write Path

The write path can be represented as:

```text
             PADDR
               |
               v
       +---------------+
       | Address Decode|
       +-------+-------+
               |
        +------+------+------+
        |      |      |      |
        v      v      v      v
      CTRL   TX_DATA RX_DATA STATUS
        |      |      |      |
        +------+------+------+
               |
               v
          Register Write
```

A write occurs only during the APB access phase.

---

## Read Path

The read path is combinational:

```text
             PADDR
               |
               v
       +---------------+
       | Address Decode|
       +-------+-------+
               |
        +------+------+------+
        |      |      |      |
        v      v      v      v
      CTRL   TX_DATA RX_DATA STATUS
        |      |      |      |
        +------+------+------+
               |
               v
            PRDATA
```

Undefined addresses return:

```text
32'h00000000
```

---

# Verification

The APB slave was verified using a dedicated self-checking testbench.

Verification tools:

- **Icarus Verilog**
- **GTKWave**

The testbench generates APB setup and access phases and verifies both register writes and register reads.

---

## Verification Tests

### Test 1 — CONTROL Register

Write:

```text
Address = 0x00
Data    = 0x00000001
```

Then read the register back.

Expected:

```text
0x00000001
```

Result:

```text
PASS: CONTROL register = 0x00000001
```

---

### Test 2 — TX_DATA Register

Write:

```text
Address = 0x04
Data    = 0xA5A5A5A5
```

Then read the register back.

Expected:

```text
0xA5A5A5A5
```

Result:

```text
PASS: TX_DATA register = 0xa5a5a5a5
```

---

### Test 3 — RX_DATA Register

Write:

```text
Address = 0x08
Data    = 0x12345678
```

Then read the register back.

Expected:

```text
0x12345678
```

Result:

```text
PASS: RX_DATA register = 0x12345678
```

---

### Test 4 — STATUS Register

Write:

```text
Address = 0x0C
Data    = 0x00000001
```

Then read the register back.

Expected:

```text
0x00000001
```

Result:

```text
PASS: STATUS register = 0x00000001
```

---

### Test 5 — PREADY

The slave is designed as a single-cycle peripheral.

Expected:

```text
PREADY = 1
```

Result:

```text
PASS: PREADY asserted
```

---

### Test 6 — PSLVERR

The implemented register accesses do not generate an APB error.

Expected:

```text
PSLVERR = 0
```

Result:

```text
PASS: PSLVERR inactive
```

---

# Simulation Result

The complete simulation produced:

```text
----------------------------------------
APB SLAVE TEST
----------------------------------------
PASS: CONTROL register = 0x00000001
PASS: TX_DATA register = 0xa5a5a5a5
PASS: RX_DATA register = 0x12345678
PASS: STATUS register = 0x00000001
PASS: PREADY asserted
PASS: PSLVERR inactive
----------------------------------------
APB SLAVE TEST COMPLETE
----------------------------------------
```

All implemented verification checks passed.

---

# Waveform Verification

The APB transactions were analyzed using GTKWave.

![APB Slave Waveform](docs/apb_waveform.png)

The waveform demonstrates:

- APB clock operation
- Reset release
- Address changes
- Write data
- Read data
- `PSEL`
- `PENABLE`
- `PWRITE`
- `PREADY`
- `PSLVERR`

The address bus visibly accesses:

```text
0x00
0x04
0x08
0x0C
```

corresponding to the four implemented registers.

---

# Simulation

## Requirements

- Icarus Verilog
- GTKWave
- VS Code or another Verilog/SystemVerilog editor

---

## Compile

From the project root:

```bash
iverilog -g2012 -o apb_slave_tb rtl/apb_slave.v tb/apb_slave_tb.v
```

---

## Run

```bash
vvp apb_slave_tb
```

Expected result:

```text
PASS: CONTROL register = 0x00000001
PASS: TX_DATA register = 0xa5a5a5a5
PASS: RX_DATA register = 0x12345678
PASS: STATUS register = 0x00000001
PASS: PREADY asserted
PASS: PSLVERR inactive
```

---

## View Waveform

After simulation:

```bash
gtkwave apb_slave.vcd
```

---

# Verification Flow

```text
             RTL Design
                 |
                 v
          APB Slave Module
                 |
                 v
        Self-Checking Testbench
                 |
                 v
           Icarus Verilog
                 |
                 v
          PASS / FAIL Checks
                 |
                 v
             VCD File
                 |
                 v
             GTKWave
```

---

# Design Concepts Demonstrated

This project demonstrates practical RTL and SoC-interface concepts including:

- AMBA APB protocol
- APB setup/access phases
- Memory-mapped peripherals
- Address decoding
- Register interfaces
- Synchronous sequential logic
- Combinational read logic
- Bus read/write transactions
- Ready signaling
- Error signaling
- Reset handling
- Self-checking verification
- Simulation debugging
- Waveform analysis
- Synthesizable RTL design

---

# Project Structure

```text
apb-slave-peripheral/
│
├── rtl/
│   └── apb_slave.v
│
├── tb/
│   └── apb_slave_tb.v
│
├── docs/
│   └── apb_waveform.png
│
├── .gitignore
│
└── README.md
```

---

# Future Improvements

Potential extensions include:

- APB4 support
- Byte-enable support using `PSTRB`
- Configurable wait states
- Multiple peripheral instances
- Interrupt generation
- FIFO-backed TX/RX registers
- SPI peripheral integration
- UART peripheral integration
- APB-to-AHB bridge
- APB-to-Wishbone bridge
- SystemVerilog assertions
- Functional coverage
- Formal verification
- Integration with a RISC-V processor

---

# Tools

| Tool | Purpose |
|---|---|
| Verilog/SystemVerilog | RTL implementation |
| Icarus Verilog | RTL simulation |
| GTKWave | Waveform analysis |
| VS Code | RTL development |
| Git | Version control |

---

# Project Status

**Completed and functionally verified.**

The APB slave successfully performs memory-mapped register read/write transactions and demonstrates correct APB control signaling.

Final verification status:

```text
CONTROL Register     PASS
TX_DATA Register     PASS
RX_DATA Register     PASS
STATUS Register      PASS
PREADY               PASS
PSLVERR              PASS
Waveform             VERIFIED
```

This project forms the bus-interface layer for future SoC-oriented designs and can be extended into an APB-connected UART, SPI, or other programmable peripheral.

