(* =====================================================================
   GVL – Variables globales (Grafcet 23 – Principal de montage de test)
   Machine Expert : Application > Ajouter un objet > Liste de variables globales
   Global pour que l'IHM (HMISTM6400) puisse les lire / écrire.
   ===================================================================== *)
VAR_GLOBAL
    GO_M_Auto     : BOOL;           // D024.01 - Mode opérateur automatique (IHM ou forçage pour tester). Seulement ici, pas dans P_GrPrinc
    Cmpt_envel    : INT;            // D10 (M10) - passages déjà faits (+1 par passage en E8, 0 en E0)
    DataMemory15  : INT := 5;       // D15 (M15) - cible : 5 passages x 3 tours = 15 tours
END_VAR
