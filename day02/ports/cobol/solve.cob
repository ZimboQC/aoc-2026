      *> AoC 2026 jour 2 -- Fulminating Farmland, en COBOL (GnuCOBOL).
      *> Usage : ./solve <fichier>  -> partie 1 puis partie 2.
      *> Partie 1 : distance = MOD(t - pos + 5, 6) + 1 pour chaque lettre.
      *> Partie 2 : glouton par couleurs (vider la couleur courante,
      *> puis sauter vers la couleur restante la plus eloignee).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULMINATING.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PROGRAMME ASSIGN TO WS-FICHIER
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUT.

       DATA DIVISION.
       FILE SECTION.
       FD  PROGRAMME.
       01  LIGNE                 PIC X(4096).

       WORKING-STORAGE SECTION.
       01  WS-FICHIER            PIC X(256) VALUE "input.txt".
       01  WS-STATUT             PIC XX.
       01  WS-FIN                PIC 9 VALUE 0.
       01  WS-COULEURS           PIC X(6) VALUE "roygbv".
       01  TABLE-COMPTES.
           05 COMPTE             PIC 9(9) COMP OCCURS 6 TIMES VALUE 0.
       01  WS-I                  PIC 9(6) COMP.
       01  WS-T                  PIC S9(4) COMP.
       01  WS-POS                PIC S9(4) COMP VALUE 0.
       01  WS-D                  PIC S9(4) COMP.
       01  WS-BOUGE              PIC 9 COMP.
       01  WS-TOTAL              PIC 9(18) COMP VALUE 0.
       01  WS-AFFICHE            PIC Z(17)9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           OPEN INPUT PROGRAMME
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL WS-FIN = 1
               MOVE SPACES TO LIGNE
               READ PROGRAMME
                   AT END MOVE 1 TO WS-FIN
                   NOT AT END PERFORM LIRE-LIGNE
               END-READ
           END-PERFORM
           CLOSE PROGRAMME
           MOVE WS-TOTAL TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE)

           MOVE 0 TO WS-TOTAL WS-POS
           MOVE 1 TO WS-BOUGE
           PERFORM UNTIL WS-BOUGE = 0
      *>       les tables COBOL commencent a 1 : couleur c -> case c + 1
               COMPUTE WS-TOTAL = WS-TOTAL + 6 * COMPTE(WS-POS + 1)
               MOVE 0 TO COMPTE(WS-POS + 1)
               MOVE 0 TO WS-BOUGE
               PERFORM VARYING WS-D FROM 5 BY -1
                       UNTIL WS-D < 1 OR WS-BOUGE = 1
                   COMPUTE WS-T = FUNCTION MOD(WS-POS + WS-D, 6)
                   IF COMPTE(WS-T + 1) > 0
                       ADD WS-D TO WS-TOTAL
                       SUBTRACT 1 FROM COMPTE(WS-T + 1)
                       MOVE WS-T TO WS-POS
                       MOVE 1 TO WS-BOUGE
                   END-IF
               END-PERFORM
           END-PERFORM
           MOVE WS-TOTAL TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE)
           STOP RUN.

      *> Partie 1 + compteurs, lettre par lettre.
       LIRE-LIGNE.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4096
               MOVE -1 TO WS-T
               EVALUATE LIGNE(WS-I:1)
                   WHEN "r" MOVE 0 TO WS-T
                   WHEN "o" MOVE 1 TO WS-T
                   WHEN "y" MOVE 2 TO WS-T
                   WHEN "g" MOVE 3 TO WS-T
                   WHEN "b" MOVE 4 TO WS-T
                   WHEN "v" MOVE 5 TO WS-T
                   WHEN SPACE MOVE 4097 TO WS-I
               END-EVALUATE
               IF WS-T >= 0
                   COMPUTE WS-D = FUNCTION MOD(WS-T - WS-POS + 5, 6) + 1
                   ADD WS-D TO WS-TOTAL
                   MOVE WS-T TO WS-POS
                   ADD 1 TO COMPTE(WS-T + 1)
               END-IF
           END-PERFORM.
