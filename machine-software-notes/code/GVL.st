(* =====================================================================
   GVL – Variables globales (Grafcet 23 – Principal de montage de test)
   Machine Expert : Application > Ajouter un objet > Liste de variables globales
   Global pour que l'IHM (HMISTM6400) puisse les lire / écrire.
   ===================================================================== *)
VAR_GLOBAL
    GO_Mauto      : BOOL;           // 24.01 - Mode opérateur Automatique (IHM ou forçage pour tester)
    Cmpt_envel    : INT;            // D10   - Compteur d'enveloppe transféré
    DataMemory15  : INT := 3;       // D15   - DM ref15 : nombre de cycles voulus (valeur à confirmer)
END_VAR
