      *> AoC 2026 jour 5 -- Rhythmic Factory (micro-ondes "fancy"),
      *> en COBOL (GnuCOBOL). Usage : ./solve <fichier>
      *> -> partie 1 puis partie 2.
      *> Boutons : [A] ajout de chiffres, [*A], [/A], [A->B] (un
      *> chiffre chacun), [oct], [bksp], calcules en entier, chiffre
      *> par chiffre (DIVIDE ... GIVING ... REMAINDER).
      *> Partie 1 : valeurs distinctes en au plus 3 pressions (BFS par
      *> couches, dedoublonnage par recherche lineaire).
      *> Partie 2 : BFS sur 0..9999 ; un bouton qui depasserait 9999
      *> ne fait rien.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MICROONDES.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ENTREE ASSIGN TO WS-FICHIER
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUT.

       DATA DIVISION.
       FILE SECTION.
       FD  ENTREE.
       01  LIGNE                 PIC X(4096).

       WORKING-STORAGE SECTION.
       01  WS-FICHIER            PIC X(256) VALUE "input.txt".
       01  WS-STATUT             PIC XX.
       01  WS-FIN                PIC 9 VALUE 0.
       01  WS-I                  PIC S9(9) COMP-5.
       01  CAR                   PIC X.
       01  CHIFFRE               PIC S9(4) COMP-5.
       01  NB                    PIC S9(4) COMP-5 VALUE 0.
      *>   boutons : genre (0 ajout, 1 *, 2 /, 3 remplacement,
      *>   4 oct, 5 bksp), A, B
       01  BOUTONS.
           05 BOUTON OCCURS 64 TIMES.
              10 GENRE           PIC S9(4) COMP-5.
              10 BA              PIC S9(18) COMP-5.
              10 BB              PIC S9(18) COMP-5.
       01  NOMBRE                PIC S9(18) COMP-5.
       01  PUIS                  PIC S9(18) COMP-5.
      *>   press : entree V, sortie W
       01  V                     PIC S9(18) COMP-5.
       01  W                     PIC S9(18) COMP-5.
       01  RES                   PIC S9(18) COMP-5.
       01  RANG                  PIC S9(18) COMP-5.
       01  RESTE                 PIC S9(18) COMP-5.
       01  B                     PIC S9(4) COMP-5.
      *>   partie 1
       01  VUS.
           05 VU OCCURS 70000 TIMES PIC S9(18) COMP-5.
       01  M                     PIC S9(9) COMP-5.
       01  I                     PIC S9(9) COMP-5.
       01  HAUT                  PIC S9(9) COMP-5.
       01  T                     PIC S9(9) COMP-5.
       01  K                     PIC S9(4) COMP-5.
       01  TROUVE                PIC 9 COMP-5.
      *>   partie 2
       01  ATTEINTS.
           05 ATTEINT OCCURS 10000 TIMES PIC 9 COMP-5.
       01  FILE-BFS.
           05 FQ OCCURS 10000 TIMES PIC S9(9) COMP-5.
       01  TETE                  PIC S9(9) COMP-5.
       01  QUEUE-F               PIC S9(9) COMP-5.
       01  P1                    PIC S9(18) COMP-5 VALUE 0.
       01  P2                    PIC S9(18) COMP-5 VALUE 0.
       01  WS-AFFICHE            PIC Z(17)9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           OPEN INPUT ENTREE
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL WS-FIN = 1
               MOVE SPACES TO LIGNE
               READ ENTREE
                   AT END MOVE 1 TO WS-FIN
                   NOT AT END PERFORM LIRE-BOUTONS
               END-READ
           END-PERFORM
           CLOSE ENTREE
           PERFORM PARTIE-1
           PERFORM PARTIE-2
           MOVE P1 TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE)
           MOVE P2 TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE)
           STOP RUN.

      *> Repere chaque "[" et classe le bouton par son premier
      *> caractere.
       LIRE-BOUTONS.
           MOVE 1 TO WS-I
           PERFORM UNTIL WS-I > 4096
               IF LIGNE(WS-I:1) = "["
                   ADD 1 TO WS-I
                   ADD 1 TO NB
                   MOVE 0 TO BA(NB) BB(NB)
                   MOVE LIGNE(WS-I:1) TO CAR
                   EVALUATE TRUE
                       WHEN CAR = "o"
                           MOVE 4 TO GENRE(NB)
                       WHEN CAR = "b"
                           MOVE 5 TO GENRE(NB)
                       WHEN CAR = "*"
                           MOVE 1 TO GENRE(NB)
                           ADD 1 TO WS-I
                           PERFORM LIRE-NOMBRE
                           MOVE NOMBRE TO BA(NB)
                       WHEN CAR = "/"
                           MOVE 2 TO GENRE(NB)
                           ADD 1 TO WS-I
                           PERFORM LIRE-NOMBRE
                           MOVE NOMBRE TO BA(NB)
                       WHEN OTHER
                           PERFORM LIRE-NOMBRE
                           IF LIGNE(WS-I:1) = "-"
                               IF NOMBRE > 9 OR LIGNE(WS-I + 3:1) NOT = "]"
                                   DISPLAY "Remplacement a un chiffre seulement"
                                   STOP RUN RETURNING 1
                               END-IF
                               MOVE 3 TO GENRE(NB)
                               MOVE NOMBRE TO BA(NB)
                               COMPUTE BB(NB) = FUNCTION ORD(
                                   LIGNE(WS-I + 2:1)) - FUNCTION ORD("0")
                           ELSE
                               MOVE 0 TO GENRE(NB)
                               MOVE NOMBRE TO BA(NB)
                               MOVE PUIS TO BB(NB)
                           END-IF
                   END-EVALUATE
                   PERFORM UNTIL WS-I > 4096
                           OR LIGNE(WS-I:1) = "]"
                       ADD 1 TO WS-I
                   END-PERFORM
               END-IF
               ADD 1 TO WS-I
           END-PERFORM.

      *> Chiffres a partir de WS-I : NOMBRE, et PUIS = 10^longueur.
       LIRE-NOMBRE.
           MOVE 0 TO NOMBRE
           MOVE 1 TO PUIS
           PERFORM UNTIL WS-I > 4096
                   OR LIGNE(WS-I:1) < "0" OR LIGNE(WS-I:1) > "9"
               COMPUTE CHIFFRE = FUNCTION ORD(LIGNE(WS-I:1))
                                 - FUNCTION ORD("0")
               COMPUTE NOMBRE = NOMBRE * 10 + CHIFFRE
               MULTIPLY 10 BY PUIS
               ADD 1 TO WS-I
           END-PERFORM.

      *> Bouton B applique a la valeur V -> W.
       PRESSER.
           EVALUATE GENRE(B)
               WHEN 0
                   IF V = 0
                       MOVE BA(B) TO W
                   ELSE
                       COMPUTE W = V * BB(B) + BA(B)
                   END-IF
               WHEN 1
                   COMPUTE W = V * BA(B)
               WHEN 2
                   DIVIDE V BY BA(B) GIVING W
               WHEN 5
                   DIVIDE V BY 10 GIVING W
               WHEN 4
                   MOVE 0 TO RES
                   MOVE 1 TO RANG
                   MOVE V TO W
                   PERFORM WITH TEST AFTER UNTIL W = 0
                       DIVIDE W BY 8 GIVING W REMAINDER RESTE
                       COMPUTE RES = RES + RESTE * RANG
                       MULTIPLY 10 BY RANG
                   END-PERFORM
                   MOVE RES TO W
               WHEN OTHER
                   MOVE 0 TO RES
                   MOVE 1 TO RANG
                   MOVE V TO W
                   PERFORM WITH TEST AFTER UNTIL W = 0
                       DIVIDE W BY 10 GIVING W REMAINDER RESTE
                       IF RESTE = BA(B)
                           MOVE BB(B) TO RESTE
                       END-IF
                       COMPUTE RES = RES + RESTE * RANG
                       MULTIPLY 10 BY RANG
                   END-PERFORM
                   MOVE RES TO W
           END-EVALUATE.

       PARTIE-1.
           MOVE 0 TO VU(1)
           MOVE 1 TO M
           MOVE 1 TO I
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
               MOVE M TO HAUT
               PERFORM UNTIL I > HAUT
                   PERFORM VARYING B FROM 1 BY 1 UNTIL B > NB
                       MOVE VU(I) TO V
                       PERFORM PRESSER
                       MOVE 0 TO TROUVE
                       PERFORM VARYING T FROM 1 BY 1
                               UNTIL T > M OR TROUVE = 1
                           IF VU(T) = W
                               MOVE 1 TO TROUVE
                           END-IF
                       END-PERFORM
                       IF TROUVE = 0
                           ADD 1 TO M
                           MOVE W TO VU(M)
                       END-IF
                   END-PERFORM
                   ADD 1 TO I
               END-PERFORM
           END-PERFORM
           PERFORM VARYING T FROM 1 BY 1 UNTIL T > M
               ADD VU(T) TO P1
           END-PERFORM.

      *> ATTEINT(v + 1) : la valeur v a deja ete atteinte.
       PARTIE-2.
           INITIALIZE ATTEINTS
           MOVE 1 TO ATTEINT(1)
           MOVE 0 TO FQ(1)
           MOVE 1 TO TETE
           MOVE 1 TO QUEUE-F
           PERFORM UNTIL TETE > QUEUE-F
               MOVE FQ(TETE) TO V
               ADD V TO P2
               ADD 1 TO TETE
               PERFORM VARYING B FROM 1 BY 1 UNTIL B > NB
                   MOVE FQ(TETE - 1) TO V
                   PERFORM PRESSER
                   IF W <= 9999
                       IF ATTEINT(W + 1) = 0
                           MOVE 1 TO ATTEINT(W + 1)
                           ADD 1 TO QUEUE-F
                           MOVE W TO FQ(QUEUE-F)
                       END-IF
                   END-IF
               END-PERFORM
           END-PERFORM.
