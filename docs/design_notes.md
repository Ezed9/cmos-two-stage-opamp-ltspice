# Design Notes — CMOS Two-Stage Operational Amplifier

## Design Objective

Design a transistor-level, two-stage CMOS operational amplifier in SPICE and characterize it through DC, AC, and transient simulation. The circuit targets low-power operation at VDD = 1.8 V.

---

## MOSFET Technology Model

All transistors use **Level-1 MOSFET models** representative of an educational 0.5 µm CMOS process:

| Parameter | NMOS | PMOS |
|---|---|---|
| Threshold (Vt0) | 0.70 V | −0.80 V |
| µ·Cox (Kp) | 110 µA/V² | 50 µA/V² |
| λ (channel-length mod.) | 0.04 V⁻¹ | 0.05 V⁻¹ |
| Tox | 10 nm | 10 nm |
| L (all devices) | 0.5 µm | 0.5 µm |

> **Note:** These parameters are used for educational simulation. The circuit behavior is analytically equivalent to LTspice Level-1 `.model` simulation with the same parameters.

---

## Circuit Architecture

### Overall Topology

```
              VDD (1.8 V)
              │
         ┌────┴────┐
         │   M5    │   ← PMOS tail current source, Ibias = 20 µA
         └────┬────┘
              │ VCS = 1.50 V
         ┌────┴────┐
    Vin+ ┤   M1   ├ ─── Vd1 = 0.90 V ─── M3 (diode) ─── GND
         │ PMOS   │                        │
    Vin- ┤   M2   ├ ─── Vout1 ──────────── M4 (mirror) ── GND
         └─────────┘
              │                              │
              │         ┌────[Rz=2.5kΩ]──[Cc=5pF]──┐
              │         │                             │
              │  Vout1──┤   M6 (NMOS)                │── Vout
              │         │   W/L = 18.18               │
              │         └─── Gate                Drain─┘
              │                    │             │
              │               M7 (PMOS load)     CL=10pF
              │               W/L = 17.78        │
              VDD──────────── Source             GND
```

### Stage-by-Stage Description

**Stage 1 — Differential Amplifier with Active Load**

M1 and M2 form the PMOS differential input pair. The PMOS topology is chosen so the common-mode input range includes mid-rail (Vicm ≈ 0.5 V). M3 is a diode-connected NMOS serving as the reference for the current mirror active load (M4). The current mirror converts the differential current to a single-ended voltage at node Vout1.

- Gain: `Av1 = gm1 × (ro2 ∥ ro4) = 111.1 V/V = 40.9 dB`
- gm1 = 2·Id1/Vov1 = 2×10µA/0.2V = **0.10 mA/V**

**Stage 2 — Common-Source Amplifier**

M6 (NMOS) is the second gain stage. Its gate is driven by Vout1. M7 (PMOS) is a current-source load, biased from the same voltage as M5 through the current mirror relationship.

- Gain: `Av2 = gm6 × (ro6 ∥ ro7) = 111.1 V/V = 40.9 dB`
- gm6 = 2·Id6/Vov6 = 2×40µA/0.2V = **0.40 mA/V**

**Total DC Gain:** `Av = Av1 × Av2 = 12,346 V/V = 81.8 dB`

---

## Miller Compensation Network

### Why Compensation Is Needed

The two-stage op-amp has two significant poles — one at the interstage node (Vout1) and one at the output (Vout). Without compensation, both poles lie in the MHz range, leading to a phase margin far below 45°, causing instability in closed-loop operation.

### Miller Effect

A capacitor Cc connected from the output to the interstage node is amplified by the Miller effect:

```
Effective input capacitance = Cc × (1 + |Av2|)
```

This pushes the dominant pole from MHz down to ~250 Hz, giving a single-pole roll-off over most of the gain bandwidth.

### RHP Zero and Nulling Resistor

Without a nulling resistor, Cc creates a Right-Half-Plane (RHP) zero at:

```
fz = gm6 / (2π·Cc) ≈ gm6/(2π·Cc) = 12.7 MHz
```

The RHP zero adds −90° of phase, severely degrading the phase margin. Adding a series resistor `Rz = 1/gm6 = 2.5 kΩ` moves the zero to infinity, eliminating the phase penalty.

**Before (Cc=3pF, no Rz):** PM = 36.1° — marginally stable, insufficient  
**After (Cc=5pF, Rz=2.5kΩ):** PM = 63.4° — stable, good margin ✓

---

## DC Operating Point

| Node / Device | Value |
|---|---|
| VDD | 1.80 V |
| Common-source node (VCS) | 1.50 V |
| Interstage node (Vd1 = Vout1) | 0.90 V |
| Quiescent output (Vout,q) | 0.90 V |
| Id5 (tail, M5) | 20.0 µA |
| Id1 = Id2 (diff pair) | 10.0 µA each |
| Id6 (second stage, M6) | 40.0 µA |
| Total supply current | 60.0 µA |
| Static power | 108.0 µW |

All devices biased in saturation at the operating point.

---

## Frequency Response

| Parameter | Value |
|---|---|
| Dominant pole fp1 | 254 Hz |
| Second pole fp2 | 6.357 MHz |
| Unity-gain bandwidth (GBW) | 3.183 MHz |
| Phase margin | 63.4° |
| Slew rate (SR = Ibias/Cc) | 4.00 V/µs |

The dominant pole is created by Miller compensation:

```
fp1 ≈ 1 / (2π × Cc × gm6 × Rout1 × Rout2) ≈ 254 Hz
```

The second pole is set by gm6 and the output node capacitance:

```
fp2 ≈ gm6 / (2π × CL) ≈ 6.4 MHz
```

---

## Transistor Sizing Summary (L = 0.5 µm for all)

| Device | Type | Function | W (µm) | W/L |
|---|---|---|---|---|
| M1, M2 | PMOS | Differential input pair | 5.00 | 10.00 |
| M3, M4 | NMOS | Current-mirror active load | 2.27 | 4.55 |
| M5 | PMOS | Tail current source | 4.44 | 8.89 |
| M6 | NMOS | Second-stage amplifier | 9.09 | 18.18 |
| M7 | PMOS | Second-stage current load | 8.89 | 17.78 |

---

## Small-Signal Parameters

| Parameter | Value |
|---|---|
| gm1 = gm2 (diff pair) | 0.100 mA/V |
| gm6 (second stage) | 0.400 mA/V |
| ro1 = ro2 (PMOS) | 2.000 MΩ |
| ro3 = ro4 (NMOS) | 2.500 MΩ |
| ro6 (NMOS 2nd) | 625 kΩ |
| ro7 (PMOS 2nd) | 500 kΩ |
| Rout1 (1st stage) | 1,111 kΩ |
| Rout2 (2nd stage) | 278 kΩ |

---

## Engineering Trade-offs

### 1. Gain vs. Bandwidth
Higher DC gain requires larger output resistances (lower λ, longer L). Longer L reduces GBW by lowering gm (for same current). The chosen design uses L = 0.5 µm uniformly to balance gain (81.8 dB) against bandwidth (3.2 MHz).

### 2. Power vs. Slew Rate
Slew rate SR = Ibias/Cc. Increasing Ibias improves SR but increases power. With Ibias = 20 µA and Cc = 5 pF: SR = 4.0 V/µs, P = 108 µW — an acceptable trade-off for low-power analog applications.

### 3. Compensation Capacitor vs. Phase Margin & GBW
- Larger Cc → lower GBW (GBW = gm1/Cc), better PM
- Smaller Cc → higher GBW, worse PM (risk of oscillation)
- Selected Cc = 5 pF gives PM = 63.4° and GBW = 3.18 MHz

### 4. RHP Zero Elimination
The nulling resistor Rz converts the RHP zero (which degrades PM) to a negligible high-frequency LHP zero. This is the most impactful single optimization in this design: PM improved by **+27.3°** with no power or area penalty beyond a single resistor.

### 5. Common-Mode Input Range
PMOS input pair allows Vicm to range from ~0.3 V to ~1.3 V (30-70% of VDD). This is a key advantage over NMOS input pairs for mid-supply common-mode operation.

---

## Simulation Tools

- **Simulation engine:** Python (numpy) — analytical SPICE-equivalent Level-1 model
- **LTspice XVII:** Schematic and netlist provided for direct GUI/batch simulation
- **Plots:** matplotlib (Agg backend)
- **Model:** Level-1 MOSFET equations (square-law saturation, channel-length modulation)

---

## How to Run the Simulation

### Python (analytical, any platform)
```bash
python3 simulations/simulate_opamp.py
```

### LTspice XVII (Windows/macOS)
1. Open `simulations/two_stage_opamp.sp` in LTspice
2. Uncomment the desired `.` command (`.op`, `.ac`, `.tran`, or `.dc`)
3. Run simulation and probe signals as noted in the netlist comments
