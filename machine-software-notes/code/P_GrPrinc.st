(* =====================================================================
   POU P_GrPrinc – Grafcet 23 "Principal de montage de test"
   Langage : ST (Texte structuré). À appeler dans la tâche MAST.
   Structure : 1) Réceptivités  2) Étapes  3) Actions  4) Fin du 1er cycle
   Les entrées/sorties sont nommées dans Module_1 / Module_2 (I/O Mapping).
   ===================================================================== *)
PROGRAM P_GrPrinc
VAR
    // ---- Étapes du grafcet 23 ----
    Et00 : BOOL;   // Attente
    Et01 : BOOL;   // Fermer la porte, éteindre la lumière d'erreur
    Et02 : BOOL;   // Monter le cylindre principal
    Et03 : BOOL;   // Mise en haute pression jusqu'à 5300 lbs
    Et04 : BOOL;   // Maintien 4.9 s haute pression
    Et05 : BOOL;   // Réduire la pression à 0 lbs
    Et06 : BOOL;   // Activer la lumière d'erreur
    Et07 : BOOL;   // Activer le moteur de torsion
    Et08 : BOOL;   // Compter le nombre de tours
    Et09 : BOOL;   // Descendre le cylindre principal (basse pression)
    Et10 : BOOL;   // Ouverture de la porte

    // ---- Réceptivités (transitions) : Txy = de l'étape x vers l'étape y ----
    T0_1, T1_2, T2_3, T3_4, T4_5, T5_6, T5_7 : BOOL;
    T6_9, T7_8, T8_3, T8_9, T9_10, T10_0     : BOOL;

    // ---- Temporisateurs / compteur / front ----
    T0     : TON;            // TIM 0 #49 : maintien haute pression
    T1     : TON;            // TIM 1 #10 : temporisation lumière d'erreur
    C10    : CTU;            // CNT 10 #24 : 24 x 1/8 de tour = 3 tours (remis à 0 à chaque passage)
    rtEt08 : R_TRIG;         // @ : front montant de l'étape 8 (pour ++B D10)

    Fs     : BOOL;           // First scan (méthode du prof) : FALSE au démarrage → /Fs active E0
END_VAR

(* ---------- 1) RÉCEPTIVITÉS (calculées AVANT de changer les étapes) ---------- *)
T0_1  := Et00 AND BoutonMain1 AND BoutonMain2 AND GO_M_Auto AND Ph_PresPiece; // D0.A*D0.B*24.01*D0.0
T1_2  := Et01 AND RsPorteHaute;                          // D0.8
T2_3  := Et02 AND RsPrincHaut;                           // D0.2
T3_4  := Et03 AND PresAtt;                               // D0.6
T4_5  := Et04 AND T0.Q;                                  // T0
T5_6  := Et05 AND NOT CaptDef AND Press0;                // /D0.7*D0.4
T5_7  := Et05 AND CaptDef AND Press0;                    // D0.7*D0.4
T6_9  := Et06 AND T1.Q;                                  // T1
T7_8  := Et07 AND C10.Q;                                 // C10
T8_3  := Et08 AND (Cmpt_envel < DataMemory15);           // < D10 D15 : retour à l'étape 3
T8_9  := Et08 AND (Cmpt_envel = DataMemory15);           // = D10 D15
T9_10 := Et09 AND RsPrincBas;                            // D0.3
T10_0 := Et10 AND RsPorteBasse;                          // D0.9

(* ---------- 2) ÉTAPES : Eₙ = [Activation + Eₙ] · /Désactivation ---------- *)
Et00 := (NOT Fs OR T10_0 OR Et00) AND NOT T0_1;
Et01 := (T0_1  OR Et01) AND NOT T1_2;
Et02 := (T1_2  OR Et02) AND NOT T2_3;
Et03 := (T2_3  OR T8_3 OR Et03) AND NOT T3_4;            // 2 activations (boucle depuis E8)
Et04 := (T3_4  OR Et04) AND NOT T4_5;
Et05 := (T4_5  OR Et05) AND NOT (T5_6 OR T5_7);          // divergence en OU
Et06 := (T5_6  OR Et06) AND NOT T6_9;
Et07 := (T5_7  OR Et07) AND NOT T7_8;
Et08 := (T7_8  OR Et08) AND NOT (T8_3 OR T8_9);          // 2 sorties possibles
Et09 := (T6_9  OR T8_9 OR Et09) AND NOT T9_10;           // convergence en OU
Et10 := (T9_10 OR Et10) AND NOT T10_0;

(* ---------- 3) ACTIONS (chaque sortie écrite UNE seule fois) ---------- *)
CylPorteFerm  := Et01;                       // 100.7 SolB-
CylPrincMonte := Et02 OR Et03 OR Et04;       // 100.2 SolA-
SolPression   := Et03 OR Et04;               // 101.4 haute pression
CylPrincDesc  := Et05 OR Et09;               // 100.3 SolA+
CylRotation   := Et07;                       // 100.5 moteur de torsion
CylPorteOuv   := Et10;                       // 100.6 SolB+

// Lumière d'erreur mémorisée : SET à l'étape 6, RSET à l'étape 1
IF Et06 THEN LumErr := TRUE;  END_IF
IF Et01 THEN LumErr := FALSE; END_IF

// Temporisateurs : TIM 0 #49 = 4.9 s, TIM 1 #10 = 10 s (confirmé)
T0(IN := Et04, PT := T#4900MS);
T1(IN := Et06, PT := T#10S);

// Compteur de 1/8 de tour : compte en étape 7, remis à 0 hors de l'étape 7
C10(CU := Et07 AND Ph_CompteTour, RESET := NOT Et07, PV := 24);

// @++B D10 : +1 une seule fois à l'entrée de l'étape 8
rtEt08(CLK := Et08);
IF rtEt08.Q THEN
    Cmpt_envel := Cmpt_envel + 1;
END_IF

// Remise à 0 du compteur d'enveloppe en attente (sinon D10 > D15 au 2e cycle = blocage)
IF Et00 THEN
    Cmpt_envel := 0;
END_IF

(* ---------- 4) FS : E0 active → Fs mis à 1 pour toujours (SET) ---------- *)
IF Et00 THEN Fs := TRUE; END_IF
