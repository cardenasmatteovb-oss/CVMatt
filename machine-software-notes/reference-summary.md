# Reference Summary – The 3 Course Documents

Condensed from (my own summary, page numbers refer to the PDFs):
1. **EcoStruxure Machine Expert – Basic, Guide d'exploitation** (EIO0000003282.03, V1.2 SP1 P1) – 220 p.
2. **Modicon M241 Logic Controller – Guide de référence du matériel** (EIO0000003084.06) – 190 p.
3. **Harmony STM6 User Manual** (HMISTM6200/6400, EIO0000004129_02) – 68 p.

---

## ⚠️ Important: which software for which controller?

| Software | Controllers | Languages |
|---|---|---|
| **Machine Expert – Basic** (doc 1) | **M221** (+ TM3/TM2 expansions) only | LD, IL, Grafcet (liste), Grafcet (SFC) |
| **Machine Expert** (full, CODESYS-based) | **M241**, M251, M262… | LD, ST, FBD, SFC, IL, CFC |

The M241 hardware guide says (p.16): the M241 is programmed with **EcoStruxure Machine Expert** (or Automation Expert – Motion), **not Basic**.
→ Check with the instructor which software and controller the lab uses. Concepts (ladder, scan, Grafcet, I/O) transfer; addressing and UI differ:
- Basic: `%I0.3`, `%Q0.2`, `%M10`, `%MW5`, `%TM0` (fixed objects)
- Full Machine Expert: declared variables (`bStart : BOOL;`), `%IX0.3` / `%QX0.2` addresses, TON/TOF function blocks, ST language

---

## 1. Machine Expert – Basic (programming)

### Workflow = tabs from left to right
**Propriétés → Configuration → Programmation → (Affichage) → Mise en service**
- Propriétés: project info
- Configuration: choose controller reference + expansion modules, configure I/O
- Programmation: write code (Tâches / Outils tabs on the left)
- Mise en service: connect, transfer, run/stop, simulator

### Key vocabulary
- **Projet** = everything (config, code, symbols, comments)
- **Application** = what gets sent to the PLC
- **POU** = Program Organization Unit, reusable code block
- **Réseau** = one rung (ladder network)

### Operating modes
- **Hors ligne** (offline): edit, no PLC
- **En ligne** (online): connected, can monitor, modify some things live
- **Simulateur**: virtual PLC, no hardware

### ⚠️ Transfer vocabulary (counter-intuitive!)
- **Chargement = PC → contrôleur** ("PC vers contrôleur")
- **Téléchargement = contrôleur → PC**
- Option "Réinitialiser les mémoires" resets %M / %MW on transfer — uncheck to keep values.

### Objects & addressing (prefix `%`)
| Object | Meaning |
|---|---|
| `%I0.x` / `%Q0.x` | built-in digital input / output |
| `%M` | memory bit |
| `%MW` | memory word (16-bit) – `%MF` float, `%MD` double |
| `%KW` | constant word |
| `%S` / `%SW` | system bit / system word |
| `%TM` | timer (`.P` preset, `.V` current value, `.Q` done) |
| `%C` | counter |
| `%Xi` | Grafcet step i active |
| `%IWM/%QWM` | Modbus TCP objects, `%IWE/%QWE` EtherNet/IP |

- **Symbols**: name instead of address (e.g. `BP_START` for `%I0.0`). Max 32 chars, letters/digits/_, starts with a letter, **not case sensitive**, one symbol per object. Outils > Liste de symboles.
- **Memory allocation**: Auto (allocates %MW0 up to highest used) or Manual (reserve extra so you can add code online).
- Multi-operand expressions need 20 free %MW (+20 if periodic task).

### Application behaviour (Tâches > Comportement)
- Start-up: previous state / **Stop** / **Run (default)** / unconditional Run (even without battery – risky)
- **Watchdog**: default **250 ms** (10–500 ms)
- Fallback when STOPPED: **fallback values (default)** or keep values. PTO/FreqGen/alarm always 0.
- Functional level: must be ≤ firmware's level, else update firmware or lower level.

### Tasks
| Task | Period | Priority |
|---|---|---|
| Master (maître) | normal = freewheel cyclic, or periodic 1–150 ms (100 default) | lowest |
| Periodic | 1–255 ms (255 default) | middle |
| Event | inputs %I0.2–%I0.5 edges or %HSC thresholds, max 4 | highest (interrupts) |

### Ladder (LD)
- Program = **networks (réseaux)** executed top → bottom, each between 2 rails.
- Grid: up to 255 lines × 11–30 columns. **Test zone** (contacts, comparisons, FBs) on the left, **action zone** (coils, operation blocks) in the last columns.
- Contacts: NO (`LD`), NC (`LDN`), rising edge (`LDR`), falling edge (`LDF`)
- Coils: direct (`ST`), inverse (`STN`), **Set (`S`)**, **Reset (`R`)**
- Function blocks (timers, counters…) always on the **first line** of the grid, nothing above/below.
- Comparison block (test zone) e.g. `[%MW0 > 10]`; operation block (action zone) e.g. `%MW1 := %MW0 + 5`. Same type operands only. Max 5 operands, 3 parentheses levels.
- **LD ⇄ IL reversibility**: can switch networks between LD and IL. Not possible to/from SFC.
- Colours online: green = unchanged, orange = modified online, grey = locked.

### Good practices (p.128)
- **Write each output / bit only ONCE** in the program (last write wins at end of scan).
- Avoid backward jumps (loops slow the scan).
- **E-stop must be hard-wired**, never only in the PLC.
- After power loss, restart should be **manual** (use %S0, %S1, %S49).
- Check %S51 for RTC errors.

### Instruction List (IL)
- Lines: number, operator, operand(s), comment. `LD` loads into boolean accumulator; test operators (LD, AND, OR) vs action operators (ST, S, R).

### Grafcet (SFC)
- Step (étape) = actions in LD/IL networks; initial step = double border; transition = one boolean network.
- SFC POUs only in the **master task**. Several SFC POUs allowed.
- **Multi-token** (several steps can be active). Step activation is applied at **start of next master cycle**; only one step advanced per cycle in a sequence.
- Control bits: **%S21** init, **%S22** reset, **%S23** freeze. `%Xi` = step i active (read only).
- Max steps: 96 (level < 10) / 200 (level ≥ 10).
- Editor: double-click cell = add step; drag from bottom of step to another step = transition; right-click = set initial step.

### Debugging online
- **Animation table** (Outils > Tables d'animation): watch / modify values, choose objects for Trace. Adding `%TM0` adds .V .P .Q automatically.
- **Forcing**: force booleans to 0/1 (table or in LD editor). Not possible on Run/Stop input, HSC/FC inputs, reflex outputs. Applied at end of scan.
- Online changes: add/modify networks, change FB parameters, constants.

### Commissioning (Mise en service)
- Connecter → choose in **Équipements locaux** (USB/COM) or **Équipements Ethernet** (same subnet; or type IP in "Recherche à distance").
- Connexion → **PC vers contrôleur (chargement)** → **Exécuter contrôleur**.
- If can't run: check physical RUN/STOP switch and Run/Stop input.

### Simulator
- Program must compile (status "Aucune erreur" or "Conseil").
- Start: button **Lancer le simulateur** or **Ctrl+B**; stop: **Ctrl+W**.
- Windows: I/O manager (click inputs, watch outputs/LEDs) + time management (simulate RTC).
- Max 2 connections (software + 1 data, e.g. HMI simulation in Vijeo-Designer).

---

## 2. M241 Logic Controller (hardware)

### References decoded: `TM241 C E C 24 R`
- `C` compact · `E` = Ethernet · second `C` = CANopen master
- `24` or `40` I/O
- Output type: **R** = relays (2 A, controller powered **100–240 VAC**), **T** = transistor source/positive logic (24 VDC), **U** = transistor sink/negative logic (24 VDC)

### Common to all
- RAM 64 MB, non-volatile 128 MB, **RTC** with BR2032 battery, **SD card** slot (FAT/FAT32 only, max 32 GB SDHC)
- Languages (full Machine Expert): IL, ST, FBD, SFC, LD, CFC
- **8 fast inputs I0–I7** (HSC up to 200 kHz, latching, events); normal inputs from I8 (1 kHz)
- **4 fast outputs Q0–Q3** (PTO / PWM / FreqGen)
- 24 I/O: 14 in / 10 out · 40 I/O: 24 in / 16 out
- Inputs: 24 VDC, sink or source, **1 > 15 V**, **0 < 5 V**
- Transistor outputs grouped by 4; on short-circuit the group goes to 0 then auto re-arms ~1 s (can be disabled). Negative-logic (U) outputs are **not** protected internally.
- Input filters: **integrator** (anti-noise, any input) and **anti-bounce** (fast inputs only). **Latching** = catches pulses shorter than scan (rising edges only).

### Expansion
- Local: up to **7 TM3/TM2** modules + **3 TM4**. **TM2 never after TM3**. TM2 not allowed with TM3 transmitter/receiver.
- Remote: TM3XREC1 (7 TM3); distributed: TM3 bus couplers (TM3BCEIP/BCSL/BCCO).
- TMC4 cartridges plug into front.

### Run/Stop
- Physical switch, software command, one configurable Run/Stop input, PLC_W variable, web server.
- Switch on **STOP** = ignores all external Run commands.

### Status LEDs (key ones)
| LED | Meaning |
|---|---|
| PWR green | powered |
| RUN on / blinking / single flash / off | running / stopped / breakpoint / no app |
| ERR red on / fast / regular blink | OS error / internal error / minor error |
| I/O red | hardware error on I/O, SL, SD, bus |
| BAT red | replace battery (blink = low) |
| ETH | on = OK with IP; 3 flashes no cable; 4 IP duplicate; 5 waiting BOOTP/DHCP; 6 invalid IP |

### Communication
| Port | Details |
|---|---|
| USB mini-B | programming; short-term use; plug cable **into PC first**; can power the CPU for download (cable < 3 m) |
| Ethernet (CE models) | RJ45, Modbus TCP, 10/100, auto-MDIX (no crossover needed) |
| Serial line 1 | RJ45, RS232 or RS485 (software), Modbus master/slave, ASCII, Machine Expert protocol (HMI) |
| Serial line 2 | screw terminal, RS485 only, Modbus/ASCII |
| CANopen | master (CEC models) |

---

## 3. Harmony STM6 HMI (HMISTM6400)

- **7" TFT, 800×480 (WVGA)**, resistive **single-touch** (never press 2 points: registers the midpoint!)
- **24 VDC** supply only; wait **10 s** before re-powering
- Programmed with **EcoStruxure Operator Terminal Expert** (standard model) – IOT variant uses Machine SCADA Expert
- Ports: **2× Ethernet** (ETH1, ETH2), **COM1 RJ45 RS-232/RS-485** (selected in software), USB-A (host), USB micro-B
- Memory 1 GB flash, 512 KB NVRAM backup, clock with battery
- Display module + rear module (can be separated and DIN mounted)
- Safety: critical functions (e-stop etc.) must not depend on the HMI.
- PLC ↔ HMI link: usually Ethernet Modbus TCP (or serial). Project is transferred from the editor software to the HMI.
