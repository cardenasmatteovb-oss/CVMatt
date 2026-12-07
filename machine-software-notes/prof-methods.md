# Méthodes du prof (PDF « Ajout d'action » et « Ajout de Transition »)

## 1. SFC (Grafcet) dans Machine Expert
- Une étape s'écrit `NomPOU.NomEtape.x` quand on la lit ailleurs (ex. `P_GrPrin.GrP02.x` = étape GrP02 active).
- **Actions associées** (case à droite de l'étape), avec un **qualificatif** :

| Qualif. | Nom | Effet |
|---|---|---|
| **N** | non stocké | actif tant que l'étape est active (le plus courant) |
| **R** | reset prioritaire | désactive l'action |
| **S** | stocké (set) | reste actif après l'étape, jusqu'à un R |
| **L** | durée limitée | actif pendant l'étape, au maximum le temps donné |
| **D** | retardé | démarre après un délai si l'étape est toujours active |
| **P** | impulsion | une seule fois à l'activation/désactivation |
| SD / DS / SL | combinaisons | stocké+retardé, retardé+stocké, stocké+limité |
| L, D, SD, DS, SL demandent un temps : `L T#10s` | | |

- **Actions intégrées** (code dans l'étape, langage au choix) : indicateur dans la case de l'étape
  - **E** = action d'**entrée** (`_aStepX_entry`, une fois en entrant)
  - **X** = action de **sortie** (`_aStepX_exit`, une fois en sortant)
  - **triangle bleu** = action **active** (`_aStepX_active`, tant que l'étape est active)
  - Visibles dans l'arbre d'application et dans Propriétés > Actions.

## 2. Transitions SFC : 2 formes
1. **Texte direct** sur la transition : `b_DCY OR M_Auto AND NOT Test AND (Nombre>10 OR Nombre<5)`
   Opérateurs : `OR AND XOR NOT = < > <= >= ()`
2. **Transition intégrée** (double-clic sur la petite ligne → choisir LD, ST…) : nommée `_tTrans0`.
   Avantage : en ligne, on voit quel contact laisse passer le signal. En texte, on voit seulement si c'est vrai ou faux.

## 3. ⭐ Comment le prof VEUT les sorties (« exactement ce que je demande »)
Un réseau par sortie, dans un POU de sorties séparé. Chaque sortie = **OU de 3 branches, une par mode** :

```
|--[P_GrOpe.M_Auto.x]---[P_GrPrinc.qGP_SolIaChaDesc]--+------( SolIaChaDesc )  %QX0.0
|--[P_GrOpe.M_Init.x]---[EtaInit]---------------------+
|--[P_GrOpe.M_Manuel.x]-[b_Test]----------------------+
```
- `P_GrOpe` = grafcet **opérateur** (modes : M_Init, M_Auto, M_Manuel).
- `qGP_...` = **demande** de sortie calculée dans le grafcet principal (le grafcet ne pilote pas la sortie physique directement).
- En Init : condition d'initialisation. En Manuel : bouton de test.
- Lumière : en Init elle clignote (bloc **BLINK**, T#2S / T#3S), en Auto elle suit une étape, en Manuel un bouton.

## 4. PDF « Séquence LADDER » (Exercice 5) – sa façon de faire les étapes
- Réseau d'étape : contacts d'activation **en série** (Et5 · B_Reset), auto-maintien **en parallèle autour** (Et0), puis **NF de l'étape suivante en série** (/Et1), bobine Et0.
- Méthode de travail : faire 1 réseau, **copier-coller** (clic sur la partie rose, Ctrl+C / Ctrl+V), puis changer les noms (Entrée sur la variable).
- Raccourcis du PDF : **Ctrl+T** = insérer un réseau, **Ctrl+K** = contact, **Ctrl+N** = inverser le contact. Taper un nom inconnu ouvre « Déclarer une variable » (VAR, BOOL, commentaire).
- **Premier cycle = `Fs`** : réseau `Et0 → (S) Fs` à la suite des étapes, et branche **NF `/Fs`** dans le réseau de l'étape 0. (Alternative montrée : `xFirstCycle : BOOL := TRUE;` + IF … xFirstCycle := FALSE.)
- Actions : un réseau par sortie, `Et1 → ( q_LumBlanche )` (préfixe **q_**).
- I/O Mapping : mot d'entrées nommé **D000** (Module_1, canaux I0… = %IX4.0…), mot de sorties **D100** (Module_2, Q0… = %QX4.0…), canaux à la suite.

## 5. PDF « Ajout de Transition » – comparaisons en ladder
- Dans une transition en échelon, il met des **blocs de comparaison** (LE, GT, LT) et des blocs AND / XOR directement dans le réseau.
- Il préfère l'échelon au texte : en ligne, on voit quel contact laisse passer le signal.

## 6. PDF « Timer Bibliothèque » / « Bibliothèque de fonction »
- Bibliothèque Standard : RS / SR (bistables), CTD / **CTU** / CTUD (compteurs), TOF / **TON** / TP (timers), F_TRIG / **R_TRIG** (fronts), RTC.
- TON : IN (front montant démarre, retombée remet à 0), PT (TIME), Q, ET.

## 7. Projet « Exercice_Compteur » du prof (export XML lu le 2026-12-07)
POUs : ST_Compteur, LD_Compteur, LD_Timer, CFC_ComteurTimer ; MAST 20 ms.
- **CTU en ladder** : `Bouton` (contact) → CU, `b_Reset` (contact séparé, depuis le rail) → RESET, constante/variable → PV ; Q → bobine optionnelle (FinCompteLD) ; CV souvent non branché (ou copié dans ValeurActuel).
- Aussi montrés : **CTD** (CD, LOAD, PV), **CTUD** (CU, CD, RESET, LOAD, PV → QU, QD, CV).
- **Compteur avec ADD** : contact **front montant (P)** `Bouton` → EN du bloc ADD, entrées 1 et ComptPiece, sortie → ComptPiece. Pas de R_TRIG en ladder.
- **Comparaisons en ladder** : contact **TRUE** → EQ / GT / GE (entrées : ComptPiece1, 100 ou MaxComt) → bobine (FinCompteurAdd…).
- **En ST** : `rtrigBouton(CLK := bBouton); IF rtrigBouton.Q THEN nCompteur := nCompteur + 1; END_IF` et `Fin_nCompte1 := nCompteur = 100;`.
- **TON en ladder** (LD_Timer) : contact → IN, `T#1.4S` ou variable `Delai` → PT, Q → bobine optionnelle (T1Terminer). TOF montré aussi.
