# Revue du document « Machine 5 montage 2 – V1 » (2026-12-22)

Équipe : Olivier Berthiaume et Matteo Cardenas · Portion 1 · remise 5 janvier 2027.
Ce qui est bon : description claire, séquence textuelle, grafcets 1 / 2 / 2.5 cohérents entre eux, tableau E/S avec photos, CI bien défini.

## À corriger (bloquant pour le programme)
| # | Où | Problème | Correction |
|---|---|---|---|
| 1 | p. 7 (I2, I3), grafcet 2 et 2.5 | `c_Rs_Buté_CylB_in/out` contient un **é** : un nom de variable ne peut pas avoir d'accent dans Machine Expert | `c_Rs_Bute_CylB_in`, `c_Rs_Bute_CylB_out` |
| 2 | p. 6-7, grafcets | `C_Ph_SurConv`, `C_Ph_DansMag` avec **C** majuscule ; partout ailleurs `c_` | `c_Ph_SurConv`, `c_Ph_DansMag` (ME ignore la casse, mais le document doit être uniforme) |
| 3 | p. 8 | Adresses `%Q8.0` … `%Q9.7` | `%QX8.0` … `%QX9.7` |
| 4 | Grafcet 2 / 2.5, après l'étape 2 | Divergence en OU : les 3 transitions ne sont pas **exclusives** (une pièce pourrait valider 2 branches) | 2→3 : `c_Ph_PasNoir · /c_Px_Chute1` ; 2→6 : `c_Ca_Chute3 · /c_Ph_PasNoir · /c_Px_Chute1` ; 2→8 : `c_Px_Chute1` |

## À améliorer
| # | Où | Remarque | Proposition |
|---|---|---|---|
| 5 | Étape 3 → 4 | `c_Rs_Bute_CylB_out` dit que la butée est sortie, pas que la pièce est **calée** contre elle | Ajouter une tempo de calage **T2** (ex. 0,5 s) : 3→4 = `c_Rs_Bute_CylB_out · T2.Q` (à confirmer sur la machine) |
| 6 | Étape 4 | T1 « durée à régler » | Mesurer sur la machine ; mettre la valeur dans le tableau (ex. `T#1500MS`) |
| 7 | Étape 6 → 7 | Rôle de `c_Ph_AvChute2` | Vérifier qu'il voit la pièce noire quand le convoyeur **recule** |
| 8 | Étape 2 | Si aucun capteur ne voit la pièce (pièce perdue), le convoyeur tourne pour toujours | Optionnel : tempo de défaut + lumière, ou noter comme amélioration pour la portion 2 |
| 9 | p. 6 | Vérin E « 2 sorties » : préciser **distributeur bistable** (garde sa position) ; A, B, C, D = **monostables à ressort** | Ajouter une colonne « Distributeur » |
| 10 | p. 3 | Ordre des capteurs le long du convoyeur pas écrit | Ajouter : magasin → chute 1 (inductif) → chute 2 (pas noir, butée B, arrivée) → chute 3 (capacitif). C'est ce qui rend la divergence correcte |
| 11 | p. 7 | Note « (ajout) » sous les entrées, mais aucune ligne d'entrée n'est marquée (ajout) | Enlever la note ou marquer les lignes |

## À ajouter pour la Portion 1 (demandé en classe)
- **Grafcet opérateur** (modes Init / Auto / Manuel)
- **Grafcet d'initialisation** (grafcet machine) et le bit `EtaInit`
- **Tableau des sorties** au format du prof (3 branches : Init, Auto, Manuel)
- **Variables internes** : demandes `qGP_…` / `qGI_…`, boutons de mode, boutons manuels, T2, `EtaInit`
Voir [conception.md](conception.md).
