# Section 11: Finite State Machines (FSM)

## Overview

This section covers three finite-state-machine designs implemented using SystemVerilog. The objective is to understand how to convert a problem statement into a state diagram, state table, Boolean equations, RTL implementation, and a self-checking testbench.

### Tasks Included

| Task | Description | FSM / Design Type |
|---|---|---|
| Task 14 | Custom-Sequence Counter | T Flip-Flop Based FSM |
| Task 15 | Multi-Input, Multi-Output Controller | Moore FSM |
| Task 16 | Serial Binary Divisible by 3 | Mealy FSM |

**Simulation Tool:** QuestaSim 2024.1  
**Hardware Description Language:** SystemVerilog

---

# Task 14: Custom-Sequence Counter with T Flip-Flops

## 1. Objective

Design a counter that repeatedly follows the specified binary sequence:

```text
000 → 001 → 011 → 100 → 111 → 000 → ...
```

The corresponding decimal sequence is:

```text
0 → 1 → 3 → 4 → 7 → 0 → ...
```

The design uses three T flip-flops because the maximum state value is 7, requiring three state bits.

The main objectives are:

- Draw the state diagram showing all five valid states and their transitions.
- Derive the state table and T flip-flop excitation values.
- Simplify the T input equations.
- Implement the counter using T flip-flops and combinational logic.
- Verify at least three complete cycles.
- Ensure the counter does not enter unused states 2, 5, and 6.

## 2. State Diagram

The counter follows five valid states in a repeating sequence.

```mermaid
stateDiagram-v2
    direction LR
    [*] --> S0
    S0: 000 (0)
    S1: 001 (1)
    S3: 011 (3)
    S4: 100 (4)
    S7: 111 (7)

    S0 --> S1
    S1 --> S3
    S3 --> S4
    S4 --> S7
    S7 --> S0
```

Unused states are:

- 010 (Decimal 2)
- 101 (Decimal 5)
- 110 (Decimal 6)

For safe recovery, these unused states are assigned transitions back to 000.

## 3. T Flip-Flop Excitation Table

The characteristic equation of a T flip-flop is:

\[
Q_{next}=Q\oplus T
\]

Therefore, the required excitation input is:

\[
T=Q\oplus Q_{next}
\]

The state table is:

| Present State | Decimal | Next State | T2 | T1 | T0 |
|---|---:|---|---:|---:|---:|
| 000 | 0 | 001 | 0 | 0 | 1 |
| 001 | 1 | 011 | 0 | 1 | 0 |
| 010 | 2 | 000 | 0 | 1 | 0 |
| 011 | 3 | 100 | 1 | 1 | 1 |
| 100 | 4 | 111 | 0 | 1 | 1 |
| 101 | 5 | 000 | 1 | 0 | 1 |
| 110 | 6 | 000 | 1 | 1 | 0 |
| 111 | 7 | 000 | 1 | 1 | 1 |

## 4. Simplified T Input Equations

Let the three state bits be:

- A = Q2
- B = Q1
- C = Q0

The simplified excitation equations are:

\[
T_2=AB+AC+BC
\]

\[
T_1=B+\overline{A}C+A\overline{C}
\]

\[
T_0=BC+A\overline{B}+\overline{B}\,\overline{C}
\]

These equations drive the three T flip-flops and generate the required state transitions.

## 5. Gate-Level Circuit / Schematic

The hardware consists of:

- Three T flip-flops.
- Combinational AND, OR, and NOT gates for the T input equations.
- A common clock.
- An active-low asynchronous reset.

The T input equations determine whether each flip-flop toggles or holds its current value.

**Schematic diagram:**

![Task 14 Gate-Level Circuit](figures/task_14_gate_level_circuit.png)


## 6. Terminal Output

The self-checking testbench verifies 15 state transitions, corresponding to three complete cycles.

![Terminal Output of Custom Sequence Counter](Task_14/figures/terminal_output_of_custom_sequence_counter.PNG)

**Expected verification:**

```text
[PASS] Reset successful.
[PASS] All 15 transitions verified.
[PASS] Three complete cycles verified.
[PASS] No unused state detected.
```

## 7. Waveform

The waveform demonstrates the repeating state sequence and verifies the operation of the T flip-flops.

![Waveform of Custom Sequence Counter](Task_14/figures/waveform_of_custom_sequence_counter.PNG)

Expected repeating sequence:

```text
000 → 001 → 011 → 100 → 111 → 000
```

## 8. RTL and Testbench Files

| File | Description |
|---|---|
| `t_flip_flop.sv` | T flip-flop implementation |
| `custom_sequence_counter.sv` | T input equations and flip-flop interconnections |
| `tb_custom_sequence_counter.sv` | Self-checking testbench |

## 9. Result and Conclusion

The custom-sequence counter was successfully implemented using three T flip-flops and combinational logic.

The simulation verified three complete cycles of the required sequence:

```text
0 → 1 → 3 → 4 → 7 → 0
```

All 15 transitions passed verification, and the counter followed the specified sequence without entering unused states during normal operation.

---

---

# Task 15: Multi-Input, Multi-Output FSM

## 1. Objective

Design a Moore finite state machine that models a simple request-processing controller.

The controller uses two independent input signals:

- `start`: Starts a new processing request.
- `cancel`: Aborts an active request.

It produces two independent output signals:

- `busy`: Indicates that processing is active.
- `done`: Indicates successful completion.

The controller waits in IDLE, processes a request for a fixed number of clock cycles, asserts DONE for one cycle, and returns to IDLE. If cancellation occurs during processing, it returns to IDLE without asserting DONE.

This implementation uses two BUSY states, giving a fixed processing duration of two clock cycles.

## 2. State Diagram

The FSM contains four states:

| State | Description | busy | done |
|---|---|---:|---:|
| IDLE | Waiting for a request | 0 | 0 |
| BUSY1 | First processing cycle | 1 | 0 |
| BUSY2 | Second processing cycle | 1 | 0 |
| DONE | Successful completion | 0 | 1 |

**State transition diagram:**

```mermaid
stateDiagram-v2
    direction LR

    [*] --> IDLE

    IDLE: busy=0, done=0
    BUSY1: busy=1, done=0
    BUSY2: busy=1, done=0
    DONE: busy=0, done=1

    IDLE --> IDLE: start=0
    IDLE --> BUSY1: start=1

    BUSY1 --> IDLE: cancel=1
    BUSY1 --> BUSY2: cancel=0

    BUSY2 --> IDLE: cancel=1
    BUSY2 --> DONE: cancel=0

    DONE --> IDLE: Always
```

Cancellation has priority during both BUSY states. If `cancel=1`, the controller immediately selects IDLE as its next state.

## 3. State Transition Table

| Current State | Input Condition | Next State |
|---|---|---|
| IDLE | start = 0 | IDLE |
| IDLE | start = 1 | BUSY1 |
| BUSY1 | cancel = 0 | BUSY2 |
| BUSY1 | cancel = 1 | IDLE |
| BUSY2 | cancel = 0 | DONE |
| BUSY2 | cancel = 1 | IDLE |
| DONE | Any input combination | IDLE |

## 4. Moore Output Logic

In a Moore FSM, outputs depend only on the current state.

| Current State | busy | done |
|---|---:|---:|
| IDLE | 0 | 0 |
| BUSY1 | 1 | 0 |
| BUSY2 | 1 | 0 |
| DONE | 0 | 1 |

The `busy` output is high during both processing states. The `done` output is high only during the DONE state, so it remains asserted for one clock cycle.

## 5. Schematic / Block Diagram

The controller consists of:

- Clock and reset inputs.
- Start and cancel control inputs.
- A state register.
- Combinational next-state logic.
- Moore output logic.
- Busy and done output signals.

The implementation follows the standard three-block FSM coding style:

1. State register using `always_ff`.
2. Next-state logic using `always_comb`.
3. Output logic using `always_comb`.

**Top-level block diagram:**

![Task 15 Request Controller Block Diagram](figures/task_15_request_controller_block_diagram.png)

*Add the actual block diagram to the Task_15/figures folder using the filename shown above.*

## 6. Terminal Output

The self-checking testbench verifies two operating conditions.

**Test 1: Normal request processing**

```text
IDLE → BUSY1 → BUSY2 → DONE → IDLE
```

**Test 2: Request cancellation**

```text
IDLE → BUSY1 → BUSY2 → IDLE
```

![Terminal Output of Multi-Input Multi-Output FSM](Task_15/figures/terminal_output_of_multi_input_multi_output_FSM.PNG)

The expected results include:

```text
[PASS] Reset / IDLE
[PASS] BUSY1
[PASS] BUSY2
[PASS] DONE
[PASS] Return to IDLE

[PASS] BUSY1 before cancel
[PASS] BUSY2 before cancel
[PASS] IDLE after cancel
[PASS] All FSM tests passed.
```

## 7. Waveform

The waveform verifies the input signals, current state, next state, and both output signals.

![Waveform of Multi-Input Multi-Output FSM](Task_15/figures/waveform_of_multi_input_multi_output_FSM.PNG)

Important observations:

- `busy` becomes 1 when the controller enters BUSY1.
- `busy` remains 1 during BUSY2.
- `done` becomes 1 only in DONE.
- Cancellation returns the controller to IDLE without asserting `done`.

## 8. RTL and Testbench Files

| File | Description |
|---|---|
| `request_controller.sv` | Four-state Moore FSM implementation |
| `tb_request_controller.sv` | Testbench for normal processing and cancellation |

## 9. Result and Conclusion

The multi-input, multi-output Moore FSM was successfully implemented using the three-block coding style.

Both required operating scenarios were verified:

1. Normal request processing from IDLE to BUSY to DONE and back to IDLE.
2. Cancellation during BUSY, returning to IDLE without asserting DONE.

The simulation confirms that the controller generates the expected `busy` and `done` outputs according to its current state.

---

---

# Task 16: Mealy FSM — Serial Binary Input Divisible by 3

## 1. Objective

Design a Mealy finite state machine that receives a serial binary input, MSB first, and generates an output of 1 whenever the running binary number is divisible by 3.

Instead of storing the complete binary number, the FSM tracks the remainder after division by 3.

There are only three possible remainders:

- R0: Remainder 0
- R1: Remainder 1
- R2: Remainder 2

The output is asserted whenever the newly received binary number has remainder zero.

## 2. State Diagram

The FSM has three states, one for each possible remainder.

Each transition is labelled:

```text
Input / Output
```

**State transition diagram:**

```mermaid
stateDiagram-v2
    direction LR

    [*] --> R0

    state "R0: Remainder 0" as R0
    state "R1: Remainder 1" as R1
    state "R2: Remainder 2" as R2

    R0 --> R0: 0 / 1
    R0 --> R1: 1 / 0

    R1 --> R2: 0 / 0
    R1 --> R0: 1 / 1

    R2 --> R1: 0 / 0
    R2 --> R2: 1 / 0
```

The initial state is R0 because the initial running value is zero.

## 3. State Transition Table

The running binary value is updated using:

\[
N_{new}=2N+x
\]

The remainder is updated using:

\[
r_{new}=(2r+x)\bmod 3
\]

where `x` is the newly received serial input bit.

| Current State | Input | Next State | Output |
|---|---:|---|---:|
| R0 | 0 | R0 | 1 |
| R0 | 1 | R1 | 0 |
| R1 | 0 | R2 | 0 |
| R1 | 1 | R0 | 1 |
| R2 | 0 | R1 | 0 |
| R2 | 1 | R2 | 0 |

## 4. State Encoding

Two state bits are used to represent the three states.

| State | Q1 Q0 |
|---|---|
| R0 | 00 |
| R1 | 01 |
| R2 | 10 |
| Unused | 11 |

The unused encoding 11 is assigned a recovery transition to R0.

## 5. Next-State Logic Equations

Let:

- `Q1`, `Q0` = Present-state bits.
- `x` = Serial input.
- `D1`, `D0` = Next-state bits.
- `y` = Divisibility output.

The next-state equations derived from the encoded state table are:

\[
D_1=\overline{Q_1}Q_0\overline{x}
+Q_1\overline{Q_0}x
\]

\[
D_0=\overline{Q_1}\overline{Q_0}x
+Q_1\overline{Q_0}\overline{x}
\]

## 6. Mealy Output Equation

The output is 1 only when the new running number is divisible by 3.

The output equation is:

\[
y=\overline{Q_1}\overline{Q_0}\overline{x}
+\overline{Q_1}Q_0x
\]

Alternatively, the output behavior can be represented as:

| Current State | Output |
|---|---|
| R0 | `~x` |
| R1 | `x` |
| R2 | `0` |

This is a Mealy FSM because its output depends on both the current state and the current input.

## 7. Schematic / Block Diagram

The design contains:

- A two-bit state register.
- Combinational next-state logic.
- Combinational Mealy output logic.
- A serial input.
- A divisibility output.
- Clock and reset inputs.

**Top-level block diagram:**

![Task 16 Divisible by 3 FSM Block Diagram](figures/task_16_divisible_by_3_fsm_block_diagram.png)

*Add the actual block diagram to the Task_16/figures folder using the filename shown above.*

## 8. Terminal Output

The testbench sends multiple binary sequences MSB first and checks the output after every received bit.

The following sequences are tested:

| Binary Input | Decimal Value | Expected Output |
|---|---:|---|
| 110 | 6 | 011 |
| 101 | 5 | 000 |
| 1001 | 9 | 0001 |
| 111 | 7 | 010 |
| 11 | 3 | 01 |
| 0 | 0 | 1 |

![Terminal Output of Divisible by 3 FSM](Task_16/figures/terminal_output_of_divisible_by_3_fsm.PNG)

For example, for binary input `110`:

| Received Bit | Running Binary | Decimal | Output |
|---|---|---:|---:|
| 1 | 1 | 1 | 0 |
| 1 | 11 | 3 | 1 |
| 0 | 110 | 6 | 1 |

The output sequence is:

```text
Input:   1 1 0
Output:  0 1 1
```

## 9. Waveform

The waveform verifies the serial input, state transitions, and Mealy output for the tested binary sequences.

![Waveform of Divisible by 3 FSM](Task_16/figures/wavefom_of_divisible_by_3_fsm.PNG)

For input `110`, the state transitions are:

```text
R0 → R1 → R0 → R0
```

The corresponding output sequence is:

```text
0 → 1 → 1
```

The output asserts at the correct bit positions whenever the running binary value is divisible by 3.

## 10. RTL and Testbench Files

| File | Description |
|---|---|
| `divisible_by_3_fsm.sv` | Three-state Mealy FSM implementation |
| `tb_divisible_by_3_fsm.sv` | Testbench for multiple serial binary sequences |

## 11. Result and Conclusion

The serial binary divisible-by-3 detector was successfully implemented using a three-state Mealy FSM.

The design tracks only the running remainder rather than storing the complete binary number.

The testbench verifies several binary sequences and confirms that the output becomes 1 at the correct bit position whenever the running binary value is divisible by 3.

---

# Overall Section 11 Conclusion

All three FSM designs were implemented and simulated using SystemVerilog and QuestaSim 2024.1.

| Task | Design | Main Verification |
|---|---|---|
| Task 14 | T Flip-Flop Counter | Three complete sequence cycles |
| Task 15 | Moore FSM Controller | Normal processing and cancellation |
| Task 16 | Mealy FSM Detector | Multiple serial binary sequences |

### Concepts Practiced

- State diagrams and state transition tables.
- T flip-flop excitation tables.
- Boolean equation derivation.
- Moore and Mealy FSM architectures.
- Three-block FSM coding style.
- Sequential and combinational SystemVerilog logic.
- Self-checking testbenches.
- Simulation and waveform verification.

**Final Outcome:** Section 11 demonstrates the implementation and verification of custom-sequence counters, multi-input/multi-output Moore controllers, and serial-input Mealy FSMs.