# Grafcet 23 – Ladder complet de P_GrPrinc (Machine Expert)

Entre parenthèses sous un contact : le canal du banc (I0…I10), voir grafcet23-solution.md › I/O Mapping.

Légende : `] [` = contact NO, `]/[` = contact NF, `( X )` = bobine, `(S)` / `(R)` = bobine Set / Reset.
Forme de chaque étape : **[ (étape d'avant · transition) OU auto-maintien ] → NF étape(s) suivante(s) → bobine**.
Les transitions sont **dans** les réseaux d'étapes (contacts d'entrées, `T0.Q`, `T1.Q`, `C10.Q`, `D10_Inf_D15`, `D10_Egal_D15`).

Valeurs décidées (2026-12-03) : T0 = 4.9 s, T1 = 10 s, D15 = 5 passages (5 × 3 tours = 15 tours),
C10 remis à 0 à chaque passage, Cmpt_envel remis à 0 en E0, distributeurs bistables, GO_M_Auto dans le GVL.

## VAR et GVL prêts à coller (version ladder)
```
PROGRAM P_GrPrinc
VAR
    // ---- Étapes du Grafcet 23 ----
    Et00 : BOOL; // Attente
    Et01 : BOOL; // Fermer la porte et éteindre Lum Err
    Et02 : BOOL; // Monter le cyl principal
    Et03 : BOOL; // Mise en haute pression 5300 lbs
    Et04 : BOOL; // Maintien 4.9 s haute pression
    Et05 : BOOL; // Réduire pression 0 lbs
    Et06 : BOOL; // Activer lumière d'erreur
    Et07 : BOOL; // Activer moteur de torsion (3 tours)
    Et08 : BOOL; // Compter les passages
    Et09 : BOOL; // Descendre cyl principal
    Et10 : BOOL; // Ouvrir la porte

    // ---- Minuteries / compteur / front ----
    T0     : TON;    // TIM 0 #49 : 4.9 s haute pression (étape 4)
    T1     : TON;    // TIM 1 #10 : 10 s lumière d'erreur (étape 6)
    C10    : CTU;    // CNT 10 #24 : 24 x 1/8 de tour = 3 tours (étape 7)

    // ---- Comparaisons (réseaux 0a / 0b) ----
    D10_Inf_D15  : BOOL; // Cmpt_envel < DataMemory15 : il reste des passages (→ E3)
    D10_Egal_D15 : BOOL; // Cmpt_envel = DataMemory15 : fini (→ E9)

    // ---- Premier cycle (méthode du prof) ----
    Fs : BOOL; // FALSE au démarrage : /Fs active E0, puis Et00 → (S) Fs
END_VAR
```
```
VAR_GLOBAL
    GO_M_Auto    : BOOL;      // D024.01 : mode opérateur automatique
    Cmpt_envel   : INT;       // D10 / M10 : passages déjà faits (0 à 5)
    DataMemory15 : INT := 5;  // D15 / M15 : cible = 5 passages x 3 tours = 15 tours
END_VAR
```
Les entrées/sorties ne vont pas dans le VAR : elles se nomment dans I/O Mapping (Module_1 / Module_2).

## Checklist : tout ce que le grafcet exige
| Élément du grafcet | Réseau(x) |
|---|---|
| 11 étapes E0 → E10 | Réseaux E0 … E10 |
| 13 transitions | voir le tableau suivant |
| TIM 0 #49 (étape 4) | Action A1 – T0 |
| TIM 1 #10 (étape 6) | Action A2 – T1 |
| CNT 10 #24 sur D0.1 (étape 7) | Action A3 – C10 |
| @++B D10 (étape 8) | Action A4 – contact P + ADD |
| = D10 D15 / < D10 D15 | Réseaux 0a (LT) / 0b (EQ) |
| Remise à 0 de D10 (nouveau cycle) | Action A5 – MOVE |
| 100.2, 100.3, 100.5, 100.6, 100.7, 101.4 | Sorties S1 … S6 |
| SET 101.1 (E6) / RSET 101.1 (E1) | Sortie S7 – LumErr |
| Démarrage (méthode du prof) | contact NF `Fs` dans E0 + réseau `Et00 → (S) Fs` |

| Transition | Condition | Contacts | Dans le réseau |
|---|---|---|---|
| 0 → 1 | D0.A·D0.B·24.01·D0.0 | BoutonMain1, BoutonMain2, GO_M_Auto, Ph_PresPiece | E1 |
| 1 → 2 | D0.8 | RsPorteHaute | E2 |
| 2 → 3 | D0.2 | RsPrincHaut | E3 |
| 3 → 4 | D0.6 | PresAtt | E4 |
| 4 → 5 | T0 | T0.Q | E5 |
| 5 → 6 | /D0.7·D0.4 | ]/[ CaptDef, Press0 | E6 |
| 5 → 7 | D0.7·D0.4 | CaptDef, Press0 | E7 |
| 6 → 9 | T1 | T1.Q | E9 |
| 7 → 8 | C10 | C10.Q | E8 |
| 8 → 3 | D10 < D15 | D10_Inf_D15 | E3 |
| 8 → 9 | D10 = D15 | D10_Egal_D15 | E9 |
| 9 → 10 | D0.3 | RsPrincBas | E10 |
| 10 → 0 | D0.9 | RsPorteBasse | E0 |

## Ordre des réseaux dans P_GrPrinc
1. Réseaux 0a/0b (comparaisons) → 2. Étapes E0…E10 → 3. Actions A1…A5 → 4. Sorties S1…S7 → 5. Réseau Fs

VAR de P_GrPrinc : Et00…Et10 : BOOL ; T0, T1 : TON ; C10 : CTU ; D10_Inf_D15, D10_Egal_D15 : BOOL ; Fs : BOOL (first scan, méthode du prof).
GVL : GO_M_Auto : BOOL ; Cmpt_envel : INT ; DataMemory15 : INT := 5.

## Réseau 0a / 0b – Comparaisons D10 / D15 (avant les étapes) – façon du prof
Copié de son projet « Exercice_Compteur » (POU LD_Compteur) : un contact **TRUE** alimente le bloc de comparaison, les 2 nombres entrent à gauche, la sortie va dans une bobine.
À ajouter au VAR : `D10_Inf_D15 : BOOL;` (il reste des passages) et `D10_Egal_D15 : BOOL;` (fini)

**0a**
```
                     +-------------+
     TRUE            |     LT      |
 |---] [-------------|             |-------------( D10_Inf_D15 )---|
        Cmpt_envel --|             |
      DataMemory15 --|             |
                     +-------------+
```
**0b** (copie de 0a : LT → EQ, et la bobine)
```
                     +-------------+
     TRUE            |     EQ      |
 |---] [-------------|             |-------------( D10_Egal_D15 )--|
        Cmpt_envel --|             |
      DataMemory15 --|             |
                     +-------------+
```
Dans Machine Expert :
1. **Ctrl+T** (nouveau réseau) → **Ctrl+K** → taper `TRUE` (contact toujours fermé)
2. Clic droit à droite du contact → **Insérer un bloc** (ou Boîte à outils) → taper `LT` → OK : le contact se branche sur la 1re broche du bloc
3. Les 2 `???` à gauche → `Cmpt_envel` (haut) et `DataMemory15` (bas)
4. Sélectionner la sortie du bloc → **Ctrl+A** (bobine) → `D10_Inf_D15` → BOOL
5. Ctrl+C / Ctrl+V du réseau → changer `LT` en `EQ` et la bobine en `D10_Egal_D15`

## E0 – Attente
**Fs** = le « 1erCycle » de l'équation, **méthode du prof** (PDF « Séquence LADDER »). `Fs : BOOL;` vaut FALSE à la mise en marche → le contact **NF** `/Fs` laisse passer → E0 s'allume. Le réseau « Fs » (à la fin) fait `Et00 → (S) Fs` : dès que E0 est active, Fs passe à TRUE pour toujours et ne réactive plus jamais E0 tout seul.

`E0 = [(E10·D0.9) + 1erCycle + E0] · /E1`
```
     Et10      RsPorteBasse            Et01
 |---] [---------] [--------+----------]/[-----------( Et00 )---|
                  (I8)      |
 |   Fs                     |
 |---]/[--------------------+
 |                          |
 |   Et00                   |
 |---] [--------------------+
```

## E1 – Fermer la porte, éteindre Lum Err
`E1 = [(E0·D0.A·D0.B·24.01·D0.0) + E1] · /E2`
```
     Et00   BoutonMain1 BoutonMain2 GO_M_Auto Ph_PresPiece      Et02
 |---] [------] [---------] [---------] [--------] [-----+------]/[------( Et01 )---|
              (I9)        (I10)     (GVL)      (I0)      |
 |   Et01                                                |
 |---] [-------------------------------------------------+
```

## E2 – Monter le cylindre principal
`E2 = [(E1·D0.8) + E2] · /E3`
```
     Et01    RsPorteHaute          Et03
 |---] [--------] [--------+-------]/[-----------( Et02 )---|
                (I7)       |
 |   Et02                  |
 |---] [-------------------+
```

## E3 – Haute pression 5300 lbs (2 activations)
`E3 = [(E2·D0.2) + (E8·(D10<D15)) + E3] · /E4`
```
     Et02    RsPrincHaut           Et04
 |---] [--------] [--------+-------]/[-----------( Et03 )---|
                (I2)       |
 |   Et08      D10_Inf_D15 |
 |---] [--------] [--------+
 |   Et03                  |
 |---] [-------------------+
```

## E4 – Maintien haute pression
`E4 = [(E3·D0.6) + E4] · /E5`
```
     Et03      PresAtt             Et05
 |---] [--------] [--------+-------]/[-----------( Et04 )---|
                (I5)       |
 |   Et04                  |
 |---] [-------------------+
```

## E5 – Réduire la pression (divergence en OU)
`E5 = [(E4·T0) + E5] · /E6 · /E7`
```
     Et04       T0.Q               Et06     Et07
 |---] [--------] [--------+-------]/[------]/[------( Et05 )---|
 |   Et05                  |
 |---] [-------------------+
```

## E6 – Lumière d'erreur (pièce PAS OK)
`E6 = [(E5·/D0.7·D0.4) + E6] · /E9`
```
     Et05     CaptDef    Press0            Et09
 |---] [-------]/[--------] [-----+--------]/[-------( Et06 )---|
               (I6)       (I4)    |
 |   Et06                         |
 |---] [--------------------------+
```

## E7 – Moteur de torsion (pièce OK)
`E7 = [(E5·D0.7·D0.4) + E7] · /E8`
```
     Et05     CaptDef    Press0            Et08
 |---] [-------] [--------] [-----+--------]/[-------( Et07 )---|
               (I6)       (I4)    |
 |   Et07                         |
 |---] [--------------------------+
```

## E8 – Compter les cycles (2 sorties possibles)
`E8 = [(E7·C10) + E8] · /E3 · /E9`
```
     Et07       C10.Q              Et03     Et09
 |---] [--------] [--------+-------]/[------]/[------( Et08 )---|
 |   Et08                  |
 |---] [-------------------+
```

## E9 – Descendre le cylindre principal (convergence en OU)
`E9 = [(E6·T1) + (E8·(D10=D15)) + E9] · /E10`
```
     Et06       T1.Q               Et10
 |---] [--------] [--------+-------]/[-----------( Et09 )---|
 |   Et08     D10_Egal_D15 |
 |---] [--------] [--------+
 |   Et09                  |
 |---] [-------------------+
```

## E10 – Ouvrir la porte
`E10 = [(E9·D0.3) + E10] · /E0`
```
     Et09     RsPrincBas           Et00
 |---] [--------] [--------+-------]/[-----------( Et10 )---|
                (I3)       |
 |   Et10                  |
 |---] [-------------------+
```

## Actions

### A1 – T0 : maintien haute pression (TIM 0 #49 = 4.9 s)
```
                     T0
                 +---------+
     Et04        |   TON   |
 |---] [---------|IN      Q|---      (T0.Q → transition 4 → 5, réseau E5)
                 |         |
      T#4900MS --|PT     ET|---
                 +---------+
```

### A2 – T1 : lumière d'erreur (TIM 1 #10 = 10 s)
```
                     T1
                 +---------+
     Et06        |   TON   |
 |---] [---------|IN      Q|---      (T1.Q → transition 6 → 9, réseau E9)
                 |         |
         T#10S --|PT     ET|---
                 +---------+
```

### A3 – C10 : 24 × 1/8 de tour = 3 tours (CNT 10 #24, entrée D0.1) – façon du prof
Comme son « CompteurLD » : CU et RESET reçoivent chacun **leur propre contact** venant du rail.
```
                                C10
                           +---------+
     Et07   Ph_CompteTour  |   CTU   |
 |---] [-------] [---------|CU      Q|---      (C10.Q → transition 7 → 8, réseau E8)
             (I1)          |         |
     Et07                  |         |
 |---]/[-------------------|RESET  CV|---      (CV : rien à brancher, c'est une sortie)
                      24 --|PV       |
                           +---------+
```
- RESET = contact **NF** `Et07` : compteur remis à 0 dès qu'on n'est plus en E7.
- Q et CV sont des **sorties** : rien à y mettre.

### A4 – @++B D10 : +1 une seule fois en entrant en E8 – façon du prof
Comme son réseau ADD (POU LD_Compteur) : un **contact front montant (P)** directement devant le bloc ADD. Pas besoin de R_TRIG en ladder (le prof garde R_TRIG pour le ST).
```
                   +---------------+
     Et08          |      ADD      |
 |---]P[-----------|EN          ENO|
                1 -|               |
       Cmpt_envel -|            OUT|-- Cmpt_envel
                   +---------------+
```
- `]P[` = contact qui laisse passer **un seul scan** quand Et08 passe de 0 à 1 (le « @ » du grafcet).
- Pour l'obtenir : insérer un contact `Et08`, puis clic droit sur le contact → **Front montant** (ou contact « P » dans la Boîte à outils).

### A5 – Remise à 0 du compteur de passages (nouveau cycle = E0)
```
                   +---------------+
     Et00          |     MOVE      |
 |---] [-----------|EN          ENO|
                0 -|IN          OUT|-- Cmpt_envel
                   +---------------+
```

## Sorties (OU des étapes, chaque sortie écrite une seule fois)

### S1 – CylPrincMonte (Q0 %QX4.0, 100.2, SolA−) = E2 + E3 + E4
```
     Et02                                   CylPrincMonte
 |---] [---+--------------------------------( )------|
     Et03  |
 |---] [---+
     Et04  |
 |---] [---+
```
### S2 – CylPrincDesc (Q1 %QX4.1, 100.3, SolA+) = E5 + E9
```
     Et05                                   CylPrincDesc
 |---] [---+--------------------------------( )------|
     Et09  |
 |---] [---+
```
### S3 – CylRotation (Q2 %QX4.2, 100.5) = E7
```
     Et07                                   CylRotation
 |---] [------------------------------------( )------|
```
### S4 – CylPorteOuv (Q3 %QX4.3, 100.6, SolB+) = E10
```
     Et10                                   CylPorteOuv
 |---] [------------------------------------( )------|
```
### S5 – CylPorteFerm (Q4 %QX4.4, 100.7, SolB−) = E1
```
     Et01                                   CylPorteFerm
 |---] [------------------------------------( )------|
```
### S6 – SolPression (Q6 %QX4.6, 101.4) = E3 + E4
```
     Et03                                   SolPression
 |---] [---+--------------------------------( )------|
     Et04  |
 |---] [---+
```
### S7 – LumErr (Q5 %QX4.5, 101.1) : SET en E6, RSET en E1
```
     Et06                                   LumErr
 |---] [------------------------------------(S)------|
     Et01                                   LumErr
 |---] [------------------------------------(R)------|
```

## Réseau Fs – fin du démarrage (méthode du prof, après les étapes)
```
     Et00                                   Fs
 |---] [------------------------------------(S)------|
```
