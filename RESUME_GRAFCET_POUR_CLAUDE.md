# RÉSUMÉ COMPLET – Grafcet → équations → ladder (Machine Expert)
*À coller dans Claude pour lui donner tout le contexte. Résumé d'une conversation du 7 au 18 décembre 2026.*

---

## 0. Instructions pour Claude (qui lit ce résumé)
- Je suis étudiant en automatisme industriel au cégep. Explique-moi en **français simple**, étape par étape.
- Logiciel : **EcoStruxure Machine Expert – Logic Builder** (V25.0 = ME 2.6), langage **LADDER** (le prof veut du ladder).
  Matériel : **M241 (TM241CE24R)** + IO_Bus : **Module_1 = TM3DI16/G** (entrées), **Module_2 = TM3DQ16R/G** (sorties).
  Le devoir se fait aussi dans **Automation Studio** (automate LS ELECTRIC) et dans un **Excel** d'équations.
- Règles sur mon PC : le dossier « **Machine Expert** » / « Automatisme industriel – Machine Expert » est en **lecture seule**
  (on ne le modifie pas). Tout ce qu'on sauvegarde va dans le dossier « **3-TravailCode** ».
  **Avant de toucher au projet, demande-moi de faire une copie de sauvegarde du `.project`.**
- Respecte la **façon de faire du prof** (section 3) : c'est ce qu'il corrige.
- Ne change pas les décisions déjà validées par le prof (section 4.2) sans me demander.

---

## 1. La méthode : du Grafcet aux équations

### 1.1 Forme générale d'une étape
## **Eₙ = [(Eₙ₋₁ · Xₙ) + Eₙ] · /Eₙ₊₁**

| Symbole | Sens |
|---|---|
| Eₙ | l'étape qu'on écrit |
| Eₙ₋₁ | l'étape d'avant |
| Xₙ | la transition (réceptivité) entre l'étape d'avant et Eₙ |
| Eₙ₊₁ | l'étape d'après |
| `·` ou `*` | ET |
| `+` | OU |
| `/` | NON |

3 morceaux :
1. **(Eₙ₋₁ · Xₙ)** = **activation** : on arrive dans l'étape (étape d'avant active ET condition vraie).
2. **+ Eₙ** = **auto-maintien** : l'étape reste allumée toute seule.
3. **· /Eₙ₊₁** = **désactivation** : l'étape s'éteint quand la suivante s'allume.

Exemple du prof : `E1 = [(E0*SAM)+E1]*/E2`.
Exemple : `E2 = [(E1*D0.8) + E2] */E3` → E1 active et porte fermée → E2 ; E2 se garde ; E3 l'éteint.

### 1.2 Cas spéciaux (toujours vérifier)
| Situation | Comment l'écrire | Exemple Grafcet 23 |
|---|---|---|
| **Étape initiale** | ajouter un bit « 1er cycle » en OU | `E0 = [(E10*D0.9) + 1erCycle + E0] */E1` |
| **Divergence en OU** (une étape → 2 choix) | l'étape est éteinte par **chacune** de ses suivantes : `· /Ea · /Eb` | `E5 = [(E4*T0) + E5] */E6*/E7` |
| **Convergence en OU** (2 chemins → une étape) | **2 activations** en OU | `E9 = [(E6*T1) + (E8*(D10=D15)) + E9] */E10` |
| **Boucle de retour** | l'étape d'arrivée a 2 activations, l'étape de départ a 2 désactivations | E3 (depuis E2 et E8), E8 `*/E3*/E9` |
| **Boucle entre 2 étapes consécutives** (ex. E8 → E7) | ⚠ la forme « /suivante » se bloque (E7·/E8 et E8·/E7 s'empêchent) → désactiver par la réceptivité | – |
| **Suivre les flèches de retour** jusqu'à leur point d'arrivée **avant** d'écrire | erreur déjà faite : la boucle `< D10 D15` remonte à **E3**, pas E7 | – |

### 1.3 Les actions / sorties
- **Chaque sortie est écrite UNE SEULE FOIS** dans le programme = **OU des étapes** où elle est active.
  Ex. `CylPrincMonte = E2 + E3 + E4`. (Écrire par sortie, pas par étape : `100.2*101.4` veut dire « 100.2 ET 101.4 », pas une liste.)
- **Sortie mémorisée** (SET / RSET) : bobine **(S)** dans une étape, bobine **(R)** dans une autre. Seule sortie qui peut
  apparaître 2 fois (S et R ne sont jamais actives en même temps).
- **Minuterie** (TIM) → bloc **TON** : IN = étape, PT = temps, Q = fin du temps (sert de transition).
- **Compteur** (CNT) → bloc **CTU** : CU = impulsions, PV = consigne, RESET, Q = CV ≥ PV.
  ⚠ penser **quand le remettre à 0** (sinon au 2e passage il est déjà plein).
- **`@`** dans le grafcet = **front montant** (une seule fois). `@++B D10` = +1 une seule fois en entrant dans l'étape.
  Sans le front, ça ajouterait +1 à chaque scan (des centaines de fois).
- **Comparaisons** de mots (INT) : un contact ne lit qu'un BOOL → bloc **LT / EQ / GT…** dont le résultat va dans une
  bobine BOOL, utilisée ensuite comme contact dans la transition.
- **Distributeurs bistables** (double solénoïde, ex. SolA+/SolA−) : ils gardent leur position, donc chaque sortie n'est
  active que dans ses étapes. Si un distributeur est **monostable** (à ressort), il faut maintenir la sortie dans toutes
  les étapes concernées.

### 1.4 Notation Excel (feuille « Equation » du fichier du prof)
- `*` = ET, `+` = OU, `/` = NON, crochets `[ ]` autour de l'activation + auto-maintien.
- ⚠ Une cellule Excel qui commence par `=`, `+` ou `-` devient une formule → mettre `'` devant.
- Le générateur du prof (colonne P) commence à Et01 → **ajouter Et00 soi-même**.
- Le prof veut aussi **une capture d'un réseau d'étape** et **une capture d'un réseau d'action**.

---

## 2. Traduction en LADDER

### 2.1 Un réseau d'étape
Contacts d'activation **en série**, auto-maintien **en parallèle autour**, NF de l'étape suivante **en série après**, bobine.
```
     E1        D0.8              E3
 |---] [-------] [-------+-------]/[--------( E2 )---|
 |   E2                  |
 |---] [-----------------+
```
- Série = ET, parallèle = OU, contact fermé `]/[` = NON.
- ⚠ Erreur déjà faite : mettre le NF **dans** la branche parallèle. Il doit être **en série après** la branche.
- Légende : `] [` contact NO, `]/[` contact NF, `]P[` front montant, `( )` bobine, `(S)` Set, `(R)` Reset.

### 2.2 Ordre des réseaux dans le POU
1. Comparaisons (blocs LT/EQ) → 2. Étapes E0…En → 3. Actions (TON, CTU, ADD, MOVE) → 4. Sorties → 5. Réseau Fs.

---

## 3. Les méthodes du prof (à respecter)

### 3.1 Premier cycle = `Fs` (PDF « Séquence LADDER », Exercice 5)
- `Fs : BOOL;` vaut FALSE au démarrage.
- Dans le réseau de **E0** : une branche **NF `/Fs`** en parallèle → E0 s'allume au 1er scan.
- **Après** les étapes : réseau `Et0 → (S) Fs` (bobine **SET**, pas normale !) → Fs reste TRUE pour toujours.
- Alternative montrée : `xFirstCycle : BOOL := TRUE;` + remise à FALSE.

### 3.2 Comparaisons en ladder (projet « Exercice_Compteur », POU LD_Compteur)
Un contact **TRUE** alimente le bloc, les 2 nombres entrent à gauche, la sortie va dans une bobine.
```
                     +-------------+
     TRUE            |     LT      |
 |---] [-------------|             |-------------( D10_Inf_D15 )---|
        Cmpt_envel --|             |
      DataMemory15 --|             |
                     +-------------+
```

### 3.3 Compteur CTU en ladder
CU et RESET reçoivent **chacun leur propre contact** venant du rail. PV = constante ou variable. Q et CV sont des sorties
(rien à y brancher, Q peut aller dans une bobine optionnelle).

### 3.4 Incrément avec ADD
Un **contact front montant (P)** directement devant le bloc ADD (pas de R_TRIG en ladder ; le prof garde R_TRIG pour le ST).
```
                   +---------------+
     Et08          |      ADD      |
 |---]P[-----------|EN          ENO|
                1 -|               |
       Cmpt_envel -|            OUT|-- Cmpt_envel
                   +---------------+
```
En ST : `rtE8(CLK := Et08); IF rtE8.Q THEN Cmpt_envel := Cmpt_envel + 1; END_IF`

### 3.5 TON en ladder (POU LD_Timer)
Contact → IN, `T#1.4S` ou une variable → PT, Q → bobine optionnelle.

### 3.6 Sorties
- Exercice 5 : un réseau par sortie, `Et1 → ( q_LumBlanche )` (préfixe **q_**).
- ⭐ Ce que le prof demande à terme : un **POU de sorties séparé**, chaque sortie = **OU de 3 branches, une par mode** :
```
|--[P_GrOpe.M_Auto.x]---[P_GrPrinc.qGP_SolIaChaDesc]--+------( SolIaChaDesc )  %QX0.0
|--[P_GrOpe.M_Init.x]---[EtaInit]---------------------+
|--[P_GrOpe.M_Manuel.x]-[b_Test]----------------------+
```
  `P_GrOpe` = grafcet opérateur (modes M_Init, M_Auto, M_Manuel) ; `qGP_…` = demande de sortie calculée par le grafcet
  principal. En Init la lumière clignote (bloc BLINK, T#2S / T#3S).

### 3.7 SFC (si on fait le grafcet en SFC)
- Étape lue ailleurs : `NomPOU.NomEtape.x`.
- Qualificatifs d'action : **N** (tant que l'étape est active), **S** (stocké), **R** (reset), **L** (durée limitée),
  **D** (retardé), **P** (impulsion), SD/DS/SL. L, D, SD, DS, SL demandent un temps (`L T#10s`).
- Actions intégrées : E = entrée, X = sortie, triangle bleu = active.
- Transitions : texte (`b_DCY OR M_Auto AND NOT Test`) ou transition intégrée en LD (préférée : on voit le contact en ligne).

### 3.8 Raccourcis Machine Expert (CODESYS, à vérifier dans Outils > Personnaliser > Clavier)
| Raccourci | Action |
|---|---|
| **Ctrl+T** | nouveau réseau (confirmé par le prof) |
| **Ctrl+K** | contact |
| **Ctrl+N** | inverser (NO → NF) |
| **Ctrl+R** | contact en parallèle |
| **Ctrl+A** | bobine |
| Ctrl+M | bobine normale → Set → Reset (?) |
| Ctrl+B | bloc (TON, CTU, ADD…) |
| F2 / Ctrl+Espace | assistant / complétion de variable |
| **F11** | compiler |
| **Alt+F8 / Ctrl+F8** | connexion / déconnexion |
| F5 / Shift+F5 | démarrer / arrêter |
| Ctrl+F7 / F7 / Alt+F7 | écrire une valeur / forcer / annuler le forçage |

Méthode du prof : faire 1 réseau, cliquer sur la **partie rose**, **Ctrl+C / Ctrl+V**, puis changer seulement les noms.
Taper un nom inconnu ouvre « Déclarer une variable » (VAR, BOOL, commentaire).

### 3.9 Étapes de création du projet
1. Configuration : M241 + IO_Bus → Module_1 TM3DI16/G, Module_2 TM3DQ16R/G.
2. **I/O Mapping** de chaque module : nommer les canaux (colonne Variable). Canaux **à la suite** (I0, I1, … / Q0, Q1, …).
3. Application > Ajouter un objet > **Liste de variables globales** (GVL).
4. Application > Ajouter un objet > **POU** (Programme, langage LD).
5. **Configuration de tâche > MAST > Ajouter un appel** → le POU. ⚠ Sinon il n'est **jamais exécuté**.
6. Compiler (F11), simuler, transférer.

### 3.10 Simulation
- **Cocher En ligne > Simulation AVANT Alt+F8.** Sinon : erreur « *A valid address has not been defined* ».
- Alt+F8 (connexion) → F5 (démarrer) → forcer / écrire les entrées.

---

## 4. EXEMPLE COMPLET : Grafcet 23 « Principal de montage de test » (le devoir)

### 4.1 Ce que fait la machine
Poste de test de pièces. On ferme la porte, on monte le cylindre principal, on met la pièce sous haute pression
(5300 lbs) pendant 4.9 s, puis on relâche. Le capteur de déformation (CaptDef) dit si la pièce est bonne :
- **OK** → torsion de 3 tours, 5 fois (15 tours), puis descente et ouverture de la porte.
- **Pas OK** → lumière d'erreur, attente 10 s, puis descente et ouverture.
Grafcet codé à l'adresse **23** (dans Automation Studio : alias Et0…Et10 = D00023.0 … D00023.A).

### 4.2 Décisions validées (confirmées par le prof au cégep)
1. **T0 = TIM 0 #49 = 4.9 s** (`T#4900MS`) ; **T1 = TIM 1 #10 = 10 s** (`T#10S`).
2. **D15 = 5** passages (+1 par passage, 5 × 3 tours = 15 tours).
3. **C10 (CTU, PV 24) remis à 0 hors E7** (RESET = NF Et07), sinon au 2e passage C10.Q est déjà vrai et la torsion est sautée.
4. **D10 (Cmpt_envel) remis à 0 en E0**, sinon au 2e cycle D10 > D15 → ni `<` ni `=` → blocage en E8.
5. **GO_M_Auto** est dans le GVL (à forcer pour tester, ou piloté par l'IHM).
6. **Distributeurs bistables**, sorties simples (OU des étapes).

### 4.3 Signaux et I/O Mapping (câblage réel du banc, canaux à la suite)
| Variable | Grafcet | Rôle | Canal | Adresse ME |
|---|---|---|---|---|
| Ph_PresPiece | D0.0 | pièce présente | I0 | %IX4.0 |
| Ph_CompteTour | D0.1 | impulsion 1/8 de tour | I1 | %IX4.1 |
| RsPrincHaut | D0.2 | cylindre principal haut | I2 | %IX4.2 |
| RsPrincBas | D0.3 | cylindre principal bas | I3 | %IX4.3 |
| Press0 | D0.4 | pression = 0 | I4 | %IX4.4 |
| PresAtt | D0.6 | pression 5300 atteinte | I5 | %IX4.5 |
| CaptDef | D0.7 | déformation OK | I6 | %IX4.6 |
| RsPorteHaute | D0.8 | porte haute (fermée) | I7 | %IX4.7 |
| RsPorteBasse | D0.9 | porte basse (ouverte) | I8 | %IX5.0 |
| BoutonMain1 | D0.A | bouton 2 mains 1 | I9 | %IX5.1 |
| BoutonMain2 | D0.B | bouton 2 mains 2 | I10 | %IX5.2 |
| CylPrincMonte (SolA−) | 100.2 | monter cylindre | Q0 | %QX4.0 |
| CylPrincDesc (SolA+) | 100.3 | descendre cylindre | Q1 | %QX4.1 |
| CylRotation | 100.5 | moteur de torsion | Q2 | %QX4.2 |
| CylPorteOuv (SolB+) | 100.6 | ouvrir porte | Q3 | %QX4.3 |
| CylPorteFerm (SolB−) | 100.7 | fermer porte | Q4 | %QX4.4 |
| LumErr | 101.1 | lumière d'erreur | Q5 | %QX4.5 |
| SolPression | 101.4 | haute pression | Q6 | %QX4.6 |
Internes : GO_M_Auto (24.01), C10 (compteur 1/8 tour), Cmpt_envel (D10), DataMemory15 (D15), T0, T1.
⚠ 100.2 = CylPrincMonte = **SolA−** (pas A+).

### 4.4 Déroulement
| Étape | Rôle | Transition vers la suivante |
|---|---|---|
| E0 | Attente | 0→1 : BoutonMain1 · BoutonMain2 · GO_M_Auto · Ph_PresPiece |
| E1 | Fermer la porte, éteindre LumErr | 1→2 : RsPorteHaute (D0.8) |
| E2 | Monter le cylindre principal | 2→3 : RsPrincHaut (D0.2) |
| E3 | Haute pression 5300 lbs | 3→4 : PresAtt (D0.6) |
| E4 | Maintien 4.9 s | 4→5 : T0.Q |
| E5 | Réduire la pression | 5→6 : /CaptDef · Press0 ; 5→7 : CaptDef · Press0 |
| E6 | Lumière d'erreur (pas OK) | 6→9 : T1.Q (10 s) |
| E7 | Torsion 3 tours (OK) | 7→8 : C10.Q (24 impulsions) |
| E8 | Compter les passages | 8→3 : D10 < D15 ; 8→9 : D10 = D15 |
| E9 | Descendre le cylindre | 9→10 : RsPrincBas (D0.3) |
| E10 | Ouvrir la porte | 10→0 : RsPorteBasse (D0.9) |

### 4.5 Équations (prêtes pour l'Excel)
```
E0 = [(E10*D0.9) + 1erCycle + E0] */E1
E1 = [(E0*D0.A*D0.B*24.01*D0.0) + E1] */E2
E2 = [(E1*D0.8) + E2] */E3
E3 = [(E2*D0.2) + (E8*(D10<D15)) + E3] */E4
E4 = [(E3*D0.6) + E4] */E5
E5 = [(E4*T0) + E5] */E6*/E7
E6 = [(E5*/D0.7*D0.4) + E6] */E9
E7 = [(E5*D0.7*D0.4) + E7] */E8
E8 = [(E7*C10) + E8] */E3*/E9
E9 = [(E6*T1) + (E8*(D10=D15)) + E9] */E10
E10 = [(E9*D0.3) + E10] */E0
```
Sorties :
```
CylPorteFerm (100.7, SolB-) = E1
CylPrincMonte (100.2, SolA-) = E2 + E3 + E4
SolPression (101.4) = E3 + E4
CylPrincDesc (100.3, SolA+) = E5 + E9
CylRotation (100.5) = E7
CylPorteOuv (100.6, SolB+) = E10
SET LumErr (101.1) = E6
RSET LumErr (101.1) = E1
```
Actions internes :
```
T0 (TIM 0 #49) = E4  -> 4.9 s
T1 (TIM 1 #10) = E6  -> 10 s
C10 (CNT 10 #24) : comptage = E7*D0.1 ; reset = /E7 ; consigne = 24 (3 tours)
D10 (@++B) : D10 + 1 sur front montant de E8 ; D10 = 0 en E0
D15 = 5 (5 passages x 3 tours = 15 tours)
```
Captures suggérées pour l'Excel : réseau **E3** ou **E8** (cas spéciaux), réseau **C10 (CTU)** ou **CylPrincMonte**.

**Pourquoi E8 = …·/E3·/E9 ?** Une étape est éteinte par chacune de ses suivantes.
- Sans /E3 : E8 reste active pendant la boucle, plusieurs étapes actives, D10 plus jamais incrémenté (pas de nouveau front).
- Sans /E9 : E8 reste active jusqu'en E0, où D10 revient à 0 → `E8·(D10<D15)` réactive E3 →
  **la machine redémarre toute seule sans les boutons 2 mains**. Dangereux.

### 4.6 VAR et GVL (version ladder)
```
PROGRAM P_GrPrinc
VAR
    Et00, Et01, Et02, Et03, Et04, Et05, Et06, Et07, Et08, Et09, Et10 : BOOL; // étapes
    T0     : TON;    // 4.9 s haute pression (E4)
    T1     : TON;    // 10 s lumière d'erreur (E6)
    C10    : CTU;    // 24 x 1/8 de tour = 3 tours (E7)
    D10_Inf_D15  : BOOL; // Cmpt_envel < DataMemory15 (-> E3)
    D10_Egal_D15 : BOOL; // Cmpt_envel = DataMemory15 (-> E9)
    Fs : BOOL;           // premier cycle (méthode du prof)
END_VAR
```
```
VAR_GLOBAL
    GO_M_Auto    : BOOL;      // 24.01 mode automatique
    Cmpt_envel   : INT;       // D10 : passages faits (0 à 5)
    DataMemory15 : INT := 5;  // D15 : cible
END_VAR
```
Les E/S ne vont pas dans le VAR : elles se nomment dans l'I/O Mapping.
⚠ Les tempos doivent être des **TON** (pas des INT/BOOL).

### 4.7 Tous les réseaux ladder de P_GrPrinc
**0a / 0b – Comparaisons** : TRUE → LT(Cmpt_envel, DataMemory15) → (D10_Inf_D15) ; copie avec EQ → (D10_Egal_D15). (voir 3.2)

**E0**
```
     Et10      RsPorteBasse            Et01
 |---] [---------] [--------+----------]/[-----------( Et00 )---|
 |   Fs                     |
 |---]/[--------------------+
 |   Et00                   |
 |---] [--------------------+
```
**E1**
```
     Et00   BoutonMain1 BoutonMain2 GO_M_Auto Ph_PresPiece      Et02
 |---] [------] [---------] [---------] [--------] [-----+------]/[------( Et01 )---|
 |   Et01                                                |
 |---] [-------------------------------------------------+
```
**E2** : `Et01 · RsPorteHaute` // `Et02` → `/Et03` → (Et02)
**E3** (2 activations)
```
     Et02    RsPrincHaut           Et04
 |---] [--------] [--------+-------]/[-----------( Et03 )---|
 |   Et08      D10_Inf_D15 |
 |---] [--------] [--------+
 |   Et03                  |
 |---] [-------------------+
```
**E4** : `Et03 · PresAtt` // `Et04` → `/Et05` → (Et04)
**E5** (divergence)
```
     Et04       T0.Q               Et06     Et07
 |---] [--------] [--------+-------]/[------]/[------( Et05 )---|
 |   Et05                  |
 |---] [-------------------+
```
**E6** : `Et05 · /CaptDef · Press0` // `Et06` → `/Et09` → (Et06)
**E7** : `Et05 · CaptDef · Press0` // `Et07` → `/Et08` → (Et07)
**E8** (2 désactivations)
```
     Et07       C10.Q              Et03     Et09
 |---] [--------] [--------+-------]/[------]/[------( Et08 )---|
 |   Et08                  |
 |---] [-------------------+
```
**E9** (convergence)
```
     Et06       T1.Q               Et10
 |---] [--------] [--------+-------]/[-----------( Et09 )---|
 |   Et08     D10_Egal_D15 |
 |---] [--------] [--------+
 |   Et09                  |
 |---] [-------------------+
```
**E10** : `Et09 · RsPrincBas` // `Et10` → `/Et00` → (Et10)

**Actions**
```
A1 – T0 :   Et04 ] [ --> TON IN, PT = T#4900MS      (T0.Q -> réseau E5)
A2 – T1 :   Et06 ] [ --> TON IN, PT = T#10S         (T1.Q -> réseau E9)

A3 – C10 :
     Et07   Ph_CompteTour  +---------+
 |---] [-------] [---------|CU   CTU Q|---   (C10.Q -> réseau E8)
     Et07                  |          |
 |---]/[-------------------|RESET   CV|---
                      24 --|PV        |
                           +----------+

A4 – D10 + 1 :  Et08 ]P[ --> ADD(1, Cmpt_envel) -> Cmpt_envel   (voir 3.4)
A5 – D10 = 0 :  Et00 ] [ --> MOVE(0) -> Cmpt_envel
```
**Sorties**
```
S1  Et02 + Et03 + Et04 (contacts en parallèle) --> ( CylPrincMonte )
S2  Et05 + Et09                                --> ( CylPrincDesc )
S3  Et07                                       --> ( CylRotation )
S4  Et10                                       --> ( CylPorteOuv )
S5  Et01                                       --> ( CylPorteFerm )
S6  Et03 + Et04                                --> ( SolPression )
S7  Et06 --> (S) LumErr     et     Et01 --> (R) LumErr
```
**Réseau Fs (à la fin)** : `Et00 ] [ ---------- (S) Fs`

### 4.8 Version ST (si besoin)
```
CylPorteFerm  := Et01;
CylPrincMonte := Et02 OR Et03 OR Et04;
SolPression   := Et03 OR Et04;
CylPrincDesc  := Et05 OR Et09;
CylRotation   := Et07;
CylPorteOuv   := Et10;
IF Et06 THEN LumErr := TRUE;  END_IF
IF Et01 THEN LumErr := FALSE; END_IF
T0(IN := Et04, PT := T#4900MS);
T1(IN := Et06, PT := T#10S);
C10(CU := Et07 AND Ph_CompteTour, RESET := NOT Et07, PV := 24);
rtE8(CLK := Et08); IF rtE8.Q THEN Cmpt_envel := Cmpt_envel + 1; END_IF
IF Et00 THEN Cmpt_envel := 0; END_IF
```

### 4.9 Tests en simulation (GO_M_Auto forcé à TRUE)
- **Pièce OK** : E0 → E1 (2 mains + pièce) → E2 → E3 → E4 (4.9 s) → E5 → E7 (CaptDef = 1, Press0 = 1) →
  24 impulsions Ph_CompteTour → E8 ; Cmpt_envel 1 → 4 = retour E3 ; au 5e passage (= 5) → E9 → E10 → E0, Cmpt_envel = 0.
- **Pièce défectueuse** : … E5 → E6 (CaptDef = 0, Press0 = 1), LumErr allumée → 10 s → E9 → E10 → E0 ;
  LumErr s'éteint au cycle suivant en E1.
- Vérifier : **une seule étape active à la fois**, pas de redémarrage automatique en E0, sorties Q0…Q6 dans les bonnes étapes.

### 4.10 État du projet et ce qui reste à faire
Revue de l'export du 3 décembre (projet « Devoir Séquentiel Gr103 ») :
- MAST appelait seulement `SR_Main` (vide) → **ajouter l'appel de P_GrPrinc**.
- GVL vide, I/O Mapping sans noms, réseaux squelettes avec `???`, NF mal placé (dans la branche au lieu d'en série).
- Un chercher-remplacer `Et` → `E3t` avait aussi changé les commentaires (« grafcE3t »).
- Vérifier quel module porte %IX4.x / %QX4.x (local ou îlot distant TM3BC).
Ordre de travail : sauvegarde du .project → compiler (F11) et noter les erreurs → comparer réseau par réseau avec 4.7 →
corriger **un réseau à la fois** et compiler après chaque correction → simulation 4.9.

Points à confirmer encore avec le prof : `=` ou `>=` pour D10/D15, sorties dans un POU séparé par mode (P_GrOpe).

---

## 5. EXEMPLE : Exercice 5 « Premier Grafcet Ladder » (cours)
Grafcet codé à l'adresse **26** (Et0…Et5 = 26.00…26.05).

| Étape | Action | Transition vers la suivante |
|---|---|---|
| Et0 Attente | – | b_DCY |
| Et1 | q_LumBlanche | b_Noir |
| Et2 | q_LumReset | b_Reset |
| Et3 | q_LumStart (lumière du bouton DCY) | /b_Stop |
| Et4 | q_LumVert | b_DCY |
| Et5 | q_LumBleu | b_Reset → Et0 |

Équations :
```
Et0 = [(Et5*b_Reset) + /Fs + Et0] */Et1
Et1 = [(Et0*b_DCY) + Et1] */Et2
Et2 = [(Et1*b_Noir) + Et2] */Et3
Et3 = [(Et2*b_Reset) + Et3] */Et4
Et4 = [(Et3*/b_Stop) + Et4] */Et5
Et5 = [(Et4*b_DCY) + Et5] */Et0
```
VAR :
```
VAR
    Et0, Et1, Et2, Et3, Et4, Et5 : BOOL;
    Fs : BOOL;
    q_LumBlanche, q_LumReset, q_LumStart, q_LumVert, q_LumBleu : BOOL;
END_VAR
```
Réseau Et0 :
```
     Et5      b_Reset              Et1
 |---] [-------] [--------+--------]/[----------( Et0 )---|
 |   Fs                   |
 |---]/[------------------+
 |   Et0                  |
 |---] [------------------+
```
Réseau Et4 (b_Stop en contact FERMÉ) :
```
     Et3       b_Stop              Et5
 |---] [-------]/[--------+--------]/[----------( Et4 )---|
 |   Et4                  |
 |---] [------------------+
```
Et1, Et2, Et3, Et5 : même forme (copier-coller, changer les noms). Puis `Et0 → (S) Fs`, puis les 5 actions
`EtX ] [ → ( q_… )`.

### Bug rencontré : « en Et3 (bouton Reset), tout s'allume et capote »
Explication : les transitions sont lues comme des **niveaux**. Si la condition suivante est déjà vraie, le grafcet
traverse plusieurs étapes d'un coup → plusieurs lumières allumées, ça boucle et clignote.
Causes probables et corrections :
1. **/b_Stop déjà vrai** : dans la visu, b_Stop = FALSE au repos → Et3 saute direct à Et4.
   → En simulation, mettre **b_Stop à TRUE au départ** (Ctrl+F7) ; sur le vrai banc, le Stop est normalement fermé.
2. **Boutons qui restent à TRUE** : bouton de visu en mode « **Basculer** (Toggle) » ou valeur **forcée** (F7) jamais retirée
   → Et4 → Et5 → Et0 → Et1… en boucle.
   → Mettre les boutons de visu en « **Appuyer** (Tap) » (Configuration des entrées), et **En ligne > Annuler le forçage**.
3. **Bobine Fs normale au lieu de (S)** → Fs retombe, /Fs rallume Et0 sans arrêt (« double avec Et0 »). → Mettre **(S) Fs**.
- b_Reset et b_DCY utilisés 2 fois : **pas un problème en soi**, car ces transitions ne se suivent pas.
- Solution robuste (si le prof accepte) : contacts **front montant (P)** sur les boutons des transitions.
- Pour diagnostiquer : capture **en ligne** des réseaux Et3, Et4, Et5 et Fs, avec les valeurs des boutons.

---

## 6. Pièges et erreurs déjà faites (à ne pas refaire)
| Erreur | Correction |
|---|---|
| E0 sans auto-maintien ni 1er cycle, et E15 au lieu de E10 | `E0 = [(E10*D0.9) + 1erCycle + E0] */E1` |
| Parenthèse ouvrante oubliée dans l'Excel | `[(` … `)` … `]` |
| Actions écrites par étape dans l'Excel | par sortie : `CylPrincMonte = E2+E3+E4` |
| Boucle lue vers la mauvaise étape | suivre la flèche de retour jusqu'au bout (E3) |
| NF de l'étape suivante dans la branche parallèle | NF en série, après la branche |
| Tempos déclarés INT/BOOL | `T0 : TON;` |
| POU pas appelé dans MAST | MAST > Ajouter un appel |
| Compteur jamais remis à 0 | RESET = NF de son étape |
| Compteur de passages jamais remis à 0 | MOVE 0 en E0 |
| +1 sans front montant | contact P devant ADD |
| « A valid address has not been defined » | cocher En ligne > Simulation avant Alt+F8 |
| Chercher-remplacer trop large (Et → E3t) | renommer variable par variable |

**Bonnes pratiques** : chaque sortie écrite une seule fois ; une seule étape active à la fois (sauf parallélisme voulu) ;
arrêt d'urgence câblé en dur, jamais seulement dans l'automate ; compiler après chaque réseau ; sauvegarder le .project avant
de modifier.

### Vocabulaire rapide
- **Scan** : lire les entrées → exécuter les réseaux de haut en bas → écrire les sorties.
- **TON** : IN démarre, PT = durée, Q = vrai à la fin, ET = temps écoulé.
- **CTU** : CU +1 à chaque front, PV = consigne, Q = CV ≥ PV, RESET = remise à 0.
- **R_TRIG** : Q vrai un seul scan quand CLK passe de 0 à 1 (en ladder : contact P).
- **(S) / (R)** : met à 1 / à 0 et reste.
- **Chargement** = PC → automate ; **Téléchargement** = automate → PC.
