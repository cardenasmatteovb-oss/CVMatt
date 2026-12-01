# Grafcet 23 – Équations complètes + code Machine Expert

> Explications ligne par ligne à venir (prochaine séance). Code vérifié par simulation
> scan par scan : cycle pièce OK (3 boucles E7↔E8) et pièce NOK (lumière d'erreur) sans blocage.

## Réceptivités
| Transition | Condition | Signification |
|---|---|---|
| 0 → 1 | D0.A · D0.B · 24.01 · D0.0 | 2 mains + mode auto + pièce présente |
| 1 → 2 | D0.8 | porte haute (fermée) |
| 2 → 3 | D0.2 | cyl. principal haut |
| 3 → 4 | D0.6 | pression 5300 atteinte |
| 4 → 5 | T0 | 0.49 s écoulées |
| 5 → 6 | /D0.7 · D0.4 | déformation PAS OK + pression 0 |
| 5 → 7 | D0.7 · D0.4 | déformation OK + pression 0 |
| 6 → 9 | T1 | tempo erreur écoulée |
| 7 → 8 | C10 | 24 × 1/8 tour comptés |
| 8 → 7 | D10 < D15 | encore des cycles à faire |
| 8 → 9 | D10 = D15 | nombre de cycles atteint |
| 9 → 10 | D0.3 | cyl. principal bas |
| 10 → 0 | D0.9 | porte basse (ouverte) |

## Équations des étapes (format du prof, pour l'Excel)
| # | Équation |
|---|---|
| E0 | E0 = [(E10·D0.9) + 1erCycle + E0] · /E1 |
| E1 | E1 = [(E0·D0.A·D0.B·24.01·D0.0) + E1] · /E2 |
| E2 | E2 = [(E1·D0.8) + E2] · /E3 |
| E3 | E3 = [(E2·D0.2) + E3] · /E4 |
| E4 | E4 = [(E3·D0.6) + E4] · /E5 |
| E5 | E5 = [(E4·T0) + E5] · /E6 · /E7 |
| E6 | E6 = [(E5·/D0.7·D0.4) + E6] · /E9 |
| E7 | E7 = [(E5·D0.7·D0.4) + (E8·(D10<D15)) + E7] · /(E7·C10) ⚠️ |
| E8 | E8 = [(E7·C10) + E8] · /(E8·(D10<D15)) · /(E8·(D10=D15)) ⚠️ |
| E9 | E9 = [(E6·T1) + (E8·(D10=D15)) + E9] · /E10 |
| E10 | E10 = [(E9·D0.3) + E10] · /E0 |

⚠️ **E7 / E8 : exception à la règle « /étape suivante ».**
Pour une boucle de 2 étapes qui se suivent, `E7·/E8` et `E8·/E7` se bloquent mutuellement : E8 ne peut
jamais s'activer tant que E7 est active, donc on reste coincé en E7 pour toujours (vérifié en simulation). La solution :
désactiver par la **réceptivité de sortie** (étape · condition) au lieu de l'étape suivante.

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
| T0 (TIM 0 #49) | – | entrée = E4, 0.49 s |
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

### I/O Mapping (adresses du tableau du prof, peuvent différer selon ton groupe)
| Variable | LS (AS) | Machine Expert |
|---|---|---|
| Ph_PresPiece | D000.0 | %IX4.0 |
| Ph_CompteTour | D000.1 | %IX4.1 |
| RsPrincHaut | D000.2 | %IX4.2 |
| RsPrincBas | D000.3 | %IX4.3 |
| Press0 | D000.4 | %IX4.4 |
| PresAtt | D000.6 | %IX4.6 |
| CaptDef | D000.7 | %IX4.7 |
| RsPortehaute | D000.8 | %IX5.0 |
| RsPorteBasse | D000.9 | %IX5.1 |
| BoutonMain1 | D000.A | %IX5.2 |
| BoutonMain2 | D000.B | %IX5.3 |
| CylPrincMonte | D100.2 | %QX4.2 |
| CylPrincDesc | D100.3 | %QX4.3 |
| CylRotation | D100.5 | %QX4.4 |
| CylPorteOuv | D100.6 | %QX4.5 |
| CylPorteFerm | D100.7 | %QX4.6 |
| LumErr | D101.1 | %QX5.1 |
| SolPression | D101.4 | %QX5.4 |

### Si le prof exige du LADDER (comme ses captures)
Même logique, un réseau par ligne de code. Exemple étape 7 :
```
|--[T5_7]--+--[/T7_8]--------( Et07 )--|
|--[T8_7]--+
|--[Et07]--+
```
Réceptivité : `|--[Et07]--[C10.Q]--------( T7_8 )--|`
Action : `|--[Et02]--+----------( CylPrincMonte )--|` avec `[Et03]` et `[Et04]` en parallèle.

## Choix que j'ai faits (à confirmer avec le prof)
1. **T1 = 0.10 s** : base 0.01 s déduite de `#49 = 0.49 s`. Si la base est 0.1 s → T#1S.
2. **D10 remis à 0 à l'étape 0** : le Grafcet ne le montre pas, mais sans remise à zéro, au 2e cycle
   D10 > D15 → ni `<` ni `=` → blocage en E8.
3. **D15 = 3** par défaut (valeur de référence non donnée).
4. **Compteur C10 remis à 0 hors étape 7** : sinon C10 reste à 1 et la boucle saute directement en E8.
5. **GO_Mauto** est une variable globale (à piloter par l'IHM ou à forcer pour tester).
