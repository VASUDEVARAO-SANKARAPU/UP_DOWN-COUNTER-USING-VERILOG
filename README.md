# 16-Bit Up/Down Counter Using Verilog HDL

This project implements a 16-bit synchronous counter in Verilog HDL that can either increment or decrement its value on every clock edge, depending on a direction control input.

## 1. Project Overview

An up/down counter is a sequential circuit that counts in either direction — increasing or decreasing — based on a control signal, instead of only counting one way. It's a common building block in digital design for things like timers, address generators, and general event counting.

This implementation works as follows:

```text
                 UpDown = 1
                     |
                     v
Clock ----------> Count + 1
                     |
                     v
                  Count

                 UpDown = 0
                     |
                     v
Clock ----------> Count - 1
                     |
                     v
                  Count
```

All count changes happen on the **positive edge of `Clock`**. The `Reset` input clears the counter back to `0000` when asserted.

## 2. Project Objective

The goal of this project was to get hands-on practice with:

- Sequential digital logic
- Counter design
- Clocked `always` blocks
- Synchronous reset
- Up/down direction control
- 16-bit arithmetic
- Boundary and wrap-around conditions
- Writing a Verilog testbench and simulating it in Vivado

## 3. Features

Based strictly on `updown.v`:

- 16-bit counter output (`Count[15:0]`)
- Up-counting mode (`UpDown = 1`)
- Down-counting mode (`UpDown = 0`)
- Synchronous reset (checked inside the clocked `always` block, not asynchronous)
- Positive-edge-triggered operation
- Automatic wrap-around at both counter limits (`FFFF → 0000` and `0000 → FFFF`)
- A Verilog testbench (`updown_tb.v`) for simulating the design

## 4. Inputs and Outputs

| Signal | Direction | Width | Description |
|--------|-----------|------:|-------------|
| `Clock` | Input | 1 bit | Drives the counter on each positive edge |
| `Reset` | Input | 1 bit | Synchronously resets the counter to zero |
| `UpDown` | Input | 1 bit | Selects up-counting or down-counting |
| `Count` | Output | 16 bits | Current counter value |

```text
UpDown = 1  → Count increases
UpDown = 0  → Count decreases
Reset  = 1  → Count becomes 0
```

## 5. Working Principle

### Step 1 — Clock

The counter is entirely driven by:

```verilog
always @(posedge Clock)
```

So `Count` only ever changes on the rising edge of `Clock` — nothing happens between clock edges.

### Step 2 — Reset

When `Reset` is high at a rising clock edge, `Count` is loaded with `16'b0` on that same edge. Since this check happens inside the `posedge Clock`-triggered block rather than in its own separate always-block sensitivity list, this is a **synchronous reset** — `Reset` only takes effect at the next clock edge, not immediately when it goes high.

### Step 3 — Up-Counting

When `Reset = 0` and `UpDown = 1`, the counter increments by one on every positive clock edge:

```text
0000
0001
0010
0011
0100
...
```

### Step 4 — Down-Counting

When `Reset = 0` and `UpDown = 0`, the counter decrements by one on every positive clock edge:

```text
0100
0011
0010
0001
0000
...
```

### Step 5 — Wrap-Around

The code explicitly checks for both boundary conditions rather than relying on normal binary overflow behavior:

- While counting up, if `Count == 16'hFFFF`, the next value is forced to `16'b0` instead of incrementing.
- While counting down, if `Count == 16'b0`, the next value is forced to `16'hFFFF` instead of decrementing.

```text
Up-counting:                Down-counting:
   FFFF                        0000
    |                            |
    v                            v
   0000                        FFFF
```

## 6. Counter Operation Flowchart

```text
              Start
                |
                v
          Rising Clock Edge
                |
                v
           Reset = 1?
            /       \
          Yes        No
           |          |
           v          v
       Count = 0   UpDown = 1?
                      /      \
                    Yes       No
                     |         |
                     v         v
                  Count+1   Count-1
                (wrap if       (wrap if
                 at FFFF)       at 0000)
                     |         |
                     v         v
              Wait for Next Clock
```

## 7. Boundary Conditions

| Mode | Boundary | Next Count |
|------|----------|------------|
| Up | `FFFF` | `0000` |
| Down | `0000` | `FFFF` |

These checks are needed because plain binary addition/subtraction would still technically wrap on its own due to fixed-width overflow, but the code makes this wrap-around explicit and intentional with `if` checks rather than leaving it as an implicit side effect — which makes the behavior at the limits clear and deliberate rather than accidental.

## 8. Verilog Implementation

### Module declaration

`UpDownCounter` has four ports: the two control inputs (`Clock`, `Reset`), the direction input (`UpDown`), and the 16-bit registered output (`Count`).

### Sequential block

The entire design is a single `always @(posedge Clock)` block. Because there's no separate reset trigger in the sensitivity list, every state change — reset, increment, or decrement — only happens on a rising clock edge, which is what makes this a fully synchronous design.

### Reset logic

```verilog
if (Reset)
    Count <= 16'b0;
```

This is checked first inside the clocked block, so `Reset` takes priority over the up/down logic on any clock edge where it's asserted.

### Up-counting logic

Inside the `UpDown == 1'b1` branch, the code checks if `Count` is already at `16'hFFFF`. If so, it wraps to `16'b0`; otherwise it increments normally.

### Down-counting logic

The `else` branch (i.e., `UpDown = 0`) checks if `Count` is already at `16'b0`. If so, it wraps to `16'hFFFF`; otherwise it decrements normally.

### Non-blocking assignment

All assignments to `Count` use `<=` rather than `=`, which is standard practice inside a clocked `always` block — non-blocking assignment ensures all updates are scheduled to happen together at the end of the current time step, avoiding simulation race conditions that can occur with blocking assignments in sequential logic.

## 9. Testbench

`updown_tb.v` declares `Clock`, `Reset`, and `UpDown` as registers and `Count` as a wire, then instantiates the design as `uut`.

**Clock generation:**

```verilog
always #5 Clock = ~Clock;
```

This toggles `Clock` every 5 ns, giving a clock period of 10 ns (5 ns high, 5 ns low).

**Stimulus sequence:**

```text
Initial:
  Reset  = 1
  UpDown = 1

After 10 ns:
  Reset = 0            → counter starts counting up

After another 50 ns:
  UpDown = 0            → counter starts counting down

After another 50 ns:
  UpDown = 1            → counter starts counting up again

After another 50 ns:
  Reset = 1              → counter is reset

After another 10 ns:
  Reset = 0

After another 20 ns:
  $finish is called, simulation ends
```

The testbench does not include any assertions or automatic pass/fail checking — it simply drives the clock, reset, and direction signals and lets you observe `Count` on the waveform to confirm the behavior visually.

## 10. Simulation Results

![16-Bit Up/Down Counter Simulation](https://raw.githubusercontent.com/VASUDEVARAO-SANKARAPU/UP_DOWN-COUNTER-USING-VERILOG/refs/heads/main/images/timing_up_D.jpeg)

From the waveform:

- `Clock` toggles continuously at a fixed rate, consistent with the `#5` clock generation in the testbench.
- `Reset` starts high and then drops low early in the simulation, matching the initial reset pulse.
- `Count[15:0]` is visible stepping up through values like `0000`, `0001`, `0003`, `0005` while `UpDown` is high, consistent with the up-counting phase.
- Later in the trace, `Count` is seen decreasing (values such as `0004`, `0002`, `0001`) which lines up with the point where the testbench sets `UpDown = 0`.
- `Count` then increases again, consistent with `UpDown` being set back to `1`.
- A second `Reset` pulse is visible later in the waveform, after which `Count` returns to `0000` and starts counting up again.

The waveform confirms that `Count` changes direction in response to `UpDown` and returns to `0000` whenever `Reset` is applied, matching the logic in `updown.v`. The waveform capture doesn't run long enough to show the counter actually reaching the `FFFF`/`0000` wrap-around boundary, so that specific behavior is based on the code rather than something directly visible in this particular trace.

## 11. RTL / Elaborated Schematic

![16-Bit Up/Down Counter RTL Schematic](https://raw.githubusercontent.com/VASUDEVARAO-SANKARAPU/UP_DOWN-COUNTER-USING-VERILOG/refs/heads/main/images/scheamtic_up_D.jpeg)

This is Vivado's elaborated design view — it shows the generic RTL hardware structure inferred from the source code before any technology mapping, not a physical circuit layout.

A few things worth noting about this particular screenshot, to keep the description accurate:

- The schematic viewer displays the warning **"Elaborated Design is out-of-date due to errors in elaboration. Please correct these errors and try again."** at the top, so this view should be treated as a stale/cached elaboration rather than a confirmed clean one.
- The visible structure in the screenshot — a 4-bit register (`counter_down_reg[3:0]`), a subtractor block (`RTL_SUB`), and ports named `clk`, `reset`, and `counter[3:0]` — does not match the actual 16-bit `UpDownCounter` module's port names (`Clock`, `Reset`, `UpDown`, `Count[15:0]`) or its up/down behavior. This suggests the schematic reflects an older or different version of the elaboration rather than the current `updown.v` source.
- What can still be said generally about this kind of elaborated view: it would normally show a register block for the counter output, driven by the clock and reset connections, with combinational logic feeding it back based on the current count and control input — but for this specific screenshot, the exact structure of the current 16-bit design isn't reliably confirmed due to the out-of-date warning.

## 12. Tools and Technologies

- Verilog HDL
- Xilinx Vivado
- RTL Elaboration
- Behavioral Simulation
- Verilog Testbench

No FPGA hardware implementation was performed — this project is demonstrated purely through RTL elaboration and behavioral simulation.

## 13. Project Files

| File | Description |
|------|--------------|
| `updown.v` | Main 16-bit up/down counter design |
| `updown_tb.v` | Testbench used to simulate the counter |
| `images/scheamtic_up_D.jpeg` | Elaborated RTL schematic from Vivado |
| `images/timing_up_D.jpeg` | Behavioral simulation waveform |
| `README.md` | Project documentation |

## 14. How to Run the Project in Vivado

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Add `updown.v` as the design source.
4. Add `updown_tb.v` as the simulation source.
5. Select `UpDownCounterTestbench` as the simulation top module if Vivado doesn't select it automatically.
6. Run **Behavioral Simulation** from the Flow Navigator.
7. Add `Clock`, `Reset`, `UpDown`, and `Count` to the waveform window if they aren't already listed.
8. Observe how `Count` changes direction based on `UpDown` and resets to zero when `Reset` is applied.

## 15. Learning Outcomes

- Designing a synchronous counter in Verilog
- Understanding positive-edge-triggered sequential logic
- Implementing a synchronous reset inside a clocked always block
- Adding direction control (up/down) to a counter
- Explicitly handling maximum and minimum counter boundary values
- Writing a basic Verilog testbench with a stimulus sequence
- Generating a clock signal in simulation
- Reading and interpreting timing waveforms
- Getting a first look at how Vivado represents RTL code as an elaborated schematic, including recognizing when an elaboration view is out-of-date

## 16. Possible Future Improvements

These are potential extensions, not part of the current implementation:

- Parameterized counter width instead of a fixed 16 bits
- Programmable counting limits instead of fixed `0000`/`FFFF` boundaries
- A clock-enable input to pause counting without disabling the clock
- Seven-segment display output for the count value
- FPGA board implementation and hardware testing
- Additional control modes (e.g., load a specific starting value)
- Separate overflow/underflow flag outputs

## 17. Conclusion

This project demonstrates a basic but important sequential digital-design concept — a synchronous counter that can count in either direction and handle its own boundary conditions explicitly. Working through the RTL code, the testbench, and the simulation waveform helped reinforce how a clocked `always` block, non-blocking assignments, and simple conditional checks combine to build a controllable counter in Verilog.
