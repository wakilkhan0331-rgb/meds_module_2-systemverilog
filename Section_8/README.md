# Section 8: Multiplexers, Shifters & Barrel Shifters

## Overview

This section focuses on implementing Boolean functions using multiplexers and designing fixed shifters and barrel rotators using SystemVerilog.

It contains two practical tasks:

- **Task 8:** Boolean Function Implementation Using a 4×1 MUX and 3-bit Majority Function Using Cascaded 2×1 MUXes.
- **Task 9:** 4-bit Fixed Right Shifter and 4-bit Barrel Rotator Using `unique case`.

Both tasks include RTL design, circuit explanation, testbench development, and simulation verification.

---

# Task 8: Boolean Function Using Multiplexers

## 1. Objective

The objective of Task 8 is to understand how multiplexers can be used as universal logic elements to implement Boolean functions.

Two circuits are implemented:

1. A Boolean function using a single 4×1 multiplexer.
2. A 3-bit majority function using three cascaded 2×1 multiplexers.

---

## 2. Part A: Boolean Function Using a 4×1 MUX

### Given Function

\[
F(a,b,c)=\Sigma m(1,2,3,6,7)
\]

The function has three input variables: `a`, `b`, and `c`.

A 4×1 multiplexer has four data inputs and two select inputs. Therefore, `a` and `b` are selected as the select lines, while `c` is used to derive the data inputs.

### Truth Table

The function produces logic 1 for minterms 1, 2, 3, 6, and 7. All other combinations produce logic 0.

![4x1 MUX Truth Table](Task_8/figures/4x1_mux_truth_table.PNG)

### Data Input Derivation

Select lines:

\[
S_1=a,\qquad S_0=b
\]

The four data inputs are derived by examining the truth table for each combination of `ab`.

| Select Lines (ab) | MUX Input | Required Connection |
|---|---|---|
| 00 | D0 | c |
| 01 | D1 | 1 |
| 10 | D2 | 0 |
| 11 | D3 | 1 |

Therefore, the final connections are:

\[
D_0=c,\quad D_1=1,\quad D_2=0,\quad D_3=1
\]

### MUX Implementation Explanation

![4x1 MUX Truth Table Explanation](Task_8/figures/4x1_mux_truth_table_Explaination.PNG)

The 4×1 MUX is implemented using a SystemVerilog `case` statement. A separate Boolean-function module instantiates the MUX and connects the derived data inputs.

### SystemVerilog Design

The design contains:

- A reusable 4×1 MUX module.
- A Boolean-function module that instantiates the MUX.
- Select inputs connected as `{a,b}`.
- Data inputs connected according to the truth-table derivation.

### Simulation Results

The self-checking testbench verifies all eight possible input combinations against the given minterm list.

![4x1 MUX Terminal Output](Task_8/figures/mux4to1_terminal_output.PNG)

### Simulation Waveform

![4x1 MUX Waveform](Task_8/figures/mux4to1_waveform.PNG)

**Verification:** All eight input combinations are checked to confirm the correct output of the Boolean function.

---

## 3. Part B: 3-bit Majority Function Using Cascaded 2×1 MUXes

### Objective

Implement a 3-bit majority function using only cascaded 2×1 multiplexers.

The majority function produces logic 1 when at least two of the three inputs are 1.

### Boolean Function

\[
M(a,b,c)=\Sigma m(3,5,6,7)
\]

### Truth Table

| a | b | c | Majority Output (M) |
|---|---|---|---|
| 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 |
| 0 | 1 | 0 | 0 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 0 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 0 | 1 |
| 1 | 1 | 1 | 1 |

### MUX-Based Implementation

The circuit uses three 2×1 multiplexers.

**MUX 1: AND operation**

\[
X=b\cdot c
\]

Connections:

- Select = `b`
- D0 = 0
- D1 = `c`
- Output = `X`

**MUX 2: OR operation**

\[
Y=b+c
\]

Connections:

- Select = `b`
- D0 = `c`
- D1 = 1
- Output = `Y`

**MUX 3: Final selection**

\[
M=\overline{a}X+aY
\]

Connections:

- Select = `a`
- D0 = `X`
- D1 = `Y`
- Output = `M`

This implementation demonstrates how basic Boolean operations can be constructed using only 2×1 multiplexers.

### Simulation Results

The self-checking testbench verifies all eight possible input combinations of the majority function.

![Majority Function Terminal Output](Task_8/figures/terminal_output_mojarity.PNG)

### Simulation Waveform

![Majority Function Waveform](Task_8/figures/waveform_mojarity.PNG)

**Verification:** All eight test cases are checked against the expected majority-function truth table.

---

# Task 9: 4-bit Barrel Shifter (Rotate) Using `unique case`

## 1. Objective

The objective of Task 9 is to understand the operation of fixed shifters and barrel shifters and implement them using SystemVerilog.

This task contains two parts:

1. A 4-bit single-position right shifter.
2. A 4-bit barrel rotator that supports four rotation amounts.

---

## 2. Part A: 4-bit Fixed Right Shifter

### Input and Output

The circuit uses a 4-bit input:

\[
W=w_3w_2w_1w_0
\]

It has a control signal `shift`, a 4-bit output `Y`, and an additional output `k` to store the shifted-out bit.

### Operation

**When `shift = 0`:**

\[
Y=W,\qquad k=0
\]

The input passes directly to the output.

**When `shift = 1`:**

\[
\begin{aligned}
y_3&=0\\
y_2&=w_3\\
y_1&=w_2\\
y_0&=w_1\\
k&=w_0
\end{aligned}
\]

The input is shifted one position to the right. The vacant MSB position is filled with zero, and the original LSB is saved in `k`.

### Example

For:

\[
W=1011
\]

When `shift=1`:

\[
Y=0101,\qquad k=1
\]

### Implementation

The design uses individual conditional (MUX) expressions for each output bit instead of a `case` statement, as required by the task.

---

## 3. Part B: 4-bit Barrel Rotator

### Objective

Extend the fixed shifter into a barrel rotator that can rotate the input right by 0, 1, 2, or 3 positions.

Input:

\[
W=w_3w_2w_1w_0
\]

Control signal:

\[
sel=sel_1sel_0
\]

### Rotation Selection Table

| Select (`sel`) | Rotation Amount | Output |
|---|---|---|
| 00 | 0 positions | w3w2w1w0 |
| 01 | 1 position | w0w3w2w1 |
| 10 | 2 positions | w1w0w3w2 |
| 11 | 3 positions | w2w1w0w3 |

### Rotation Explanation

Unlike a normal logical right shift, rotation does not discard any bit.

The bit leaving the right side is reintroduced at the left side. Therefore, all four input bits are preserved during rotation.

### SystemVerilog Implementation

The barrel rotator is implemented using an `always_comb` block and a `unique case` statement.

The four case branches represent the four possible rotation amounts:

- `2'b00`: No rotation.
- `2'b01`: Rotate right by one.
- `2'b10`: Rotate right by two.
- `2'b11`: Rotate right by three.

### Why `unique case`?

The `unique` qualifier provides additional checking compared with an ordinary `case` statement.

It allows the simulator to check that no more than one case item matches. When no `default` branch is present, it can also warn if no case item matches.

It communicates mutual-exclusivity and completeness assumptions to synthesis tools, which may use them for optimization.

For this design, all four binary select combinations are explicitly covered.

---

## 4. Testbench and Verification

A self-checking SystemVerilog testbench is developed to verify both parts of Task 9.

### Part A: Fixed Right Shifter

Three different input patterns are tested:

- `1011`
- `1100`
- `0001`

Each input is tested with both `shift=0` and `shift=1`.

Total test cases:

\[
3\times2=6
\]

### Part B: Barrel Rotator

The same three input patterns are tested for all four select combinations:

- `sel=00`
- `sel=01`
- `sel=10`
- `sel=11`

Total test cases:

\[
3\times4=12
\]

### Terminal Output

![Barrel Shifter Terminal Output](Task_9/figures/terminal_output_of_barrel_shifter.PNG)

### Simulation Waveform

![Barrel Shifter Waveform](Task_9/figures/waveform_of_barrel_shifter.PNG)

**Verification:** All 18 test cases are checked against their expected outputs.

---

## 5. Key Learning Outcomes

After completing Section 8, the following concepts were practiced:

- Implementing Boolean functions using multiplexers.
- Understanding multiplexers as universal logic elements.
- Deriving MUX data inputs directly from truth tables.
- Implementing majority logic using cascaded 2×1 MUXes.
- Understanding the difference between shifting and rotating.
- Designing a fixed single-position right shifter.
- Designing a barrel rotator with multiple rotation amounts.
- Using conditional MUX expressions in SystemVerilog.
- Using `unique case` for selection logic and simulation checking.
- Writing self-checking testbenches.
- Verifying combinational circuits through simulation and waveforms.

## 6. Conclusion

Section 8 demonstrates the practical use of multiplexers in Boolean-function implementation and shifter design.

Task 8 implements a Boolean function using a 4×1 MUX and a majority function using cascaded 2×1 MUXes.

Task 9 extends the understanding of multiplexers to fixed shifting and barrel rotation. Both designs are verified using self-checking testbenches and simulation waveforms.

These exercises strengthen the understanding of combinational logic design and SystemVerilog-based digital circuit implementation.