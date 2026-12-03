# Revue de l'export PLCopenXML – « Devoir Séquentiel Gr103 » (2026-12-03)
Machine Expert Logic Builder V25.0 (= ME 2.6), auteur 2360071.

## Ce qu'il y a dans le projet
| Élément | État |
|---|---|
| Tâche **MAST** (cyclique 10 ms, chien de garde 50 ms) | appelle **seulement `SR_Main`** → `P_GrPrinc` n'est **jamais exécuté** |
| `SR_Main` (ST) | **vide** |
| `GVL` | **vide** |
| `P_GrPrinc` (LD) – variables | E3t00…E3t10 (BOOL), GO_M_Auto (BOOL), T0000 (BOOL ⚠ devrait être TON) |
| `P_GrPrinc` – ladder | 4 réseaux **squelettes**, tous les contacts/bobines = `???` |
| Manquent | T0/T1 (TON), C10 (CTU), Cmpt_envel (D10), DataMemory15 (D15), front montant E8, bit 1er cycle |
| I/O Mapping | **aucune entrée/sortie nommée** (seulement les noms auto : ibDI_IB1, qbDQ_QB1, iwModule_1_IW0, iwModule_2_1_1_IW0) |

## Matériel configuré
- M241 + E/S intégrées (DI, DQ), compteurs, générateurs d'impulsions, cartouche, TM4ES4.
- **IO_Bus local** : Module_1 = TM3DI16/G, Module_2 = TM3DQ16R/G.
- Ethernet_2 : IP 10.2.141.33. **Îlot distant TM3BC Modbus TCP** (10.2.141.44) : Module_1_1_1 (TM3DI16/G), Module_2_1_1 (TM3DQ16R/G), Module_4_1_1_1.
- ⚠ Vérifier dans l'onglet I/O Mapping **quel module porte %IX4.x / %QX4.x** (adresses du tableau du prof) : local ou îlot TM3BC.

## Squelette des réseaux : la négation est mal placée
Actuel : `( [A] OU [/B] ) → [C] → (bobine)`
Correct (équation d'étape) : `( [Activation] OU [Eₙ auto-maintien] ) → [/Étape suivante] → (Eₙ)`
→ le contact **NF** doit être **en série** (après la branche parallèle), pas dans la branche.

## Plan pas à pas
1. Appeler `P_GrPrinc` dans MAST.
2. Nommer les E/S dans I/O Mapping (Module_1 / Module_2 ou îlot).
3. Déclarer les variables manquantes.
4. Corriger le squelette, puis écrire les 11 réseaux d'étapes (E0 → E10).
5. Réseaux d'actions (TON, CTU, D10).
6. Sorties dans `SR_Main` (format du prof : Auto / Init / Manuel).
7. Compiler (F11), simuler, tester.
