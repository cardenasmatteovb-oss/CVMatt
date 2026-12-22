# Plan – Programme Machine 5 montage 2 (M241, Machine Expert)

## Contexte
Projet de session Ma5 « Distribution et tri Modjo 2 » (Olivier Berthiaume, Matteo Cardenas), remise le 5 janvier 2027. Le design est déjà fait dans `machine-software-notes/projet-ma5/conception.md` (branche `claude/eager-franklin-wmcnh5`). Il reste à le programmer dans Machine Expert Logic Builder, à le compiler et à le simuler.
**Blocage :** cette session cloud ne peut pas joindre le PC (DESKTOP-2O0MAU4). Le PC ne sert pas les dossiers 3-TravailCode et Machine Expert aux sessions cloud. **Décision de l'utilisateur :** le travail dans Machine Expert se fera dans une **session Claude ouverte sur le PC**, à partir de ce plan.
**Mise à jour (2026-12-22) :** Machine Expert est déjà ouvert sur le PC avec `exercice_5.new.project`. Choix de l'utilisateur :
- **Exécutant :** une session Claude Desktop **locale** (environnement « Local », contrôle de l'ordinateur activé), qui pilote ce Machine Expert déjà ouvert. Cette session cloud ne fait que tenir le plan à jour.
- **Projet :** on part d'un **projet neuf**. Dans le Machine Expert ouvert : Fichier > Nouveau projet → `Ma5_Montage2.project` dans 3-TravailCode. **exercice_5.new.project ne doit être ni modifié ni enregistré** : s'il demande « Enregistrer les modifications ? », répondre Non.

## Décisions prises (2026-12-22)
- Modes `b_Init`, `b_Auto`, `b_Manuel` = **variables IHM dans la GVL** (forcées en simulation). Module_3 : seulement I0 = `b_Depart`.
- `T1`, `T2` (TON) = **VAR locales de P_GrPrinc**, appelées dans P_Sorties (`P_GrPrinc.T1`, `P_GrPrinc.T2`). T1 = `T#1500MS`, T2 = `T#500MS` (à mesurer sur la machine).
- Ordre des 16 entrées du Module_1 : à **lire dans le document V1, tableau p. 7** (dossier Machine Expert, lecture seule).
- `SFCInit` : **pas nécessaire**. On ne quitte Auto qu'à GrP00, et P_GrPrinc ne bouge pas hors Auto, donc il est déjà à GrP00 en Init. À noter comme réponse à la question 5 pour le prof.

## Règles (à respecter dans la session PC)
- Dossier « Machine Expert » / « Automatisme industriel – Machine Expert » : **lecture seulement**.
- Tout ce qui est créé ou sauvegardé → **3-TravailCode**.
- Montrer et expliquer chaque étape (examen fin janvier).
- F11 : **rapporter les erreurs d'abord**, puis corriger **une à la fois**.
- Toute décision absente de conception.md → **demander avant**.

## Étape 0 – dans cette session cloud (après approbation)
Copier ce plan dans `machine-software-notes/projet-ma5/plan-programme.md` sur la branche `claude/quirky-hawking-220dsw`, puis le pousser (fait le 2026-12-22 ; à refaire avec cette mise à jour). Donner ensuite à l'utilisateur le message à coller dans la session locale.

## Étape 1 – Projet neuf
Dans la fenêtre Machine Expert déjà ouverte (barre des tâches) : Fichier > Nouveau projet > Projet standard. Contrôleur **TM241CE24R** (firmware le plus récent proposé), nom `Ma5_Montage2`, emplacement **3-TravailCode** → `Ma5_Montage2.project`.
IO_Bus > Ajouter appareil : **TM3DI16** (Module_1), **TM3DQ16R** (Module_2), **TM3DI16** (Module_3). Noter les adresses attribuées (conception.md prévoit %IX40.0… ; prendre celles que Machine Expert affiche). Ctrl+S.

## Étape 2 – I/O Mapping (onglet de chaque module, colonne Variable)
- **Module_1 (TM3DI16)**, I0…I15 selon le tableau p. 7 du V1, avec les noms corrigés (revue-V1.md) : `c_Rs_Chute3_CylA_in/out`, `c_Rs_Bute_CylB_in/out` (I2/I3, sans accent), `c_Rs_Chute2_CylC_in/out`, `c_Rs_Chute1_CylD_in/out`, `c_Rs_Mag_CylE_in/out`, `c_Ph_SurConv`, `c_Ph_DansMag`, `c_Ph_PasNoir`, `c_Px_Chute1`, `c_Ca_Chute3`, `c_Ph_AvChute2` (16 noms, préfixe `c_` minuscule).
- **Module_2 (TM3DQ16R)** Q0…Q7 : `q_CylA_Chute3_out`, `q_CylB_Bute_out`, `q_CylC_Chute2_out`, `q_CylD_Chute1_out`, `q_CylE_Mag_out`, `q_CylE_Mag_in`, `q_Conv_Avance`, `q_Conv_Recule`.
- **Module_3 (TM3DI16)** I0 : `b_Depart`.
- Si le tableau V1 ne correspond pas à ces 16 noms → s'arrêter et demander.

## Étape 3 – GVL puis POUs (chaque POU ajouté à MAST dès sa création, dans l'ordre P_GrOpe → P_GrInit → P_GrPrinc → P_Sorties, pour que F11 le compile)
**GVL** : copier le bloc GVL de conception.md tel quel (modes IHM, 8 boutons `b_Man_…`, `EtaInit`, `CI`).

**P_GrOpe (SFC)** : étape initiale `M_Init`. Divergence OU : → `M_Auto` sur `b_Auto AND EtaInit` ; → `M_Manuel` sur `b_Manuel`. M_Auto → saut M_Init sur `b_Init AND P_GrPrinc.GrP00.x`. M_Manuel → saut M_Init sur `b_Init`.

**P_GrInit (SFC)** : GI00 (initiale) –`P_GrOpe.M_Init.x`→ GI01 [N `qGI_CylE_Mag_in`] –`CI`→ GI02 [N `EtaInit`] –`NOT P_GrOpe.M_Init.x`→ saut GI00. VAR locale : `qGI_CylE_Mag_in : BOOL`.

**P_GrPrinc (SFC)** : les 10 étapes GrP00…GrP09 et la divergence OU exclusive après GrP02, **exactement comme le tableau de conception.md §3**. Actions = association d'action, qualificatif **N**, nom de la variable qGP_. VAR locales : 8 `qGP_…` (BOOL), `T1, T2 : TON`. Transitions en texte direct d'abord ; en LD intégrée si on veut voir en ligne quel contact passe (préférence du prof).

**P_Sorties (LD)** :
1. Réseau T1 : contact `P_GrPrinc.GrP04.x` → TON `P_GrPrinc.T1`, PT `T#1500MS`.
2. Réseau T2 : `P_GrPrinc.GrP03.x` · `c_Rs_Bute_CylB_out` → TON `P_GrPrinc.T2`, PT `T#500MS`.
   Si F11 refuse l'instance `P_GrPrinc.T1` dans P_Sorties → rapporter l'erreur et **demander** (repli : déclarer T1/T2 dans P_Sorties).
3. Réseau CI : 5 contacts `…_in` en série → `( CI )`.
4. 8 réseaux de sorties, 3 branches en parallèle (Auto / Init / Manuel), **selon le tableau de conception.md §4**, verrouillages manuels E et convoyeur compris.

**Erreurs F11 prévues** (à rapporter, pas à « bricoler ») : P_GrOpe cite `P_GrPrinc.GrP00.x` avant que P_GrPrinc existe. Elle disparaît une fois P_GrPrinc créé.

## Étape 4 – Simulation (En ligne > cocher Simulation, Alt+F8, F5)
Forcer avec la colonne Valeur préparée + F7, ou écrire avec Ctrl+F7. En simulation les vérins ne bougent pas : à chaque mouvement, mettre le capteur `out` à TRUE et le `in` à FALSE (puis l'inverse au retour). Dérouler les **7 scénarios de conception.md**, noter pour chacun *passe / bloque* + l'étape où ça bloque. Rapport final : tableau des 7 scénarios, erreurs rencontrées, corrections faites, points ouverts (mesure de T1/T2, c_Ph_AvChute2 en recul, pièce perdue).

## Vérification
- F11 : 0 erreur, 0 avertissement bloquant.
- Les 7 scénarios passent. En particulier : le scénario 6 (b_Init en cycle) ne revient à M_Init qu'à GrP00, et le scénario 7 ne met jamais E out/in ni Av/Re ensemble.
- `Ma5_Montage2.project` est bien dans 3-TravailCode ; le dossier Machine Expert n'a pas été modifié.
