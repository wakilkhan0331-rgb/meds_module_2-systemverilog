# Section 12: Integration Task — Synchronous FIFO Controller

## Overview

This section implements a parameterized synchronous FIFO (First-In-First-Out) controller using SystemVerilog.

The design combines:
- Read and write pointer counters.
- FIFO memory storage.
- Combinational logic for full and empty detection.
- Read and write control signals.
- Self-checking testbenches for functional verification.

Two tasks are included:

1. **Task 17:** Synchronous FIFO Controller.
2. **Task 18:** Extension — Almost-Full and Almost-Empty Flags.

Default configuration:

| Parameter | Value | Description |
|---|---:|---|
| `ADDR_WIDTH` | 3 | Address pointer width |
| `DATA_WIDTH` | 8 | FIFO data width |
| FIFO Depth | 8 | Number of storage locations |
| FIFO Capacity | 64 bits | 8 × 8 bits |

---

# Task 17: Synchronous FIFO Controller

## 1. Objective

Design and implement a parameterized synchronous FIFO controller with an active-low asynchronous reset.

The FIFO stores data and retrieves it in First-In-First-Out order. The first data written into the FIFO must be the first data read from it.

The design supports:
- Normal write and read operations.
- Full and empty detection.
- Simultaneous read and write operations.
- Overflow and underflow protection.
- Parameterized address and data widths.

## 2. Schematic Diagram

The following block diagram illustrates the overall architecture of the FIFO controller, including the memory, read pointer, write pointer, control logic, and status outputs.

![FIFO Controller Block Diagram](Task_17/figures/fifo_controller_block_diagram.PNG)

## 3. Design Explanation

### 3.1 FIFO Memory

The FIFO memory stores the input data.

For the default configuration:

- Data width = 8 bits.
- Depth = 8 locations.
- Total storage capacity = 64 bits.

The write pointer selects the memory location where new data is stored, while the read pointer selects the location from which data is retrieved.

### 3.2 Read and Write Pointers

The FIFO uses two independent pointers:

- **Write Pointer (`wr_ptr`):** Points to the next memory location where data will be written.
- **Read Pointer (`rd_ptr`):** Points to the next memory location from which data will be read.

Both pointers are extended by one extra bit to distinguish between full and empty conditions when their lower address bits are equal.

The pointers advance only when their corresponding operations are accepted.

### 3.3 Full and Empty Detection

The FIFO is empty when the read and write pointers are equal:

`empty = (wr_ptr == rd_ptr)`

The FIFO is full when the lower pointer bits are equal but the extra wrap bits are different:

`full = (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) && (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0])`

The occupancy count is calculated using:

`count = wr_ptr - rd_ptr`

### 3.4 Read and Write Control

The write operation is accepted when:

`wr_fire = wr_en && wr_ready`

The read operation is accepted when:

`rd_fire = rd_en && rd_valid`

The control signals are:

- `wr_ready = !full`
- `rd_valid = !empty`

Therefore, writing is blocked when the FIFO is full, and reading is blocked when it is empty.

### 3.5 Simultaneous Read and Write

The FIFO supports simultaneous read and write operations.

When the FIFO is neither full nor empty, both operations can be accepted during the same clock cycle. The occupancy count remains unchanged.

At full occupancy, a read can be accepted while a new write is blocked. At empty occupancy, a write can be accepted while a read is blocked.

### 3.6 Reset Behaviour

The FIFO uses an asynchronous active-low reset (`rst_n`).

When reset is asserted:
- The read pointer becomes zero.
- The write pointer becomes zero.
- The FIFO becomes empty.
- The occupancy count becomes zero.

The memory array is not reset. Resetting the pointers makes the FIFO logically empty, so previous memory contents are treated as invalid.

## 4. Terminal Output

The following screenshots show the simulation results produced by the self-checking testbench.

### Terminal Output — Part 1

![FIFO Controller Terminal Output](Task_17/figures/terminal_output_of_fifo_controller.PNG)

### Terminal Output — Part 2

![FIFO Controller Remaining Terminal Output](Task_17/figures/remaining_terminal_output_of_fifo_controller.PNG)

## 5. Waveform

The waveform is used to observe the FIFO's sequential behaviour and verify the timing relationship between clock, reset, read/write requests, pointers, and status signals.

![FIFO Controller Waveform](Task_17/figures/waveform_of_fifo_controller.PNG)

Important signals to observe:

- `clk` and `rst_n`
- `wr_en` and `wr_data`
- `wr_ready`
- `rd_en` and `rd_data`
- `rd_valid`
- `count`
- `full` and `empty`
- Internal read and write pointers

## 6. Testbench Verification

A self-checking testbench verifies the FIFO functionality using a reference queue.

The following conditions are tested:

| Test | Expected Behaviour |
|---|---|
| Reset | FIFO becomes empty and count becomes zero |
| Normal write | Data is stored correctly |
| Normal read | Data is retrieved in FIFO order |
| Full condition | `full` becomes 1 |
| Empty condition | `empty` becomes 1 |
| Simultaneous read/write | Both operations are accepted when permitted |
| Overflow | Additional write is rejected when full |
| Underflow | Read is rejected when empty |
| Data integrity | Retrieved data matches the written data |

The reference queue checks that the FIFO maintains the correct order of data and does not corrupt stored values.

## 7. Result

The FIFO controller design implements the required read/write operations, pointer management, full/empty detection, and reset behaviour.

The self-checking testbench verifies normal operation, boundary conditions, simultaneous transactions, and overflow/underflow protection.

---

# Task 18: Extension — Almost-Full and Almost-Empty Flags

## 1. Objective

Extend the Task 17 FIFO controller by adding two additional status outputs:

- `almost_full`
- `almost_empty`

These flags provide early warning before the FIFO reaches its full or empty condition.

The almost-full flag warns the upstream producer that the FIFO is nearly full. The almost-empty flag warns the consumer that only a small amount of data remains.

For the default FIFO depth of 8:

- Almost-full threshold = 7 items.
- Almost-empty threshold = 1 item.

## 2. Schematic Diagram

The following block diagram illustrates the extended FIFO architecture with the additional almost-full and almost-empty status outputs.

![FIFO Controller Almost Flags Block Diagram](Task_18/figures/fifo_controller_almost_flags_block_diagram.PNG)

## 3. Design Explanation

### 3.1 Almost-Full Flag

The almost-full flag becomes active when the FIFO contains one fewer item than its maximum capacity, or when it is already full.

The condition is:

`almost_full = (count >= DEPTH - 1)`

For a FIFO depth of 8:

| FIFO Count | almost_full | full |
|---:|---:|---:|
| 6 | 0 | 0 |
| 7 | 1 | 0 |
| 8 | 1 | 1 |

At count = 7, the almost-full flag becomes active while the full flag remains inactive.

This gives the upstream producer an opportunity to slow down or stop sending data before the FIFO becomes full.

### 3.2 Almost-Empty Flag

The almost-empty flag becomes active when the FIFO contains one item or fewer.

The condition is:

`almost_empty = (count <= 1)`

For a FIFO depth of 8:

| FIFO Count | almost_empty | empty |
|---:|---:|---:|
| 2 | 0 | 0 |
| 1 | 1 | 0 |
| 0 | 1 | 1 |

At count = 1, the almost-empty flag becomes active while the empty flag remains inactive.

This warns the consumer that only one valid data item remains in the FIFO.

### 3.3 Implementation of Additional Flags

Both flags are generated using combinational logic from the FIFO occupancy count.

No additional flip-flops or state machine are required.

The existing Task 17 read/write pointer architecture remains unchanged. Only the status logic and module interface are extended.

### 3.4 Difference Between Full and Almost-Full

- `full` indicates that the FIFO has no available storage location for another write.
- `almost_full` indicates that the FIFO has reached its warning threshold.

### 3.5 Difference Between Empty and Almost-Empty

- `empty` indicates that no valid data is available for reading.
- `almost_empty` indicates that the FIFO has reached its low-occupancy warning threshold.

## 4. Terminal Output

The following screenshot shows the testbench results for the almost-full and almost-empty flags.

![Almost Full and Almost Empty Terminal Output](Task_18/figures/terminal_output_of_almost-full_or_almost_empty_flag.PNG)

Important verification points:

- At count = 7: `almost_full = 1` and `full = 0`.
- At count = 8: `almost_full = 1` and `full = 1`.
- At count = 1: `almost_empty = 1` and `empty = 0`.
- At count = 0: `almost_empty = 1` and `empty = 1`.

## 5. Waveform

The waveform demonstrates how the additional status flags respond to changes in FIFO occupancy.

![Almost Full and Almost Empty Waveform](Task_18/figures/waveform_of_almost-full_or_almost_empty_flag.PNG)

Important waveform conditions:

| FIFO Count | almost_full | full | almost_empty | empty |
|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 1 | 1 |
| 1 | 0 | 0 | 1 | 0 |
| 6 | 0 | 0 | 0 | 0 |
| 7 | 1 | 0 | 0 | 0 |
| 8 | 1 | 1 | 0 | 0 |

## 6. Testbench Verification

The Task 18 testbench extends the FIFO verification by checking the additional status outputs.

The following conditions are tested:

| Test | Expected Behaviour |
|---|---|
| Reset | `almost_empty = 1`, `almost_full = 0` |
| Count reaches 7 | `almost_full = 1`, `full = 0` |
| Count reaches 8 | `almost_full = 1`, `full = 1` |
| Write while full | Additional write is rejected |
| Count reaches 1 | `almost_empty = 1`, `empty = 0` |
| Count reaches 0 | `almost_empty = 1`, `empty = 1` |
| Read while empty | Additional read is rejected |
| Simultaneous read/write | FIFO maintains correct data and count |

The testbench checks the status flags at the required threshold values and verifies that the original FIFO functionality is preserved.

## 7. Result

The FIFO controller is successfully extended with almost-full and almost-empty status indicators.

These additional flags provide early warning of high and low FIFO occupancy. The design retains the original pointer-based architecture and uses combinational logic to generate the new status outputs.

---

# Overall Conclusion

In Section 12, a parameterized synchronous FIFO controller was designed and verified using SystemVerilog.

Task 17 implemented the basic FIFO architecture with memory, read/write pointers, full/empty detection, reset handling, and protection against overflow and underflow.

Task 18 extended the design with almost-full and almost-empty flags to provide early warning of FIFO occupancy conditions.

Together, these tasks demonstrate the integration of sequential logic, combinational logic, memory control, parameterized design, and self-checking verification in a practical digital system.



