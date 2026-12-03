      *> AoC 2026 jour 3 -- Foggy Forest, en COBOL (GnuCOBOL).
      *> Usage : ./solve <fichier>  -> partie 1 puis partie 2.
      *> Arbres listes en ordre de lecture. Pour chaque paire (p, q)
      *> avec v = q - p = (a, b), a > 0 et b >= 0 (arete canonique),
      *> les deux autres coins sont q + rot(v) et p + rot(v),
      *> rot(a, b) = (-b, a). Chaque carre est vu une seule fois.
      *> Partie 1 : b = 0 (carres alignes) ; partie 2 : tous.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FOGGY.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CARTE ASSIGN TO WS-FICHIER
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUT.

       DATA DIVISION.
       FILE SECTION.
       FD  CARTE.
       01  LIGNE                 PIC X(512).

       WORKING-STORAGE SECTION.
       01  WS-FICHIER            PIC X(256) VALUE "input.txt".
       01  WS-STATUT             PIC XX.
       01  WS-FIN                PIC 9 VALUE 0.
      *>   grille : 1 = arbre (lignes et colonnes numerotees a partir de 1)
       01  GRILLE.
           05 RANGEE OCCURS 512 TIMES.
              10 CASE-G          PIC 9 COMP-5 OCCURS 512 TIMES VALUE 0.
       01  ARBRES.
           05 ARBRE OCCURS 100000 TIMES.
              10 AR              PIC S9(9) COMP-5.
              10 AC              PIC S9(9) COMP-5.
       01  NT                    PIC S9(9) COMP-5 VALUE 0.
       01  H                     PIC S9(9) COMP-5 VALUE 0.
       01  W                     PIC S9(9) COMP-5 VALUE 0.
       01  WS-I                  PIC S9(9) COMP-5.
       01  WS-L                  PIC S9(9) COMP-5.
       01  X                     PIC S9(9) COMP-5.
       01  Y                     PIC S9(9) COMP-5.
       01  PR                    PIC S9(9) COMP-5.
       01  PC                    PIC S9(9) COMP-5.
       01  A                     PIC S9(9) COMP-5.
       01  B                     PIC S9(9) COMP-5.
       01  R1                    PIC S9(9) COMP-5.
       01  C1                    PIC S9(9) COMP-5.
       01  R2                    PIC S9(9) COMP-5.
       01  C2                    PIC S9(9) COMP-5.
       01  P1                    PIC 9(18) COMP-5 VALUE 0.
       01  P2                    PIC 9(18) COMP-5 VALUE 0.
       01  WS-AFFICHE            PIC Z(17)9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           OPEN INPUT CARTE
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL WS-FIN = 1
               MOVE SPACES TO LIGNE
               READ CARTE
                   AT END MOVE 1 TO WS-FIN
                   NOT AT END PERFORM LIRE-LIGNE
               END-READ
           END-PERFORM
           CLOSE CARTE

           PERFORM VARYING X FROM 1 BY 1 UNTIL X > NT
               MOVE AR(X) TO PR
               MOVE AC(X) TO PC
               COMPUTE Y = X + 1
               PERFORM UNTIL Y > NT
                   COMPUTE A = AR(Y) - PR
                   COMPUTE B = AC(Y) - PC
                   IF A > 0 AND B >= 0
      *>               coin q + rot(v) puis coin p + rot(v)
                       COMPUTE R1 = AR(Y) - B
                       COMPUTE C1 = AC(Y) + A
                       IF R1 >= 1 AND C1 <= W
                           IF CASE-G(R1, C1) = 1
                               COMPUTE R2 = PR - B
                               COMPUTE C2 = PC + A
                               IF R2 >= 1
                                   IF CASE-G(R2, C2) = 1
                                       ADD 1 TO P2
                                       IF B = 0
                                           ADD 1 TO P1
                                       END-IF
                                   END-IF
                               END-IF
                           END-IF
                       END-IF
                   END-IF
                   ADD 1 TO Y
               END-PERFORM
           END-PERFORM

           MOVE P1 TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE)
           MOVE P2 TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE)
           STOP RUN.

      *> Une rangee de la carte : longueur (jusqu'au premier blanc)
      *> et position des arbres.
       LIRE-LIGNE.
           MOVE 0 TO WS-L
           PERFORM VARYING WS-I FROM 1 BY 1
                   UNTIL WS-I > 512 OR LIGNE(WS-I:1) = SPACE
               MOVE WS-I TO WS-L
           END-PERFORM
           IF WS-L > 0
               ADD 1 TO H
               IF WS-L > W
                   MOVE WS-L TO W
               END-IF
               PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-L
                   IF LIGNE(WS-I:1) = "#"
                       MOVE 1 TO CASE-G(H, WS-I)
                       ADD 1 TO NT
                       MOVE H TO AR(NT)
                       MOVE WS-I TO AC(NT)
                   END-IF
               END-PERFORM
           END-IF.
