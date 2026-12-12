# Section 9: Sequential Circuits – Up-Down Counter and Reset Synchroniser

This section contains two SystemVerilog design and verification tasks focused on sequential digital circuits. Task 10 implements a 4-bit Up-Down Counter with an asynchronous reset, while Task 11 implements a Two-Flip-Flop Reset Synchroniser.

Both designs are implemented using SystemVerilog and verified through simulation in QuestaSim.

---

# Task 10: 4-bit Up-Down Counter with Asynchronous Reset

## 1. Objective

The objective of this task is to design and verify a 4-bit Up-Down Counter using SystemVerilog.

The counter supports two operations:

- **Count Up:** When `up_down = 1`, the counter increments by one on every rising edge of the clock.
- **Count Down:** When `up_down = 0`, the counter decrements by one on every rising edge of the clock.

An active-low asynchronous reset (`rst_n`) is used to clear the counter immediately, without waiting for a clock edge.

## 2. Design Description

The counter uses a 4-bit output register, allowing it to represent values from 0 to 15.

The main inputs and output are:

| Signal | Description |
|---|---|
| `clk` | Clock input |
| `rst_n` | Active-low asynchronous reset |
| `up_down` | Selects count-up or count-down operation |
| `count[3:0]` | 4-bit counter output |

### Working Principle

1. When `rst_n = 0`, the counter immediately resets to `0000`.
2. When `rst_n = 1` and `up_down = 1`, the counter increments by one.
3. When `rst_n = 1` and `up_down = 0`, the counter decrements by one.
4. All counting operations occur on the positive edge of the clock.

### Counting Examples

**Count-Up Operation:**

```text
0000 → 0001 → 0010 → 0011 → 0100 → ...
```

**Count-Down Operation:**

```text
0100 → 0011 → 0010 → 0001 → 0000 → ...
```

Since the counter is 4-bit wide, it also supports natural wraparound:

- `1111 + 1 = 0000`
- `0000 - 1 = 1111`

## 3. RTL Implementation

The design uses the `always_ff` procedural block to describe sequential logic.

The following SystemVerilog concepts are used:

- `posedge clk`: Updates the counter on the rising clock edge.
- `negedge rst_n`: Detects asynchronous reset assertion.
- Non-blocking assignment (`<=`): Used for sequential register updates.
- Conditional statements (`if-else`): Select between increment and decrement operations.

## 4. Testbench and Verification

A self-checking testbench is used to verify the functionality of the counter.

The testbench checks:

1. Asynchronous reset operation.
2. Count-up operation.
3. Count-down operation.
4. 4-bit overflow from 15 to 0.
5. 4-bit underflow from 0 to 15.
6. Correct counter behaviour after reset release.

The testbench uses assertions and `$fatal` to detect incorrect results during simulation.

## 5. Terminal Output

The following screenshot shows the simulation output generated in QuestaSim.

![Terminal Output of Up-Down Counter](Task_10/figures/terminal_output_of_up_down_counter.PNG)

## 6. Simulation Waveform

The waveform demonstrates the clock, asynchronous reset, direction control, and 4-bit counter output.

It verifies that the counter increments when `up_down = 1`, decrements when `up_down = 0`, and resets immediately when the active-low reset is asserted.

![Waveform of Up-Down Counter](Task_10/figures/Waveform_of_up_down_counter.PNG)

## 7. Conclusion

The 4-bit Up-Down Counter was successfully implemented and verified using SystemVerilog. Simulation confirmed correct count-up, count-down, asynchronous reset, and 4-bit wraparound behaviour.

---

# Task 11: Two-Flip-Flop Reset Synchroniser

## 1. Objective

The objective of this task is to design and verify a Two-Flip-Flop Reset Synchroniser using SystemVerilog.

The design uses an asynchronous active-low reset input and generates a synchronised active-low reset output.

The main purpose is to ensure:

- **Asynchronous Assertion:** Reset is asserted immediately when the external reset becomes active.
- **Synchronous Deassertion:** Reset is released only after two rising clock edges.

## 2. Design Description

The reset synchroniser consists of two flip-flops connected in series.

The output of the first flip-flop is connected to the input of the second flip-flop.

### Main Signals

| Signal | Description |
|---|---|
| `clk` | Clock input |
| `rst_n_async` | External active-low asynchronous reset |
| `sync_ff1` | First synchroniser flip-flop |
| `sync_ff2` | Second synchroniser flip-flop |
| `rst_n_sync` | Synchronised active-low reset output |

### Block Diagram

```text
              +-----------+       +-----------+
              |           |       |           |
  Logic 1 --->| D       Q |------>| D       Q |----> rst_n_sync
              |   FF1     |       |   FF2     |
              |           |       |           |
  clk ------->| CLK       |------>| CLK       |
              |           |       |           |
  rst_n_async>| RESET     |------>| RESET     |
              +-----------+       +-----------+
```

Both flip-flops share the same clock and asynchronous reset input.

## 3. Working Principle

### Case 1: Asynchronous Reset Assertion

When `rst_n_async = 0`:

- Both flip-flops immediately reset to logic 0.
- `sync_ff1 = 0`
- `sync_ff2 = 0`
- `rst_n_sync = 0`

This operation does not require a clock edge.

### Case 2: Synchronous Reset Deassertion

When `rst_n_async` changes from 0 to 1:

- The first flip-flop waits for the next rising clock edge.
- At the first rising edge, `sync_ff1` becomes 1, while `sync_ff2` remains 0.
- At the second rising edge, `sync_ff2` becomes 1.
- Therefore, `rst_n_sync` becomes 1 after two rising clock edges.

### Expected Behaviour

| Event | rst_n_async | FF1 | FF2 | rst_n_sync |
|---|---:|---:|---:|---:|
| Reset asserted | 0 | 0 | 0 | 0 |
| Reset released | 1 | 0 | 0 | 0 |
| First clock edge | 1 | 1 | 0 | 0 |
| Second clock edge | 1 | 1 | 1 | 1 |

## 4. Why Do We Need a Reset Synchroniser?

In digital systems, asynchronous reset deassertion near a clock edge can violate recovery or removal timing requirements.

This may cause metastability in a flip-flop.

A two-flip-flop synchroniser reduces the probability of metastability propagating into downstream logic.

**Important:** A synchroniser reduces the risk of metastability; it does not completely eliminate it.

## 5. Testbench and Verification

A self-checking testbench is used to verify the reset synchroniser.

The testbench checks:

1. Immediate asynchronous reset assertion.
2. Reset release between clock edges.
3. Synchronised release after the first and second clock edges.
4. Reset assertion while the circuit is operating.
5. Reset release close to a clock edge.
6. Reset release at a clock edge.

The testbench checks the internal flip-flop states as well as the final synchronised output.

## 6. Terminal Output

The following screenshot shows the simulation results generated in QuestaSim.

![Terminal Output of Reset Synchroniser](Task_11/figures/terminal_output_of_synchroniser.PNG)

## 7. Simulation Waveform

The waveform demonstrates the external asynchronous reset, both internal synchroniser stages, and the final synchronised reset output.

It verifies that reset assertion occurs immediately, while reset deassertion occurs after two rising clock edges.

![Waveform of Reset Synchroniser](Task_11/figures/waveform_of_synchroniser.PNG)

## 8. Conclusion

The Two-Flip-Flop Reset Synchroniser was successfully implemented and verified using SystemVerilog.

Simulation confirmed immediate asynchronous reset assertion and synchronised reset deassertion after two rising clock edges.

The design demonstrates an important technique used in reliable digital systems to handle asynchronous reset signals.

---

# Overall Section 9 Conclusion

In this section, two important sequential circuit designs were implemented and verified using SystemVerilog.

- **Task 10:** Demonstrated a 4-bit Up-Down Counter with asynchronous reset, including overflow and underflow behaviour.
- **Task 11:** Demonstrated a Two-Flip-Flop Reset Synchroniser with asynchronous assertion and synchronous deassertion.

Both tasks improved practical understanding of sequential logic, flip-flops, reset handling, clock-based operation, and SystemVerilog verification using QuestaSim.