      *> AoC 2026 jour 1 -- Dusty Shed, en COBOL (GnuCOBOL).
      *> Usage : ./solve <fichier>  -> partie 1 puis partie 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUSTYSHED.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INVENTAIRE ASSIGN TO WS-FICHIER
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUT.

       DATA DIVISION.
       FILE SECTION.
       FD  INVENTAIRE.
       01  LIGNE                 PIC X(20).

       WORKING-STORAGE SECTION.
       01  WS-FICHIER            PIC X(256) VALUE "input.txt".
       01  WS-STATUT             PIC XX.
       01  WS-FIN                PIC 9 VALUE 0.
       01  WS-ID                 PIC 9(5) COMP.
       01  WS-HI                 PIC 9(5) COMP VALUE 0.
       01  TABLE-COMPTES.
           05 COMPTE             PIC 9(9) COMP OCCURS 100000 TIMES
                                 VALUE 0.
       01  WS-K                  PIC 9 COMP.
       01  WS-I                  PIC 9(6) COMP.
       01  WS-MEILLEUR           PIC S9(6) COMP.
       01  WS-PLUS               PIC 9 COMP.
       01  WS-CHOISIS.
           05 CHOISI             PIC S9(6) COMP OCCURS 3 TIMES.
       01  WS-PRODUIT            PIC 9(18) COMP.
       01  WS-AFFICHE            PIC Z(17)9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           OPEN INPUT INVENTAIRE
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL WS-FIN = 1
               READ INVENTAIRE
                   AT END MOVE 1 TO WS-FIN
                   NOT AT END
                       IF FUNCTION TRIM(LIGNE) NOT = SPACES
                           COMPUTE WS-ID = FUNCTION NUMVAL(LIGNE)
      *>                   les tables COBOL commencent a 1 : ID 0 -> case 1
                           ADD 1 TO COMPTE(WS-ID + 1)
                           IF WS-ID > WS-HI
                               MOVE WS-ID TO WS-HI
                           END-IF
                       END-IF
               END-READ
           END-PERFORM
           CLOSE INVENTAIRE

           MOVE 1 TO WS-PLUS
           PERFORM CHOISIR-TROIS
           MOVE 0 TO WS-PLUS
           PERFORM CHOISIR-TROIS
           STOP RUN.

      *> Choisit 3 IDs presents : les plus frequents (WS-PLUS = 1)
      *> ou les plus rares (WS-PLUS = 0), et affiche leur produit.
       CHOISIR-TROIS.
           MOVE -1 TO CHOISI(1) CHOISI(2) CHOISI(3)
           MOVE 1 TO WS-PRODUIT
           PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
               MOVE -1 TO WS-MEILLEUR
               PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > WS-HI
                   IF COMPTE(WS-I + 1) > 0
                      AND WS-I NOT = CHOISI(1)
                      AND WS-I NOT = CHOISI(2)
                       IF WS-MEILLEUR < 0
                           MOVE WS-I TO WS-MEILLEUR
                       ELSE
                           IF (WS-PLUS = 1 AND COMPTE(WS-I + 1) >
                                   COMPTE(WS-MEILLEUR + 1))
                              OR (WS-PLUS = 0 AND COMPTE(WS-I + 1) <
                                   COMPTE(WS-MEILLEUR + 1))
                               MOVE WS-I TO WS-MEILLEUR
                           END-IF
                       END-IF
                   END-IF
               END-PERFORM
               MOVE WS-MEILLEUR TO CHOISI(WS-K)
               MULTIPLY WS-MEILLEUR BY WS-PRODUIT
           END-PERFORM
           MOVE WS-PRODUIT TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE).
