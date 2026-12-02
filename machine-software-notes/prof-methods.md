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
