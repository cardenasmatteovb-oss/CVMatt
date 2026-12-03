# Grafcet 23 – Les 11 réseaux d'étapes en ladder (E0 → E10)

Légende : `] [` = contact NO, `]/[` = contact NF, `( X )` = bobine, `(R)` = bobine Reset.
Chaque réseau suit la même forme : **[ Activation(s) OU auto-maintien ] → NF de l'étape suivante → bobine**.

## Réseau 0 – Comparaisons D10 / D15 (avant les étapes)
Le ladder n'a pas de « contact de comparaison » : on calcule 2 BOOL avant les étapes.
À ajouter au VAR : `bBoucle : BOOL;` et `bFini : BOOL;`

```
        +--------------+
        |      LT      |                                   bBoucle
 |------| EN           |-----------------------------------( )-----|
 |      | Cmpt_envel   |   (Cmpt_envel < DataMemory15)
 |      | DataMemory15 |
        +--------------+
        +--------------+
        |      EQ      |                                   bFini
 |------| EN           |-----------------------------------( )-----|
 |      | Cmpt_envel   |   (Cmpt_envel = DataMemory15)
 |      | DataMemory15 |
        +--------------+
```

## E0 – Attente
`E0 = [(E10·D0.9) + 1erCycle + E0] · /E1`
```
     Et10      RsPorteBasse            Et01
 |---] [---------] [--------+----------]/[-----------( Et00 )---|
 |                          |
 |   bInit                  |
 |---] [--------------------+
 |                          |
 |   Et00                   |
 |---] [--------------------+
```

## E1 – Fermer la porte, éteindre Lum Err
`E1 = [(E0·D0.A·D0.B·24.01·D0.0) + E1] · /E2`
```
     Et00   BoutonMain1 BoutonMain2 GO_M_Auto Ph_PresPiece      Et02
 |---] [------] [---------] [---------] [--------] [-----+------]/[------( Et01 )---|
 |                                                       |
 |   Et01                                                |
 |---] [-------------------------------------------------+
```

## E2 – Monter le cylindre principal
`E2 = [(E1·D0.8) + E2] · /E3`
```
     Et01    RsPortehaute          Et03
 |---] [--------] [--------+-------]/[-----------( Et02 )---|
 |   Et02                  |
 |---] [-------------------+
```

## E3 – Haute pression 5300 lbs (2 activations)
`E3 = [(E2·D0.2) + (E8·(D10<D15)) + E3] · /E4`
```
     Et02    RsPrincHaut           Et04
 |---] [--------] [--------+-------]/[-----------( Et03 )---|
 |   Et08      bBoucle     |
 |---] [--------] [--------+
 |   Et03                  |
 |---] [-------------------+
```

## E4 – Maintien haute pression
`E4 = [(E3·D0.6) + E4] · /E5`
```
     Et03      PresAtt             Et05
 |---] [--------] [--------+-------]/[-----------( Et04 )---|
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
 |   Et06                         |
 |---] [--------------------------+
```

## E7 – Moteur de torsion (pièce OK)
`E7 = [(E5·D0.7·D0.4) + E7] · /E8`
```
     Et05     CaptDef    Press0            Et08
 |---] [-------] [--------] [-----+--------]/[-------( Et07 )---|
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
 |   Et08       bFini      |
 |---] [--------] [--------+
 |   Et09                  |
 |---] [-------------------+
```

## E10 – Ouvrir la porte
`E10 = [(E9·D0.3) + E10] · /E0`
```
     Et09     RsPrincBas           Et00
 |---] [--------] [--------+-------]/[-----------( Et10 )---|
 |   Et10                  |
 |---] [-------------------+
```

## Dernier réseau du POU – fin du 1er cycle
```
     bInit                                        bInit
 |---] [------------------------------------------(R)------|
```
