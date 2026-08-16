* ============================================================
* CMOS Two-Stage Operational Amplifier — SPICE Netlist
* LTspice XVII compatible
* ============================================================
* Topology: Conventional two-stage CMOS op-amp with Miller compensation
*           and nulling resistor for RHP zero elimination.
*
* Architecture:
*   Stage 1: PMOS diff pair (M1/M2) + NMOS CM active load (M3/M4)
*   Stage 2: NMOS common-source (M6) + PMOS current-source load (M7)
*   Bias:    PMOS tail current source (M5, Ibias=20µA)
*   Comp:    Miller cap Cc=5pF + nulling resistor Rz=2.5kΩ
*
* MOSFET Model: Level-1, educational 0.5µm CMOS
*   NMOS: Vtn=0.7V, µn·Cox=110µA/V², λn=0.04V⁻¹
*   PMOS: Vtp=-0.8V, µp·Cox=50µA/V², λp=0.05V⁻¹
*
* Supply:  VDD = 1.8 V
* Bias:    Ibias = 20 µA
* Load:    CL = 10 pF
* Results: Av=81.8dB | GBW=3.183MHz | PM=63.4° | SR=4.0V/µs | P=108µW
* ============================================================

* ---- MOSFET MODELS (Level-1) ----
.model NMOS_ED NMOS(Level=1 Vto=0.7 Kp=110u Lambda=0.04 Tox=10n Gamma=0.4 Phi=0.65)
.model PMOS_ED PMOS(Level=1 Vto=-0.8 Kp=50u Lambda=0.05 Tox=10n Gamma=0.35 Phi=0.65)

* ---- POWER SUPPLY ----
VDD   VDD   0   1.8

* ---- BIAS NETWORK ----
* Vbias sets gate of M5 (tail) and M7 (2nd-stage load)
* Vbias = VDD - Vsg5 = 1.8 - 1.1 = 0.70 V
Vbias  Vbias  0  0.70

* ---- INPUT SOURCES ----
* For AC analysis: small-signal differential
* Vinp: non-inverting (+) input
* Vinm: inverting (-) input  
Vinp  Vin+  Vcm  AC 0.5  0  ;  non-inverting input (+ side of diff pair)
Vinm  Vin-  Vcm  AC -0.5 0  ;  inverting input    (- side of diff pair)
Vcm   Vcm   0   0.5          ;  common-mode bias = 0.5 V

* ---- STAGE 1: PMOS DIFFERENTIAL INPUT PAIR ----
* M1: PMOS, Source=VCS, Gate=Vin+, Drain=Vd1 (interstage)
* M2: PMOS, Source=VCS, Gate=Vin-, Drain=Vout1 (→ M6 gate = Vout)
* W/L sizing: W=5µm, L=0.5µm → W/L=10
M1  Vd1   Vin+  VCS  VDD   PMOS_ED  W=5u   L=0.5u
M2  Vout1 Vin-  VCS  VDD   PMOS_ED  W=5u   L=0.5u

* ---- STAGE 1: NMOS CURRENT-MIRROR ACTIVE LOAD ----
* M3: diode-connected, Source=GND, Gate=Drain=Vd1
* M4: mirror device, Source=GND, Gate=Vd1, Drain=Vout1
* W/L: W=2.27µm, L=0.5µm → W/L=4.55
M3  Vd1   Vd1  0  0  NMOS_ED  W=2.27u  L=0.5u
M4  Vout1 Vd1  0  0  NMOS_ED  W=2.27u  L=0.5u

* ---- TAIL CURRENT SOURCE ----
* M5: PMOS, Source=VDD, Gate=Vbias, Drain=VCS
* W/L: W=4.44µm, L=0.5µm → W/L=8.89 → Ibias=20µA
M5  VCS  Vbias  VDD  VDD  PMOS_ED  W=4.44u  L=0.5u

* ---- MILLER COMPENSATION NETWORK ----
* Cc: Miller compensation capacitor from output to interstage (Vout1)
* Rz: nulling resistor in series with Cc (eliminates RHP zero)
* The series Rz-Cc goes from Vout1 (gate of M6) to Vout (drain of M6)
Cc   Vout1  Vmid  5p
Rz   Vmid   Vout  2.5k

* ---- STAGE 2: NMOS COMMON-SOURCE AMPLIFIER ----
* M6: NMOS, Source=GND, Gate=Vout1, Drain=Vout
* W/L: W=9.09µm, L=0.5µm → W/L=18.18 → Id6=40µA
M6  Vout  Vout1  0  0  NMOS_ED  W=9.09u  L=0.5u

* ---- STAGE 2: PMOS CURRENT-SOURCE LOAD ----
* M7: PMOS, Source=VDD, Gate=Vbias, Drain=Vout
* Mirrors from M5; W/L=17.78 → Id7=40µA
M7  Vout  Vbias  VDD  VDD  PMOS_ED  W=8.89u  L=0.5u

* ---- OUTPUT LOAD ----
CL  Vout  0  10p

* ============================================================
* SIMULATION COMMANDS (uncomment one at a time in LTspice)
* ============================================================

* --- DC Operating Point ---
.op

* --- AC Analysis (open-loop Bode plot) ---
* .ac dec 100 1 1g

* --- DC Sweep (Vout vs differential input) ---
* .dc Vinp -0.15 0.15 1m

* --- Transient (unity-gain step response, configure feedback externally) ---
* .tran 0 25u 0 10n

* --- Measure statements ---
* .meas AC Gain_dB MAX mag(V(Vout)/V(Vin+)) FIND at=10
* .meas AC GBW WHEN mag(V(Vout)/V(Vin+))=1
* .meas AC PhaseMargin FIND ph(V(Vout)/V(Vin+)) WHEN mag(V(Vout)/V(Vin+))=1

.end
