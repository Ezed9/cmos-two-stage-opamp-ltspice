# CMOS Two-Stage Operational Amplifier — Transistor-Level Design & SPICE Analysis

A transistor-level design and full characterization of a conventional two-stage CMOS operational amplifier, implemented using **Level-1 MOSFET models** and analyzed through DC, AC, and transient SPICE simulation.

---

## Overview

This project implements a two-stage CMOS op-amp at the transistor level — the canonical analog IC building block covering differential amplification, current-mirror biasing, Miller frequency compensation, and feedback stability. The complete simulation workflow covers operating-point extraction, Bode plot generation, step-response measurement, compensation trade-off analysis, and design optimization.

**Target application:** General-purpose analog signal processing, voltage buffering, comparator front-end, or sensor interface in a low-power embedded system.

---

## Circuit Architecture

```
         VDD = 1.8 V
              │
         ┌────┴────┐
         │   M5    │  PMOS tail current source  (Ibias = 20 µA)
         └────┬────┘
              │ VCS = 1.50 V
    ┌─────────┴──────────┐
    │                    │
Vin+ ─── M1 (PMOS) ─── Vd1 ──── M3 ─── GND  (diode-connected NMOS)
                                  │
Vin- ─── M2 (PMOS) ── Vout1 ─── M4 ─── GND  (mirror NMOS active load)
                          │
                     [Rz=2.5kΩ]──[Cc=5pF]──┐
                          │                  │
                     M6 Gate            M6 Drain = Vout
                     (NMOS 2nd stage)        │
                                        M7 (PMOS load) ─── VDD
                                             │
                                           CL=10pF ─── GND
```

### Key Design Blocks

| Block | Devices | Function |
|---|---|---|
| Differential input pair | M1, M2 (PMOS) | Converts differential Vin to first-stage current |
| Current-mirror active load | M3, M4 (NMOS) | Converts differential current to single-ended voltage |
| Tail current source | M5 (PMOS) | Sets total diff-pair bias current (20 µA) |
| Second gain stage | M6 (NMOS) | Common-source amplifier, second gain pole |
| Second-stage load | M7 (PMOS) | Current-source load, mirrors from M5 |
| Compensation | Cc = 5 pF | Miller capacitor: splits poles, stabilizes loop |
| Nulling resistor | Rz = 2.5 kΩ | Eliminates RHP zero from Cc feedforward path |

---

## Simulation Environment

| Item | Detail |
|---|---|
| SPICE Schematic | LTspice XVII `.asc` schematic — [`schematic/two_stage_opamp.asc`](schematic/two_stage_opamp.asc) |
| SPICE Netlist | LTspice XVII compatible — [`simulations/two_stage_opamp.sp`](simulations/two_stage_opamp.sp) |
| Simulation Script | Python/numpy analytical Level-1 SPICE — [`simulations/simulate_opamp.py`](simulations/simulate_opamp.py) |
| MOSFET Model | Level-1, educational 0.5 µm CMOS |
| Supply Voltage | 1.8 V |
| Common-mode input | 0.5 V |
| Load capacitance | 10 pF |

**MOSFET Level-1 Parameters:**

| Parameter | NMOS | PMOS |
|---|---|---|
| Vt0 | 0.70 V | −0.80 V |
| µ·Cox (Kp) | 110 µA/V² | 50 µA/V² |
| λ | 0.04 V⁻¹ | 0.05 V⁻¹ |
| L (all) | 0.5 µm | 0.5 µm |

---

## Transistor Sizing

All channel lengths L = 0.5 µm.

| Device | Type | Role | W (µm) | W/L | Id (µA) | Vov (V) |
|---|---|---|---|---|---|---|
| M1, M2 | PMOS | Differential input pair | 5.00 | 10.00 | 10.0 | 0.20 |
| M3, M4 | NMOS | Current-mirror active load | 2.27 | 4.55 | 10.0 | 0.20 |
| M5 | PMOS | Tail current source | 4.44 | 8.89 | 20.0 | 0.30 |
| M6 | NMOS | Second-stage CS amplifier | 9.09 | 18.18 | 40.0 | 0.20 |
| M7 | PMOS | Second-stage current load | 8.89 | 17.78 | 40.0 | 0.30 |

---

## Simulation Results

### DC Operating Point

| Node / Parameter | Value |
|---|---|
| VDD | 1.800 V |
| Common-source node (VCS) | 1.500 V |
| Interstage node (Vd1 = Vout1) | 0.900 V |
| Quiescent output (Vout,q) | 0.900 V |
| Tail current Id5 | 20.0 µA |
| Diff-pair current Id1 = Id2 | 10.0 µA each |
| Second-stage current Id6 = Id7 | 40.0 µA |
| Total supply current | 60.0 µA |

![DC Operating Point](results/dc_operating_point.png)

---

### DC Sweep — Vout vs Differential Input

![DC Sweep](results/dc_sweep.png)

The transfer curve shows the high-gain linear region (slope = open-loop gain) and rail-to-rail output swing from 0 V to 1.8 V.

---

### AC Analysis — Open-Loop Bode Plot (Cc = 5 pF, Rz = 2.5 kΩ)

| Parameter | Simulated Value |
|---|---:|
| Supply Voltage (VDD) | 1.8 V |
| DC Open-Loop Gain | **81.8 dB** (12,346 V/V) |
| Unity-Gain Bandwidth (GBW) | **3.183 MHz** |
| Phase Margin | **63.4°** |
| Dominant Pole (fp1) | **254 Hz** |
| Second Pole (fp2) | **6.357 MHz** |
| Static Power | **108.0 µW** |
| Slew Rate | **4.00 V/µs** |
| Miller Cap (Cc) | 5 pF |
| Nulling Resistor (Rz) | 2.5 kΩ |
| Load Capacitance (CL) | 10 pF |

![AC Gain and Phase](results/ac_gain_phase.png)

---

### Transient Analysis — Unity-Gain Follower, 50 mV Step

| Parameter | Value |
|---|---:|
| Input step | 50 mV |
| 2% settling time | 0.196 µs |
| Slew rate (Ibias/Cc) | 4.00 V/µs |

![Transient Response](results/transient_response.png)

---

## Compensation Study

Five values of Cc were simulated. With nulling resistor Rz = 1/gm6, the RHP zero is eliminated and the phase response is governed by the two poles only.

| Cc (pF) | fp1 (Hz) | GBW (MHz) | fp2 (MHz) | Phase Margin (°) | SR (V/µs) |
|---|---|---|---|---|---|
| 1 | 1249 | 15.92 | 6.36 | 21.8 | 20.00 |
| 2 | 632 | 7.96 | 6.36 | 38.6 | 10.00 |
| 3 | 423 | 5.31 | 6.36 | 50.2 | 6.67 |
| **5** | **254** | **3.18** | **6.36** | **63.4** | **4.00** |
| 8 | 159 | 1.99 | 6.36 | 72.6 | 2.50 |

**Selected: Cc = 5 pF** — achieves PM > 60° (industry standard for robust stability) with 3.18 MHz GBW.

![Compensation Comparison](results/compensation_comparison.png)

**Key insight:** Larger Cc reduces GBW (GBW = gm1 / 2π·Cc) but improves PM. The nulling resistor Rz = 1/gm6 = 2.5 kΩ eliminates the RHP feedforward zero, which was the dominant PM-degrading mechanism before optimization.

---

## Optimization

### Before → After

| Parameter | Before (Cc=3pF, no Rz) | After (Cc=5pF, Rz=2.5kΩ) | Change |
|---|---|---|---|
| GBW | 5.305 MHz | 3.183 MHz | −40% |
| Phase Margin | 36.1° | 63.4° | **+27.3°** |
| Slew Rate | 6.67 V/µs | 4.00 V/µs | −40% |
| Power | 108.0 µW | 108.0 µW | Unchanged |

**What changed:** Adding the nulling resistor (Rz = 1/gm6 = 2.5 kΩ) eliminates the RHP zero that previously subtracted 30°+ from the phase margin. Increasing Cc from 3 pF to 5 pF brings PM above 60°, at the cost of a 40% reduction in GBW — a standard gain-bandwidth stability trade-off.

**Why this design is preferable:** A PM of 63.4° provides robust closed-loop stability with adequate gain and speed margins. The 36.1° PM of the uncompensated variant would result in ringing and potential instability across process corners.

---

## Engineering Trade-offs

| Trade-off | Analysis |
|---|---|
| **Gain vs Bandwidth** | DC gain = 81.8 dB achievable because Rout1 and Rout2 are large (kΩ–MΩ). Longer L would increase gain but reduce gm, cutting GBW. |
| **Bandwidth vs Stability** | GBW = gm1/Cc — larger Cc = lower GBW = better PM. Selected Cc=5pF balances both. |
| **Power vs Performance** | SR = Ibias/Cc. Doubling Ibias doubles SR but doubles power. The 4 V/µs SR at 108 µW is adequate for most sensor-interface applications. |
| **RHP Zero** | Cc feedforward creates an RHP zero at fz = gm6/(2π·Cc) which adds negative phase. Rz=1/gm6 cancels this with zero power penalty. |
| **PMOS vs NMOS Input** | PMOS diff pair allows Vicm to include lower supply rail (0.5 V at 1.8V supply). NMOS input pair would restrict Vicm to upper half of supply. |

---

## Repository Structure

```
cmos-two-stage-opamp-ltspice/
├── README.md
├── schematic/
│   └── two_stage_opamp.asc          ← LTspice XVII schematic
├── simulations/
│   ├── two_stage_opamp.sp           ← SPICE netlist (LTspice compatible)
│   └── simulate_opamp.py            ← Python analytical simulation script
├── results/
│   ├── sim_metrics.json             ← All simulated values (machine-readable)
│   ├── dc_operating_point.png       ← Bias currents and node voltages
│   ├── dc_sweep.png                 ← Vout vs differential input
│   ├── ac_gain_phase.png            ← Bode plot (gain + phase)
│   ├── transient_response.png       ← Step response (unity-gain follower)
│   └── compensation_comparison.png  ← Cc sweep comparison
└── docs/
    └── design_notes.md              ← Detailed design derivation and notes
```

---

## How to Run

### Python simulation (any platform)
```bash
pip install numpy matplotlib
python3 simulations/simulate_opamp.py
# Outputs: 5 PNG plots + sim_metrics.json in results/
```

### LTspice XVII
1. Open `simulations/two_stage_opamp.sp` (File → Open)
2. Uncomment the desired simulation command (`.op`, `.ac`, `.tran`, or `.dc`)
3. Run (F9) and probe signals with the waveform viewer
4. Cross-reference with `docs/design_notes.md` for expected values

---

## References

- Razavi, B. *Design of Analog CMOS Integrated Circuits*, 2nd Ed., McGraw-Hill, 2017.
- Sedra, A. & Smith, K. *Microelectronic Circuits*, 7th Ed., Oxford University Press, 2015.
- Choudhury, D.R. *Modern Control Engineering*, Prentice Hall.
- Weste, N. & Harris, D. *CMOS VLSI Design*, 4th Ed., Addison-Wesley, 2011.
- Gray, P., Hurst, P., Lewis, S. & Meyer, R. *Analysis and Design of Analog Integrated Circuits*, 5th Ed., Wiley, 2009.

---

*Designed and simulated by Nishit Baishya — B.Tech ECE, NIT Silchar*
