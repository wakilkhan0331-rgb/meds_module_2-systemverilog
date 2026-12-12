# Section 10: Sequential Circuit Design

This section covers two sequential digital design tasks implemented using SystemVerilog. Both designs were simulated and verified using QuestaSim.

---

# Task 12: Modulo-10 Frequency Divider Using T Flip-Flops

## 1. Objective

The objective of this task is to design and verify a **Modulo-10 frequency divider** using four T flip-flops.

The circuit counts from 0 to 9 and then returns to 0. It generates one output pulse after every 10 input clock cycles.

## 2. Design Description

A Modulo-10 counter requires four flip-flops because four bits can represent values from 0 to 15.

The counter follows this sequence:

```text
0000 → 0001 → 0010 → 0011
  ↓
1001 → 0000 → Repeat
```

The counter operates synchronously, meaning all four T flip-flops receive the same clock signal.

### T Flip-Flop Characteristic Equation

The characteristic equation of a T flip-flop is:

```text
Q(next) = Q XOR T
```

- When T = 0, the output remains unchanged.
- When T = 1, the output toggles.

### Toggle Conditions

The toggle inputs for the four flip-flops are:

```systemverilog
T0 = 1'b1;
T1 = count[0];
T2 = count[1] & count[0];
T3 = count[2] & count[1] & count[0];
```

These conditions allow the counter to increment in binary.

When the counter reaches decimal 9 (`1001`), the terminal-count condition becomes true, and the flip-flops are cleared on the next rising clock edge.

## 3. Block Diagram

The design consists of:

- Four T flip-flops.
- Toggle-condition logic.
- Terminal-count detection logic.
- Output pulse generation logic.

The terminal-count detector identifies the count of 9, while the output pulse generator produces a one-clock-cycle pulse at the required interval.

## 4. RTL Files

The design is implemented using the following SystemVerilog files:

| File | Description |
|---|---|
| `t_flip_flop.sv` | Implements a T flip-flop with asynchronous reset and synchronous clear. |
| `mod10_frequency_divider.sv` | Instantiates four T flip-flops and implements the Modulo-10 counter and output pulse generation. |
| `tb_mod10_frequency_divider.sv` | Verifies the counter sequence and checks the output pulse interval. |

## 5. Simulation Results

The design was simulated using QuestaSim.

### Terminal Output

The testbench verifies that the counter follows the Modulo-10 sequence and that the output pulse occurs after every 10 input clock cycles.

![Terminal Output of Frequency Divider Using T Flip-Flop](Task_12/figures/terminal_output_frequency_divider_using_T_flipflop.PNG)

### Waveform

The waveform shows the input clock, reset, internal counter, terminal-count signal, and divided output pulse.

![Waveform of Frequency Divider Using T Flip-Flop](Task_12/figures/waveform_frequency_divider_using_T_flipflop.PNG)

## 6. Expected Result

The output pulse repeats after every 10 input clock cycles.

Therefore:

```text
Output Pulse Frequency = Input Clock Frequency / 10
```

The output is a one-clock-cycle pulse, not a 50% duty-cycle square wave.

## 7. Conclusion

The Modulo-10 frequency divider was successfully designed using four T flip-flops. The simulation verified the correct counting sequence, terminal-count detection, and generation of an output pulse after every 10 input clock cycles.

---

---

# Task 13: 4-Digit Digital Stopwatch

## 1. Objective

The objective of this task is to design and verify a 4-digit digital stopwatch using SystemVerilog.

The stopwatch displays time in the following format:

```text
M : SS : D
```

Where:

- M = Minutes
- SS = Seconds
- D = Tenths of a second

The stopwatch counts from `0:00:0` to `9:59:9`.

## 2. Design Description

The stopwatch uses four cascaded counters:

| Counter | Counting Range | Function |
|---|---|---|
| Minutes | 0–9 | Counts minutes |
| Seconds Tens | 0–5 | Counts tens of seconds |
| Seconds Ones | 0–9 | Counts seconds |
| Tenths | 0–9 | Counts tenths of a second |

The tenths counter increments every 0.1 second.

When the tenths counter reaches 9, it resets to 0 and increments the seconds-ones counter.

Similarly:

- Seconds ones rolls over from 9 to 0 and increments seconds tens.
- Seconds tens rolls over from 5 to 0 and increments minutes.
- Minutes increments from 0 to 9.
- At the maximum time of `9:59:9`, the stopwatch stops counting.

## 3. Clock Tick Generator

A clock tick generator is used to generate a 0.1-second enable pulse from the input clock.

For a 100 MHz input clock:

```text
Input Clock Frequency = 100 MHz
Required Tick Frequency = 10 Hz

Divider Count = 100,000,000 / 10
              = 10,000,000
```

The generated tick is a one-input-clock-cycle pulse that enables the stopwatch counters.

For faster simulation, a smaller divider value (`SIM_DIV_COUNT = 2`) is used in the testbench.

## 4. Reset Operation

The stopwatch uses a synchronous, active-high clear signal (`clr`).

When `clr = 1`, all four counters and the clock divider are cleared to zero on the next rising edge of the clock.

When `clr = 0`, the stopwatch starts counting according to the generated tick pulse.

## 5. RTL Files

The design is implemented using the following SystemVerilog files:

| File | Description |
|---|---|
| `clock_tick_generator.sv` | Generates a 0.1-second enable pulse from the input clock. |
| `stopwatch.sv` | Implements the four cascaded counters and stopwatch control logic. |
| `tb_stopwatch.sv` | Provides clock and reset signals, checks the stopwatch counting sequence, and verifies rollover conditions. |

## 6. Simulation Results

The design was simulated using QuestaSim.

### Terminal Output – Part 1

The first terminal output demonstrates the initial stopwatch operation and counting behaviour.

![Terminal Output of 4-Digit Stopwatch](Task_13/figures/terminal_output_of_4-digit_stopwatch.PNG)

### Terminal Output – Part 2

The remaining terminal output demonstrates additional verification, including counter rollover and the transition from `0:59:9` to `1:00:0`.

![Remaining Terminal Output of 4-Digit Stopwatch](Task_13/figures/remaining_terminal_output_of_4-digit_stopwatch.PNG)

### Waveform

The waveform demonstrates the input clock, clear signal, generated tick pulse, and the four stopwatch counters.

![Waveform of 4-Digit Stopwatch](Task_13/figures/wavefor_of_4-digit_stopwatch.PNG)

## 7. Expected Result

The stopwatch follows this counting sequence:

```text
0:00:0
0:00:1
0:00:2
   .
   .
0:00:9
0:01:0
   .
   .
0:59:9
1:00:0
   .
   .
9:59:9
```

After reaching `9:59:9`, the stopwatch holds its maximum value.

## 8. Conclusion

The 4-digit digital stopwatch was successfully designed and simulated using SystemVerilog. The simulation verified the 0.1-second tick generation, correct counting sequence, cascading counter operation, reset functionality, and rollover from seconds to minutes.

---

# Section 10: Overall Conclusion

In this section, two sequential digital circuits were designed and verified using SystemVerilog:

1. **Task 12:** A Modulo-10 frequency divider using four T flip-flops.
2. **Task 13:** A 4-digit digital stopwatch using cascaded counters and a clock tick generator.

Both designs were simulated using QuestaSim, and their functionality was verified through terminal outputs and waveform analysis.

These tasks provided practical experience with sequential circuit design, flip-flops, counters, clock division, timing control, reset operations, and SystemVerilog verification.