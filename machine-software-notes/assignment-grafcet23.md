# Assignment – Grafcet 23 "Principal de montage de test"

## What is asked (from Grafcet23.pdf + Équation du Grafcet.xlsx)
1. **Excel, sheet "Equation"**: write the equation of every step (0 → 10) + the equations of the actions/outputs, and paste a screenshot of one step network and one action network.
2. **Automation Studio (AS)** – ladder with the **LS ELECTRIC** PLC: step bits are aliases `Et0…Et10` at `D00023.0 … D00023.A` (grafcet coded at address **23**). Create missing aliases in *Configurateur d'automate > Registres*.
3. **Machine Expert** (full, M241 + TM3 modules `Module_1 TM3DI16/G`, `Module_2 TM3DQ16R/G`): POU `P_GrPrinc`, step variables `EtXX : BOOL;` declared in VAR, I/O mapped to `%IX…` / `%QX…`, timers/counters (TON, CTU, ADD) declared in the POU variables.

## The method: one latch equation per step
**Eₙ = [ (Eₚᵣₑᵥ · Transition) + Eₙ ] · /Eₙₑₓₜ**
- `Eₚᵣₑᵥ · Transition` → activation (previous step active AND its transition true)
- `+ Eₙ` → self-hold (stays on by itself)
- `· /Eₙₑₓₜ` → deactivation (the next step turns it off)
- Instructor's example: `E1 = [(E0*SAM)+E1]*/E2`
- In ladder: series contacts Eprev + transition, parallel branch Eₙ, then NC contact Enext, coil Eₙ.

## Special cases in Grafcet 23 (think these through!)
| Situation | Where | Question to answer |
|---|---|---|
| Initial step | E0 | What turns it on at the very first scan? Which step(s) feed it in the loop? |
| OR divergence | after E5 (→E6 or →E7) | E5 is turned off by *which* step(s)? |
| Loop back | E8 → E7 when `D10 < D15` | E7 now has **two** activation paths. And E8 has two possible "next" steps. |
| OR convergence | E6 and E8 → E9 | E9 has two activation terms. |

## Actions / outputs – rule: each output written ONCE
- Output present in several steps → **OR** of those steps (e.g. which steps contain 100.2?)
- `SET 101.1` (step 6) / `RSET 101.1` (step 1) → latched output: Set coil + Reset coil
- `TIM 0 #49` = 0.49 s timer in step 4 → in Machine Expert: TON, PT = T#490ms
- `TIM 1 #10` in step 6 → confirm the time base with the instructor (0.1 s or 1 s?)
- `CNT 10 #24` with `D0.1` → counts 24 × 1/8 turn = 3 turns. **When is it reset?**
- `@++B D10` → `@` = only on the rising edge (once), `++B` = increment D10 → ADD with a P (rising-edge) contact in ME

## Things to watch
- Excel generator column P starts at **Et01** → add **Et00** yourself.
- 100.2 = CylPrincMonte = **SolA−** (not A+). 100.3 = CylPrincDesc = SolA+.
- I/O : le banc est câblé **à la suite** (I0…I10, Q0…Q6), pas selon D000.x → canal x. Table : grafcet23-solution.md › I/O Mapping.

## Signal table (from the PDF)
| Symbol | Addr | Meaning |
|---|---|---|
| Ph_PresPiece | D0.0 | part present |
| Ph_CompteTour | D0.1 | 1/8 turn pulse |
| RsPrincHaut / Bas | D0.2 / D0.3 | main cyl. up / down |
| Press0 | D0.4 | pressure = 0 |
| PresAtt | D0.6 | pressure 5300 reached |
| CaptDef | D0.7 | deformation OK |
| RsPortehaute / Basse | D0.8 / D0.9 | door cyl. up / down |
| BoutonMain1 / 2 | D0.A / D0.B | two-hand buttons |
| CylPrincMonte / Desc | 100.2 / 100.3 | SolA− / SolA+ |
| CylRotation | 100.5 | twist motor |
| CylPorteOuv / Ferm | 100.6 / 100.7 | SolB+ / SolB− |
| LumErr | 101.1 | error light |
| SolPression | 101.4 | high pressure solenoid |
| GO_Mauto | 24.01 | auto mode |
| ComptTour | C10 | 1/8 turn counter |
| Cmpt_envel | D10 | counter word |
| DataMemory15 | D15 | reference value |

## My attempts
<!-- Write your equations here, Claude will review -->
| Step | My equation | Reviewed? |
|---|---|---|
| E0 | `[(E15*D0.9)*/E1)` → fix: E10 not E15, add +E0 self-hold, add first-scan init | 1st try ❌ |
| E1 | | |
| E2 | `[(E1*D0.8)+E2)*/E3]` → logic ✅, brackets: `[(E1*D0.8)+E2]*/E3` | ✅ (brackets) |
| E3 | | |
| E4 | | |
| E5 | | |
| E6 | | |
| E7 | | |
| E8 | | |
| E9 | | |
| E10 | | |

## Revue du travail du 2026-12-02 (photos Excel + Machine Expert)
Projet : `Séquentiel Gr103 (2).project`, Machine Expert **V2.6**, contrôleur **TM241CE24R**, POU `P_GrPrinc` + `SR_Main` dans MAST, onglets DI / DQ / GVL.
- Excel E0 : parenthèse ouvrante toujours manquante → `[(E10*D0.9) + 1erCycle + E0] */E1`.
- Excel actions : écrites **par étape** (`100.2*101.4`) au lieu de **par sortie** (`CylPrincMonte = E2+E3+E4`, comme l'exemple du prof `CylPri=E2`). Le `*` veut dire ET : `100.2*101.4` se lit « 100.2 ET 101.4 », pas une liste.
- Excel étape 4 : « 4.9 s » → **0.49 s** (`#49`).
- ME : un chercher-remplacer `Et`→`E3t` a aussi changé les commentaires (« grafcE3t »).
- ME : `Timer0000 : INT` / `Timer0001 : INT` → les tempos doivent être des **TON** (`T0 : TON;`).
- ME : `DataMemory15 : INT := 15` → 15 cycles complets. À confirmer avec le prof (D15 est une adresse, sa valeur n'est pas donnée).
- ME : manque `Cmpt_envel : INT;` (D10) et le compteur `C10 : CTU;`.
- ME : `P_GrPrinc` souligné en rouge dans l'arbre → erreur de compilation à vérifier.
- PDF du prof : il veut probablement les sorties dans un POU séparé, avec les modes Auto/Init/Manuel (voir prof-methods.md).
