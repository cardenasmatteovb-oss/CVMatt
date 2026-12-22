# Conception du programme – Machine 5 montage 2 (Machine Expert, M241)

Méthode du prof (voir ../prof-methods.md) : grafcets en **SFC**, les grafcets ne pilotent **pas** les sorties physiques : ils écrivent des **demandes** (`qGP_…`, `qGI_…`). Un POU ladder `P_Sorties` écrit chaque sortie **une seule fois**, avec 3 branches (Init / Auto / Manuel).

## Matériel / I/O Mapping (noms corrigés)
- TM3DI16_1 (I0…I15 = %IX40.0…%IX41.7) : tableau p. 7 du document, avec `c_Rs_Bute_CylB_in/out`, `c_Ph_SurConv`, `c_Ph_DansMag`
- TM3DQ16R (Q0…Q7 = %QX8.0…%QX8.7) : `q_CylA_Chute3_out`, `q_CylB_Bute_out`, `q_CylC_Chute2_out`, `q_CylD_Chute1_out`, `q_CylE_Mag_out`, `q_CylE_Mag_in`, `q_Conv_Avance`, `q_Conv_Recule`
- TM3DI16_2 : I0 = `b_Depart` ; I1…I3 proposés pour les modes (`b_Init`, `b_Auto`, `b_Manuel`) **ou** boutons IHM → à confirmer

## Ordre d'appel dans MAST
`P_GrOpe` → `P_GrInit` → `P_GrPrinc` → `P_Sorties`

## GVL
```
VAR_GLOBAL
    // Modes (IHM ou entrées TM3DI16_2, à confirmer)
    b_Init, b_Auto, b_Manuel : BOOL;
    // Boutons manuels (IHM)
    b_Man_CylA, b_Man_CylB, b_Man_CylC, b_Man_CylD : BOOL;
    b_Man_CylE_out, b_Man_CylE_in, b_Man_ConvAv, b_Man_ConvRe : BOOL;
    // Machine en position initiale (écrit par P_GrInit)
    EtaInit : BOOL;
    // Tous les vérins rentrés
    CI : BOOL;
END_VAR
```

## 1. P_GrOpe (SFC) – grafcet opérateur
```
 [M_Init]  (étape initiale)
    ├── b_Auto AND EtaInit ──> [M_Auto] ── b_Init AND P_GrPrinc.GrP00.x ──> saut M_Init
    └── b_Manuel           ──> [M_Manuel] ── b_Init ──> saut M_Init
```
- On ne quitte Auto **qu'en fin de cycle** (GrP00 actif) : pas de pièce abandonnée au milieu.
- Lecture ailleurs : `P_GrOpe.M_Auto.x`, `P_GrOpe.M_Init.x`, `P_GrOpe.M_Manuel.x`.

## 2. P_GrInit (SFC) – grafcet d'initialisation (« grafcet machine »)
| Étape | Action (qualif.) | Transition vers la suivante |
|---|---|---|
| GI00 (initiale) | – | `P_GrOpe.M_Init.x` |
| GI01 | N `qGI_CylE_Mag_in` (A–D rentrent seuls : ressort, sorties à 0) | `CI` |
| GI02 | N `EtaInit` | `NOT P_GrOpe.M_Init.x` → saut GI00 |

## 3. P_GrPrinc (SFC) – grafcet principal (niveau 2.5)
| Étape | Actions N | Transition sortante |
|---|---|---|
| GrP00 (initiale) | – | `P_GrOpe.M_Auto.x AND b_Depart AND c_Ph_DansMag AND CI` |
| GrP01 | qGP_CylE_Mag_out | `c_Rs_Mag_CylE_out AND c_Ph_SurConv` |
| GrP02 | qGP_CylE_Mag_in, qGP_Conv_Avance | **divergence OU (exclusive)** : →GrP03 `c_Ph_PasNoir AND NOT c_Px_Chute1` ; →GrP06 `c_Ca_Chute3 AND NOT c_Ph_PasNoir AND NOT c_Px_Chute1` ; →GrP08 `c_Px_Chute1` |
| GrP03 (bleue) | qGP_CylB_Bute_out, qGP_Conv_Avance | `c_Rs_Bute_CylB_out AND T2.Q` (T2 à confirmer) |
| GrP04 | qGP_Conv_Recule | `T1.Q` |
| GrP05 | qGP_CylD_Chute1_out | `c_Rs_Chute1_CylD_out` → saut GrP00 |
| GrP06 (noire) | qGP_Conv_Recule | `c_Ph_AvChute2` |
| GrP07 | qGP_CylC_Chute2_out | `c_Rs_Chute2_CylC_out` → saut GrP00 |
| GrP08 (métal) | qGP_Conv_Avance | `c_Ca_Chute3` |
| GrP09 | qGP_CylA_Chute3_out | `c_Rs_Chute3_CylA_out` → saut GrP00 |

- Variables locales de P_GrPrinc : les `qGP_…` (BOOL), `T1`, `T2` (TON).
- Les actions N sur une variable BOOL : glisser l'association d'action à droite de l'étape, qualificatif **N**, nom de la variable (PDF « Ajout d'action »).
- Transitions : texte direct, ou transition intégrée en LD pour voir en ligne quel contact passe (préférence du prof, PDF « Ajout de Transition »).
- Point à confirmer : remettre P_GrPrinc à l'étape 0 quand on passe en Init (variable implicite SFC `SFCInit`).

## 4. P_Sorties (LD) – format du prof
Temporisations (en premier, appelées en continu pour qu'elles se remettent à 0) :
```
 P_GrPrinc.GrP04.x ──[TON T1, PT = T#1500MS (à mesurer)]
 P_GrPrinc.GrP03.x · c_Rs_Bute_CylB_out ──[TON T2, PT = T#500MS (à confirmer)]
```
(T1 / T2 déclarés dans P_GrPrinc ou dans P_Sorties : choisir un endroit, lire `.Q` avec le nom complet.)

CI : `c_Rs_Chute3_CylA_in · c_Rs_Bute_CylB_in · c_Rs_Chute2_CylC_in · c_Rs_Chute1_CylD_in · c_Rs_Mag_CylE_in ──( CI )`

Une sortie par réseau, 3 branches en parallèle :
| Sortie | Branche Auto | Branche Init | Branche Manuel |
|---|---|---|---|
| q_CylA_Chute3_out | M_Auto.x · P_GrPrinc.qGP_CylA_Chute3_out | – | M_Manuel.x · b_Man_CylA |
| q_CylB_Bute_out | M_Auto.x · qGP_CylB_Bute_out | – | M_Manuel.x · b_Man_CylB |
| q_CylC_Chute2_out | M_Auto.x · qGP_CylC_Chute2_out | – | M_Manuel.x · b_Man_CylC |
| q_CylD_Chute1_out | M_Auto.x · qGP_CylD_Chute1_out | – | M_Manuel.x · b_Man_CylD |
| q_CylE_Mag_out | M_Auto.x · qGP_CylE_Mag_out | – | M_Manuel.x · b_Man_CylE_out · /b_Man_CylE_in |
| q_CylE_Mag_in | M_Auto.x · qGP_CylE_Mag_in | M_Init.x · P_GrInit.qGI_CylE_Mag_in | M_Manuel.x · b_Man_CylE_in · /b_Man_CylE_out |
| q_Conv_Avance | M_Auto.x · qGP_Conv_Avance | – | M_Manuel.x · b_Man_ConvAv · /b_Man_ConvRe |
| q_Conv_Recule | M_Auto.x · qGP_Conv_Recule | – | M_Manuel.x · b_Man_ConvRe · /b_Man_ConvAv |

- Exemple de réseau (comme le PDF du prof) :
```
 P_GrOpe.M_Auto.x    P_GrPrinc.qGP_CylE_Mag_in              q_CylE_Mag_in
 |--] [-----------------] [------------------+-----------------( )----|
 P_GrOpe.M_Init.x    P_GrInit.qGI_CylE_Mag_in|
 |--] [-----------------] [------------------+
 P_GrOpe.M_Manuel.x  b_Man_CylE_in  b_Man_CylE_out
 |--] [-----------------] [-----------]/[----+
```
- **Verrouillages** en manuel : E sort / E rentre jamais ensemble ; convoyeur avance / recule jamais ensemble.

## Scénarios de simulation
1. Démarrage : M_Init actif → GI01 (E rentre) → forcer les 5 capteurs « in » → CI → EtaInit.
2. b_Auto → M_Auto. b_Depart + c_Ph_DansMag → GrP01…
3. **Bleue** : c_Ph_PasNoir → GrP03 → butée sortie + T2 → GrP04 (recul T1) → GrP05 → D sorti → GrP00.
4. **Noire** : c_Ca_Chute3 seul → GrP06 → c_Ph_AvChute2 → GrP07 → C sorti → GrP00.
5. **Métal** : c_Px_Chute1 → GrP08 → c_Ca_Chute3 → GrP09 → A sorti → GrP00.
6. b_Init pendant un cycle : M_Auto reste jusqu'à GrP00, puis Init.
7. Manuel : chaque bouton pilote sa sortie ; verrouillages E et convoyeur.
