# Glossary

| Term | Plain-language meaning | Example / where it's used |
|------|------------------------|---------------------------|
| Automate / Logic Controller | The PLC: reads inputs, runs logic, writes outputs | M241, M221 |
| Scrutation (scan) | One cycle: read inputs → run program → write outputs | Watchdog 250 ms by default |
| Chien de garde (watchdog) | Timer that faults the PLC if a scan is too long | Basic: 10–500 ms |
| POU | Program Organization Unit – a block of code | Master task POUs, SFC POU |
| Réseau | One rung of ladder | Executed top → bottom |
| Contact NO / NF | Normally open / normally closed contact | `LD` / `LDN` |
| Front montant / descendant | Rising (0→1) / falling (1→0) edge | `LDR` / `LDF` |
| Bobine | Coil (output of a rung) | ST, STN, S, R |
| Set / Reset | Latching coil that stays on / clears it | Self-holding motor start |
| Bloc comparaison | Condition with a comparison, in test zone | `%MW0 > 10` |
| Bloc opération | Calculation / assignment, in action zone | `%MW1 := %MW0 + 1` |
| Symbole | Name given to an address | `BP_START` = `%I0.0` |
| %I / %Q | Input / output | `%I0.3`, `%Q0.1` |
| %M / %MW | Memory bit / memory word | Internal flags, counters |
| %KW | Constant word | Fixed parameters |
| %S / %SW | System bit / word | %S21 Grafcet init |
| %TM | Timer object | `.P` preset, `.V` value, `.Q` done |
| %Xi | Grafcet step active bit | `%X2` = step 2 active |
| Grafcet / SFC | Sequential program: steps + transitions | Machine cycles |
| Étape initiale | Step active at start (double border) | INIT |
| Multi-jeton | Several steps can be active at once | Basic's SFC behaviour |
| Table d'animation | Watch window for live values | Debugging |
| Forçage | Lock a boolean to 0/1 for testing | Not on HSC / Run-Stop inputs |
| Chargement | **PC → PLC** transfer (Basic wording) | "PC vers contrôleur" |
| Téléchargement | **PLC → PC** transfer (Basic wording) | "Contrôleur vers PC" |
| Mode de repli | Output state when PLC stops | Fallback values / keep values |
| Niveau fonctionnel | Feature level of app vs firmware | Must be ≤ firmware level |
| HSC | High-speed counter (fast inputs I0–I7) | Encoders |
| PTO / PWM / FreqGen | Pulse outputs (Q0–Q3) | Stepper drives |
| Logique positive / négative | Source (T) / sink (U) transistor outputs | TM241…T vs …U |
| Filtre intégrateur | Ignores short noise on an input | Default input filter |
| Mémorisation (latch) | Catches pulses shorter than a scan | Fast inputs only |
| TM3 / TM2 / TM4 | Expansion module families | Max 7 TM3/TM2, 3 TM4 |
| Modbus TCP | Ethernet protocol between PLC/HMI | Port 502 |
| RS-485 / RS-232 | Serial link types | Serial line 1 & 2, HMI COM1 |
| IHM / HMI | Operator touch screen | HMISTM6400 |
| Operator Terminal Expert | Software to make HMI screens | For STM6 |

## Blocs du Grafcet 23 (expliqué le 2026-12-03)

### CTU – compteur qui monte (C10 = CNT 10 #24)
| Broche | Rôle | Grafcet 23 |
|---|---|---|
| CU | +1 à chaque passage de 0 à 1 | Et07 · Ph_CompteTour (I1) : une impulsion par 1/8 de tour, seulement en E7 |
| PV | valeur à atteindre | 24 (24 × 1/8 = 3 tours) |
| CV | valeur actuelle | 0 … 24 |
| Q | vrai quand CV ≥ PV | C10.Q = transition 7 → 8 |
| RESET | remet CV à 0 | Et07 inversé : remis à 0 dès qu'on sort de E7 (sinon C10.Q déjà vrai au passage suivant) |

### R_TRIG – front montant (rtEt08)
- CLK = entrée surveillée (Et08) ; Q = vrai pendant **un seul scan** quand CLK passe de 0 à 1.
- Sert pour `@++B D10` : le @ = une seule fois. Sans R_TRIG, l'ADD ferait +1 à chaque scan (toutes les 10 ms) tant que E8 est active.

### D10_Inf_D15 / D10_Egal_D15 – comparaisons
- Un contact ne lit qu'un BOOL ; Cmpt_envel et DataMemory15 sont des INT → on compare avec un bloc **LT** (<) et un bloc **EQ** (=), résultat dans une bobine BOOL.
- D10_Inf_D15 → transition 8 → 3 (dans E3) ; D10_Egal_D15 → transition 8 → 9 (dans E9). Jamais vrais en même temps.
- Avec D15 = 5 : passages 1 à 4 → D10 = 1…4 → retour E3 ; passage 5 → D10 = 5 → E9 (15 tours).

Résumé : **C10** compte les 1/8 de tour dans un passage (0 → 24), **D10** compte les passages (0 → 5), **R_TRIG** fait +1 une seule fois par passage, **LT/EQ** décident : refaire ou finir.

### Bobines Set / Reset (LumErr = SET 101.1 en E6, RSET 101.1 en E1)
| Symbole | Nom | Effet |
|---|---|---|
| `( )` | normale | à 1 **tant que** le contact est fermé |
| `(S)` | Set | met à 1 et **reste à 1** après (jusqu'à un Reset) |
| `(R)` | Reset | met à 0 et reste à 0 |
- Réseau : `Et06 → (S) LumErr` et `Et01 → (R) LumErr`. La lumière reste allumée en E9, E10, E0 et s'éteint au nouveau cycle (E1).
- Insertion : bobine (Ctrl+A), puis Ctrl+M (normale → Set → Reset), ou clic droit > Set/Reset.
- Seule sortie écrite 2 fois, et c'est permis : S et R ne sont jamais actifs en même temps.
