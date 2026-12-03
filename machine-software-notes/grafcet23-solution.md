# Grafcet 23 – Équations complètes + code Machine Expert

> Explications ligne par ligne à venir (prochaine séance). Code vérifié par simulation
> scan par scan : cycle pièce OK (3 retours E8 → E3) et pièce NOK (lumière d'erreur) sans blocage.
> **Correction 2026-12-01** : la boucle `< D10 D15` remonte à l'**étape 3** (et non 7).

## Réceptivités
| Transition | Condition | Signification |
|---|---|---|
| 0 → 1 | D0.A · D0.B · 24.01 · D0.0 | 2 mains + mode auto + pièce présente |
| 1 → 2 | D0.8 | porte haute (fermée) |
| 2 → 3 | D0.2 | cyl. principal haut |
| 3 → 4 | D0.6 | pression 5300 atteinte |
| 4 → 5 | T0 | 4.9 s écoulées |
| 5 → 6 | /D0.7 · D0.4 | déformation PAS OK + pression 0 |
| 5 → 7 | D0.7 · D0.4 | déformation OK + pression 0 |
| 6 → 9 | T1 | tempo erreur écoulée |
| 7 → 8 | C10 | 24 × 1/8 tour comptés |
| 8 → 3 | D10 < D15 | encore des cycles à faire → on recommence la mise en pression |
| 8 → 9 | D10 = D15 | nombre de cycles atteint |
| 9 → 10 | D0.3 | cyl. principal bas |
| 10 → 0 | D0.9 | porte basse (ouverte) |

## Équations des étapes (format du prof, pour l'Excel)
| # | Équation |
|---|---|
| E0 | E0 = [(E10·D0.9) + 1erCycle + E0] · /E1 |
| E1 | E1 = [(E0·D0.A·D0.B·24.01·D0.0) + E1] · /E2 |
| E2 | E2 = [(E1·D0.8) + E2] · /E3 |
| E3 | E3 = [(E2·D0.2) + (E8·(D10<D15)) + E3] · /E4 |
| E4 | E4 = [(E3·D0.6) + E4] · /E5 |
| E5 | E5 = [(E4·T0) + E5] · /E6 · /E7 |
| E6 | E6 = [(E5·/D0.7·D0.4) + E6] · /E9 |
| E7 | E7 = [(E5·D0.7·D0.4) + E7] · /E8 |
| E8 | E8 = [(E7·C10) + E8] · /E3 · /E9 |
| E9 | E9 = [(E6·T1) + (E8·(D10=D15)) + E9] · /E10 |
| E10 | E10 = [(E9·D0.3) + E10] · /E0 |

**Boucle E8 → E3** : E3 a 2 activations (depuis E2 et depuis E8), E8 a 2 désactivations (E3 ou E9).
À retenir : si une boucle reliait 2 étapes **consécutives** (ex. E8 → E7), la forme « /étape suivante » se bloquerait (E7·/E8 et E8·/E7 s'empêchent mutuellement). Il faudrait alors désactiver par la réceptivité.

## Équations des actions / sorties
| Sortie | Adresse | Équation |
|---|---|---|
| CylPorteFerm (SolB−) | 100.7 | = E1 |
| CylPrincMonte (SolA−) | 100.2 | = E2 + E3 + E4 |
| SolPression | 101.4 | = E3 + E4 |
| CylPrincDesc (SolA+) | 100.3 | = E5 + E9 |
| CylRotation | 100.5 | = E7 |
| CylPorteOuv (SolB+) | 100.6 | = E10 |
| LumErr | 101.1 | SET par E6, RSET par E1 |
| T0 (TIM 0 #49) | – | entrée = E4, 4.9 s |
| T1 (TIM 1 #10) | – | entrée = E6 (base de temps à confirmer) |
| C10 (CNT 10 #24) | – | compte D0.1 pendant E7, reset hors E7 |
| D10 (@++B) | – | +1 sur front montant de E8, remis à 0 en E0 |

## Code Machine Expert (M241 + TM3)
Fichiers : [`code/GVL.st`](code/GVL.st) et [`code/P_GrPrinc.st`](code/P_GrPrinc.st)

### Étapes dans le logiciel
1. **Configuration** : M241 + IO_Bus → `Module_1 TM3DI16/G`, `Module_2 TM3DQ16R/G`.
2. **I/O Mapping** de chaque module : donner les noms ci-dessous (colonne « Variable »).
3. **Application > Ajouter un objet > Liste de variables globales** → coller `GVL.st`.
4. **Application > Ajouter un objet > POU** → nom `P_GrPrinc`, type Programme, langage **ST** → coller `P_GrPrinc.st`.
5. **Configuration de tâche > MAST** → Ajouter un appel → `P_GrPrinc`.
6. Compiler (F11), tester en simulation, puis transférer sur l'automate.

### I/O Mapping (câblage réel du banc, à la suite – confirmé 2026-12-03)
Dans Machine Expert on nomme le **canal** (colonne Variable de Module_1 / Module_2) ; l'adresse suit toute seule.
| Variable | Grafcet | Canal | Adresse ME |
|---|---|---|---|
| Ph_PresPiece | D0.0 | I0 | %IX4.0 |
| Ph_CompteTour | D0.1 | I1 | %IX4.1 |
| RsPrincHaut | D0.2 | I2 | %IX4.2 |
| RsPrincBas | D0.3 | I3 | %IX4.3 |
| Press0 | D0.4 | I4 | %IX4.4 |
| PresAtt | D0.6 | I5 | %IX4.5 |
| CaptDef | D0.7 | I6 | %IX4.6 |
| RsPorteHaute | D0.8 | I7 | %IX4.7 |
| RsPorteBasse | D0.9 | I8 | %IX5.0 |
| BoutonMain1 | D0.A | I9 | %IX5.1 |
| BoutonMain2 | D0.B | I10 | %IX5.2 |
| CylPrincMonte (SolA−) | 100.2 | Q0 | %QX4.0 |
| CylPrincDesc (SolA+) | 100.3 | Q1 | %QX4.1 |
| CylRotation | 100.5 | Q2 | %QX4.2 |
| CylPorteOuv (SolB+) | 100.6 | Q3 | %QX4.3 |
| CylPorteFerm (SolB−) | 100.7 | Q4 | %QX4.4 |
| LumErr | 101.1 | Q5 | %QX4.5 |
| SolPression | 101.4 | Q6 | %QX4.6 |

Variables internes (pas des I/O) : GO_M_Auto (D024.01, GVL), C10, Cmpt_envel (D10/M10), DataMemory15 (D15/M15), T0, T1.

### Si le prof exige du LADDER (comme ses captures)
Même logique, un réseau par ligne de code. Exemple étape 3 (2 activations) :
```
|--[T2_3]--+--[/T3_4]--------( Et03 )--|
|--[T8_3]--+
|--[Et03]--+
```
Réceptivité : `|--[Et07]--[C10.Q]--------( T7_8 )--|`
Action : `|--[Et02]--+----------( CylPrincMonte )--|` avec `[Et03]` et `[Et04]` en parallèle.

## Choix et décisions (validés avec toi le 2026-12-03)
1. **Temps (confirmé 2026-12-03)** : T0 = TIM 0 #49 = **4.9 s** (T#4900MS), T1 = TIM 1 #10 = **10 s** (T#10S).
2. **D10 remis à 0 à l'étape 0** : le Grafcet ne le montre pas, mais sans remise à zéro, au 2e cycle
   D10 > D15 → ni `<` ni `=` → blocage en E8.
3. **D15 = 5 (confirmé)** : +1 par passage, 5 passages x 3 tours = 15 tours. M10/M15 du tableau = mêmes variables (Cmpt_envel, DataMemory15).
4. **Compteur C10 remis à 0 hors étape 7** : sinon, au 2e passage, C10 est déjà à 24 (C10.Q vrai) et E7 passe directement à E8 sans torsion. Confirmé : RESET = NOT Et07.
6. **Distributeurs bistables (SolA+/SolA−, SolB+/SolB−)** : les sorties ne sont actives que dans leurs étapes (ex. porte fermée = E1 seulement). Ça suppose des distributeurs bistables (double solénoïde) qui gardent leur position. Si un distributeur est monostable (à ressort), il faut maintenir la sortie sur toutes les étapes concernées.
5. **GO_M_Auto** : seulement dans le GVL (à piloter par l'IHM ou à forcer pour tester). Distributeurs bistables confirmés.

## Pourquoi E8 = [(E7·C10) + E8] · /E3 · /E9 ? (question du 2026-12-01)
Règle : une étape est désactivée par **chacune de ses étapes suivantes**. E8 en a deux : E3 (si D10 < D15) et E9 (si D10 = D15).
Même logique que E5 · /E6 · /E7 (divergence en OU).

Simulation (format du prof, réseau par réseau) :
- **Avec /E3 · /E9** : 3 retours vers E3, puis E9 → E10 → E0. ✅
- **Sans /E3** : E8 reste active pendant la boucle, il y a plusieurs étapes actives en même temps, et D10 n'est plus jamais incrémenté (pas de nouveau front montant). ❌
- **Sans /E9** : E8 reste active jusqu'en E0, où D10 est remis à 0 → `E8·(D10<D15)` réactive E3 →
  **la machine redémarre toute seule sans les boutons 2 mains**. ❌ Dangereux.

Si le prof propose une autre forme, noter ici son équation exacte pour comparer.

## D10 et D15 : la boucle après l'étape 8 (expliqué le 2026-12-02)
- **D10 = Cmpt_envel** = combien de cycles « pression + torsion » on a **déjà faits**.
- **D15 = DataMemory15** = combien de cycles on **veut** (la cible).
- En E8 : `@++B D10` → D10 + 1, **une seule fois** (le `@` = front montant). Sans le `@`, D10 augmenterait à chaque scan (des centaines de fois).
- Sortie de E8 (2 transitions **exclusives**) :
  - `D10 < D15` → pas fini → retour à **E3** (la flèche arrive entre la transition D0.2 et l'étape 3 : on refait pression, maintien, relâchement, torsion).
  - `D10 = D15` → fini → **E9** (descente) puis E10 (porte).
- Exemple avec D15 = 5 : passages 1 à 4 → D10 = 1..4 (<5, retour E3) ; passage 5 → D10 = 5 (=5 → E9). Total 15 tours.
- Piège : si D10 > D15, aucune des deux n'est vraie → blocage en E8. D'où la remise à 0 de D10 en E0 (ou utiliser `>=` au lieu de `=`).

## Liste des actions/sorties, prête pour l'Excel (2026-12-03)
| Sortie / action | Adresse | Équation (Excel) | Machine Expert (tes noms) |
|---|---|---|---|
| CylPorteFerm (SolB−) | 100.7 | CylPorteFerm = E1 | `CylPorteFerm := E3t01;` |
| CylPrincMonte (SolA−) | 100.2 | CylPrincMonte = E2 + E3 + E4 | `CylPrincMonte := E3t02 OR E3t03 OR E3t04;` |
| SolPression | 101.4 | SolPression = E3 + E4 | `SolPression := E3t03 OR E3t04;` |
| CylPrincDesc (SolA+) | 100.3 | CylPrincDesc = E5 + E9 | `CylPrincDesc := E3t05 OR E3t09;` |
| CylRotation | 100.5 | CylRotation = E7 | `CylRotation := E3t07;` |
| CylPorteOuv (SolB+) | 100.6 | CylPorteOuv = E10 | `CylPorteOuv := E3t10;` |
| LumErr | 101.1 | SET LumErr = E6 ; RESET LumErr = E1 | `IF E3t06 THEN LumErr := TRUE; END_IF` / `IF E3t01 THEN LumErr := FALSE; END_IF` |
| T0 (TIM 0 #49) | T0000 | T0 = E4, 4.9 s | `T0(IN := E3t04, PT := T#4900MS);` |
| T1 (TIM 1 #10) | T0001 | T1 = E6, 10 s | `T1(IN := E3t06, PT := T#10S);` |
| C10 (CNT 10 #24) | C10 | comptage = E7 · D0.1 ; reset = /E7 ; consigne 24 | `C10(CU := E3t07 AND Ph_CompteTour, RESET := NOT E3t07, PV := 24);` |
| D10 (@++B) | D10 | D10 + 1 sur front montant de E8 ; D10 = 0 en E0 | `rtE8(CLK := E3t08); IF rtE8.Q THEN Cmpt_envel := Cmpt_envel + 1; END_IF` |
