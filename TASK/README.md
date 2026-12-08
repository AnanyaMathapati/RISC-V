# TASK 22: Programmable Clock Divider – VSDBabySoC

**Topic:** Architecture  
**Design:** Programmable Clock Divider  
**Platform:** VSDBabySoC  
**HDL:** Verilog  
**Simulation:** Icarus Verilog  
**Waveform Viewer:** GTKWave

---

## 1. Objective

The objective of this task is to design and integrate a programmable clock divider between the PLL and the RISC-V processor core in the VSDBabySoC architecture.

The clock divider supports three selectable operating modes using a 2-bit selection input, `div_sel[1:0]`:

| `div_sel[1:0]` | Operating mode | Division ratio |
|---|---|---|
| `2'b00` | Original PLL clock | /1 |
| `2'b01` | Divide-by-2 clock | /2 |
| `2'b10` | Divide-by-4 clock | /4 |
| `2'b11` | Reserved | Not used |

The selected clock is supplied to the RISC-V processor core as `core_clk`.

The design is verified through baseline and modified pre-synthesis simulations. The expected clock periods are calculated manually and compared with the GTKWave simulation results.

## 2. Hand-Drawn Architecture Diagram

![Hand-drawn Architecture Diagram](images/SOC_5.jpeg)
**Figure 1.** Hand-drawn architecture showing the integration of the programmable clock divider between the PLL and the RISC-V processor core.

### Architecture explanation

The reference clock (`REF`) is supplied to the PLL, which generates the PLL clock (`pll_clk`).

The generated clock is connected to the programmable clock divider. The divider receives:

- `pll_clk` – input clock from the PLL
- `reset` – reset control
- `div_sel[1:0]` – clock division selection

Depending on the selected mode, the divider generates `core_clk`, which drives the RISC-V processor core.

The processor generates a 10-bit digital output bus, `RV_TO_DAC[9:0]`, which is supplied to the DAC. The DAC converts this digital value into an analog output voltage, `OUT`, using its reference voltages `VREFH` and `VREFL`.

**Modified clock path:**

`REF → PLL → Programmable Clock Divider → RISC-V Core`

**Data path:**

`RISC-V Core → RV_TO_DAC[9:0] → DAC → OUT`

## 3. Hand-Drawn Prediction and Calculations

![Reference Clock and PLL Calculations](images/SOC_6.jpeg)
**Figure 2.** Hand calculations for the reference clock and PLL output period.

### 3.1 Reference clock

The testbench generates the reference clock with a period of:

\[
T_{REF}=200\,ns
\]

### 3.2 PLL clock

The PLL simulation model generates a clock with a period of:

\[
T_{PLL}=\frac{T_{REF}}{8}
\]

\[
T_{PLL}=\frac{200}{8}=25\,ns
\]

Therefore, the PLL clock frequency is:

\[
f_{PLL}=\frac{1}{25\,ns}=40\,MHz
\]

### 3.3 Expected clock divider output

The output period of a frequency divider is:

\[
T_{OUT}=N\times T_{IN}
\]

The output frequency is:

\[
f_{OUT}=\frac{f_{IN}}{N}
\]

| Mode | Calculation | Expected period | Expected frequency |
|---|---|---:|---:|
| /1 | \(1\times25\) | 25 ns | 40 MHz |
| /2 | \(2\times25\) | 50 ns | 20 MHz |
| /4 | \(4\times25\) | 100 ns | 10 MHz |

![Clock Waveform Predictions](images/SOC_7.jpeg)

**Figure 3.** Hand-drawn expected waveforms for divide-by-1, divide-by-2 and divide-by-4 modes.

### Prediction summary

- **Divide-by-1:** The output clock follows the PLL clock directly.
- **Divide-by-2:** The output frequency is half the PLL frequency.
- **Divide-by-4:** The output frequency is one-fourth of the PLL frequency.

These calculated values are used as reference values during simulation verification.

## 4. RTL Implementation

### 4.1 Modified design architecture

The programmable clock divider is implemented as a separate Verilog module and instantiated in the VSDBabySoC top-level module.

![Clock Period and Frequency Calculations](images/SOC_8.jpeg)

**Figure 4.** Calculated output clock periods and frequencies.

**Module:** `clock_divider.v`

The module uses the following signals:

| Signal | Description |
|---|---|
| `pll_clk` | PLL-generated input clock |
| `reset` | Reset signal |
| `div_sel[1:0]` | Clock division selection |
| `core_clk` | Selected clock output |

### 4.2 Divide-by-2 implementation

A flip-flop toggles its output on every positive edge of `pll_clk`.

One complete output clock cycle requires two input clock cycles.

Therefore:

\[
f_{div2}=\frac{f_{PLL}}{2}
\]

### 4.3 Divide-by-4 implementation

A counter-based toggle mechanism is used to generate the divide-by-4 clock.

The counter alternates between its two states. The divide-by-4 output toggles after every two positive edges of the PLL clock.

Therefore:

\[
f_{div4}=\frac{f_{PLL}}{4}
\]

### 4.4 Clock selection

A two-bit register, `mode_reg`, stores the selected operating mode while reset is asserted.

The clock selection logic generates `core_clk` according to the stored mode:

- `00` selects `pll_clk`.
- `01` selects `div2_clk`.
- `10` selects `div4_clk`.
- `11` drives the output low.

The selection is captured during reset and remains stable during normal operation in this implementation.

### 4.5 Modified and Source Files

The programmable clock divider implementation is organized into separate Verilog modules, testbenches and simulation scripts.

**A. Main RTL Design Files**

| File | Description |
|---|---|
| [clock_divider.v](src/module/clock_divider.v) | Implements selectable divide-by-1, divide-by-2 and divide-by-4 clock generation |
| [vsdbabysoc.v](src/module/vsdbabysoc.v) | Modified VSDBabySoC top-level module with programmable clock divider integration |
| [vsdbabysoc_baseline.v](src/module/vsdbabysoc_baseline.v) | Original VSDBabySoC top-level module retained for baseline comparison |
| [rvmyth.tlv](src/module/rvmyth.tlv) | RISC-V processor source in TL-Verilog |
| [avsdpll.v](src/module/avsdpll.v) | PLL behavioural model |
| [avsddac.v](src/module/avsddac.v) | DAC behavioural model |
| [clk_gate.v](src/module/clk_gate.v) | Clock gating module |

**B. Testbench Files**

| File | Description |
|---|---|
| [testbench.v](src/module/testbench.v) | Modified testbench for testing all three programmable clock divider modes |
| [baseline_testbench.v](src/module/baseline_testbench.v) | Baseline testbench for the original VSDBabySoC design |

**C. Simulation Scripts**

| Script | Description |
|---|---|
| [run_baseline.sh](scripts/run_baseline.sh) | Compiles and executes the original baseline simulation |
| [run_pre_synth.sh](scripts/run_pre_synth.sh) | Compiles and executes the modified pre-synthesis simulation |

**D. Simulation and Timing Support Files**

- [Synthesis SDC](src/sdc/vsdbabysoc_synthesis.sdc)
- [Layout SDC](src/sdc/vsdbabysoc_layout.sdc)
- [Yosys synthesis script](src/script/yosys.ys)
- [Simulation include files](src/include/)

All source files, testbenches and scripts are maintained separately in the repository for reproducibility and inspection.

### 4.6 Testbench Implementation

The modified testbench is implemented in `src/module/testbench.v`.

The testbench verifies all three clock divider configurations by changing `div_sel` while reset is asserted.

**Clock Divider Test Configuration**

| Test case | div_sel | Division ratio | Expected period |
|---|---|---|---|
| Mode 1 | 2'b00 | /1 | 25 ns |
| Mode 2 | 2'b01 | /2 | 50 ns |
| Mode 3 | 2'b10 | /4 | 100 ns |

**Testbench Stimulus Sequence**

1. Initialize the input signals and assert reset.
2. Select divide-by-1 mode and release reset.
3. Run the simulation and observe `core_clk`.
4. Assert reset and select divide-by-2 mode.
5. Release reset and observe the divided clock.
6. Repeat the procedure for divide-by-4 mode.
7. Capture the complete simulation waveform in a VCD file.

**Testbench source:** [testbench.v](src/module/testbench.v)

**Baseline testbench:** [baseline_testbench.v](src/module/baseline_testbench.v)

The testbench also observes the PLL clock, selected core clock, reset, digital DAC input and analog DAC output.

## 5. Simulation Setup and Commands

### 5.1 Tools used

| Tool | Purpose |
|---|---|
| Icarus Verilog | Verilog compilation and simulation |
| VVP | Simulation execution |
| GTKWave | VCD waveform analysis |
| Bash | Simulation automation scripts |

### 5.2 Baseline simulation

The original VSDBabySoC design is simulated before introducing the programmable clock divider.

Run:

```bash
./scripts/run_baseline.sh
```

The simulation generates:

```text
output/baseline_sim/baseline_sim.vcd
```

Open the waveform using:

```bash
gtkwave output/baseline_sim/baseline_sim.vcd
```

### 5.3 Modified pre-synthesis simulation

Run:

```bash
./scripts/run_pre_synth.sh
```

The simulation generates:

```text
output/pre_synth_sim/pre_synth_sim.vcd
```

Open the waveform using:

```bash
gtkwave output/pre_synth_sim/pre_synth_sim.vcd
```

The modified testbench applies the three division configurations. The selection input is changed during reset before normal operation resumes.

| Test configuration | `div_sel` | Expected `core_clk` period |
|---|---|---:|
| Mode 1 | `00` | 25 ns |
| Mode 2 | `01` | 50 ns |
| Mode 3 | `10` | 100 ns |


### 5.4 Simulation Automation Scripts

Two shell scripts are provided to reproduce the simulations.

**1. Baseline Simulation**

```bash
chmod +x scripts/run_baseline.sh
./scripts/run_baseline.sh
```

This script compiles the original VSDBabySoC design using Icarus Verilog and generates the baseline VCD waveform.

**2. Modified Pre-Synthesis Simulation**

```bash
chmod +x scripts/run_pre_synth.sh
./scripts/run_pre_synth.sh
```

This script compiles the modified VSDBabySoC design, including the programmable clock divider, and executes the testbench.

**3. Waveform Inspection**

```bash
gtkwave output/baseline_sim/baseline_sim.vcd
```

```bash
gtkwave output/pre_synth_sim/pre_synth_sim.vcd
```

The generated VCD files can be inspected using GTKWave to compare the baseline and modified clock behaviour.

**Simulation scripts:**
- [Baseline simulation script](scripts/run_baseline.sh)
- [Modified simulation script](scripts/run_pre_synth.sh)

## 6. Simulation Results – Baseline

![Baseline Simulation](images/screenshots/SOC_1.jpeg)

**Figure 4.** Baseline pre-synthesis simulation showing the original VSDBabySoC signals.

The baseline waveform is used to observe the original design before the clock divider is introduced.

The following signals are examined:

- `REF` – reference clock.
- `CLK` – original PLL/core clock.
- `reset` – reset signal.
- `RV_TO_DAC[9:0]` – digital data supplied to the DAC.
- `OUT` – analog DAC output.

The baseline simulation provides the reference behaviour for comparison with the modified design.

## 7. Simulation Results – Modified Design

### 7.1 Divide-by-1 mode

![Divide by 1](images/screenshots/SOC_2.jpeg)

**Figure 5.** Modified design waveform with `div_sel = 2'b00`.

In this configuration, the original PLL clock is selected directly.

\[
T_{core}=25\,ns
\]

\[
f_{core}=40\,MHz
\]

The `core_clk` waveform follows the `pll_clk` waveform.

### 7.2 Divide-by-2 mode

![Divide by 2](images/screenshots/SOC_3.jpeg)

**Figure 6.** Modified design waveform with `div_sel = 2'b01`.

In this configuration, the divide-by-2 clock is selected.

\[
T_{core}=2\times25=50\,ns
\]

\[
f_{core}=20\,MHz
\]

The output clock period is twice the PLL clock period.

### 7.3 Divide-by-4 mode

![Divide by 4](images/screenshots/SOC_4.jpeg)
**Figure 7.** Modified design waveform with `div_sel = 2'b10`.

In this configuration, the divide-by-4 clock is selected.

\[
T_{core}=4\times25=100\,ns
\]

\[
f_{core}=10\,MHz
\]

The output clock period is four times the PLL clock period.

### 7.4 Simulation comparison

| Mode | Expected period | Observed behaviour | Result |
|---|---:|---|---|
| /1 | 25 ns | `core_clk` follows `pll_clk` | Verified |
| /2 | 50 ns | Half-frequency clock | Verified |
| /4 | 100 ns | Quarter-frequency clock | Verified |

The simulation waveforms demonstrate the expected frequency division for all three supported configurations.

## 8. DAC Output Behaviour

The RISC-V processor generates the digital bus `RV_TO_DAC[9:0]`, which is connected to the DAC.

The DAC converts the digital input into an analog voltage according to the reference voltages.

For an ideal 10-bit DAC:

\[
V_{OUT}=V_{REFL}+
\frac{D}{1023}(V_{REFH}-V_{REFL})
\]

Where:

- \(D\) is the 10-bit digital input value.
- \(V_{REFH}\) is the upper reference voltage.
- \(V_{REFL}\) is the lower reference voltage.

Reducing the processor clock frequency increases the real-time duration required to execute a given number of instructions.

Therefore, the DAC input updates generally occur less frequently in the slower clock modes.

**Important:** The exact DAC output waveform period depends on the processor instruction sequence and the points at which `RV_TO_DAC[9:0]` changes. It is not necessarily equal to the core clock period.

## 9. Architecture Questions and Answers

![Architecture Questions and Answers](images/SOC_9.jpeg)

**Figure 8.** Handwritten answers covering clock safety, generated-clock constraints and clock switching glitches.

### 9.1 Is a flip-flop-divided clock safe to use as a clock?

A flip-flop can generate a divided clock, but its output is not automatically safe for use as a clock in a complete physical design.

Proper clock-tree synthesis, timing constraints, clock routing and clock-domain considerations are required.

A simple combinational mux between clock sources can introduce glitches or unwanted clock edges.

A dedicated glitch-free clock mux or a clock-enable-based architecture is generally preferred.

### 9.2 What changes are required in the SDC?

The divided clocks must be described as generated clocks in the timing constraints.

The SDC command used for this purpose is:

```tcl
create_generated_clock
```

An illustrative divide-by-2 constraint is:

```tcl
create_generated_clock \
    -name core_clk_div2 \
    -source [get_pins <PLL_OUTPUT_PIN>] \
    -divide_by 2 \
    [get_pins <DIV2_OUTPUT_PIN>]
```

An illustrative divide-by-4 constraint is:

```tcl
create_generated_clock \
    -name core_clk_div4 \
    -source [get_pins <PLL_OUTPUT_PIN>] \
    -divide_by 4 \
    [get_pins <DIV4_OUTPUT_PIN>]
```

The actual pin paths must be obtained from the synthesized netlist. These examples are templates, not verified executable constraints for the current netlist.

The divide-by-1 mode continues to use the original PLL clock.

### 9.3 What happens if `div_sel` changes while the clock is running?

If the clock selection changes while the design is operating, a combinational clock mux may switch between clock sources at an unsafe instant.

Possible effects include:

- Short or spurious clock pulses.
- Missing clock edges.
- Additional clock edges.
- Incorrect sequential operation in the processor.

**Prevention:**

- Change the clock selection only during reset or while the clock is safely stopped.
- Use a glitch-free clock multiplexer.
- Consider a clock-enable architecture when a separate clock is not required.

In this implementation, the selection is captured during reset and held stable during normal operation.

## 10. Conclusion

The programmable clock divider was integrated between the PLL and the RISC-V processor core, supporting divide-by-1, divide-by-2 and divide-by-4 modes. The manually predicted clock periods of 25 ns, 50 ns and 100 ns were compared against the measured simulation results. The DAC output behaviour was analysed based on changes in the RV_TO_DAC[9:0] bus and processor execution timing. The task demonstrated clock division, clock selection, generated-clock constraints and the importance of glitch-free clock switching.
---

## 11. Repository Structure

```text
VSDBabySoC/
│
├── src/
│   ├── module/
│   │   ├── clock_divider.v
│   │   ├── vsdbabysoc.v
│   │   ├── vsdbabysoc_baseline.v
│   │   ├── testbench.v
│   │   └── baseline_testbench.v
│   │
│   ├── sdc/
│   │   ├── vsdbabysoc_synthesis.sdc
│   │   └── vsdbabysoc_layout.sdc
│   │
│   └── layout_conf/
│
├── scripts/
│   ├── run_baseline.sh
│   └── run_pre_synth.sh
│
├── output/
│   ├── baseline_sim/
│   │   └── baseline_sim.vcd
│   │
│   └── pre_synth_sim/
│       └── pre_synth_sim.vcd
│
├── screenshots/
│   ├── 01_baseline_waveform.png
│   ├── 02_divide_by_1.png
│   ├── 03_divide_by_2.png
│   └── 04_divide_by_4.png
│
├── images/
│   ├── 01_architecture_diagram.jpg
│   ├── 02_clock_calculations.jpg
│   ├── 03_clock_waveform_predictions.jpg
│   └── 05_architecture_answers.jpg
│
└── README.md
```

## 12. References

- [VSDBabySoC – Original Verilog Source](https://github.com/manili/VSDBabySoC)
- [SFAL VSD SoC Journey – VSDBabySoC Project](https://github.com/hemanthkumardm/SFAL-VSD-SoC-Journey/tree/main/12.%20VSDBabySoC%20Project)
- Icarus Verilog documentation
- GTKWave documentation

