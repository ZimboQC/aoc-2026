      *> AoC 2026 jour 4 -- Perilous Pier, en COBOL (GnuCOBOL).
      *> Usage : ./solve <fichier>  -> partie 1 puis partie 2.
      *> Periode minimale d'un code-barres avec des "?" : plus petit p
      *> tel que chaque colonne r (positions r, r+p, r+2p, ...) n'a
      *> qu'une seule couleur connue. On teste p = 1, 2, ... et on
      *> passe au p suivant des la premiere couleur en conflit.
      *> Partie 1 : somme sur les lignes.
      *> Partie 2 : les lignes recollees en un seul code-barres.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIER.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LISTE ASSIGN TO WS-FICHIER
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUT.

       DATA DIVISION.
       FILE SECTION.
       FD  LISTE.
       01  LIGNE                 PIC X(512).

       WORKING-STORAGE SECTION.
       01  WS-FICHIER            PIC X(256) VALUE "input.txt".
       01  WS-STATUT             PIC XX.
       01  WS-FIN                PIC 9 VALUE 0.
      *>   toutes les lignes recollees (au plus 200 000 caracteres)
       01  TOUT                  PIC X(200000).
       01  M                     PIC S9(9) COMP-5 VALUE 0.
       01  DEB                   PIC S9(9) COMP-5.
       01  N                     PIC S9(9) COMP-5.
       01  WS-I                  PIC S9(9) COMP-5.
       01  WS-L                  PIC S9(9) COMP-5.
       01  P                     PIC S9(9) COMP-5.
       01  R                     PIC S9(9) COMP-5.
       01  I                     PIC S9(9) COMP-5.
       01  FIN-I                 PIC S9(9) COMP-5.
       01  COHERENT                    PIC 9 COMP-5.
       01  TROUVE                PIC 9 COMP-5.
       01  C0                    PIC X.
       01  CAR                    PIC X.
       01  PER                   PIC S9(9) COMP-5.
       01  P1                    PIC 9(18) COMP-5 VALUE 0.
       01  P2                    PIC 9(18) COMP-5 VALUE 0.
       01  WS-AFFICHE            PIC Z(17)9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           OPEN INPUT LISTE
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL WS-FIN = 1
               MOVE SPACES TO LIGNE
               READ LISTE
                   AT END MOVE 1 TO WS-FIN
                   NOT AT END PERFORM LIRE-LIGNE
               END-READ
           END-PERFORM
           CLOSE LISTE

           MOVE 1 TO DEB
           MOVE M TO N
           PERFORM PERIODE
           MOVE PER TO P2

           MOVE P1 TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE)
           MOVE P2 TO WS-AFFICHE
           DISPLAY FUNCTION TRIM(WS-AFFICHE)
           STOP RUN.

      *> Une ligne : longueur jusqu'au premier blanc, copie a la fin
      *> de TOUT, puis sa periode s'ajoute a la partie 1.
       LIRE-LIGNE.
           MOVE 0 TO WS-L
           PERFORM VARYING WS-I FROM 1 BY 1
                   UNTIL WS-I > 512 OR LIGNE(WS-I:1) = SPACE
               MOVE WS-I TO WS-L
           END-PERFORM
           IF WS-L > 0
               COMPUTE DEB = M + 1
               MOVE LIGNE(1:WS-L) TO TOUT(DEB:WS-L)
               ADD WS-L TO M
               MOVE WS-L TO N
               PERFORM PERIODE
               ADD PER TO P1
           END-IF.

      *> PER = periode minimale de TOUT(DEB : N) (0 si N = 0).
       PERIODE.
           MOVE 0 TO PER
           MOVE 0 TO TROUVE
           COMPUTE FIN-I = DEB + N - 1
           PERFORM VARYING P FROM 1 BY 1
                   UNTIL P > N OR TROUVE = 1
               MOVE 1 TO COHERENT
               PERFORM VARYING R FROM 0 BY 1
                       UNTIL R >= P OR COHERENT = 0
                   MOVE SPACE TO C0
                   COMPUTE I = DEB + R
                   PERFORM UNTIL I > FIN-I OR COHERENT = 0
                       MOVE TOUT(I:1) TO CAR
                       IF CAR NOT = "?"
                           IF C0 = SPACE
                               MOVE CAR TO C0
                           ELSE
                               IF CAR NOT = C0
                                   MOVE 0 TO COHERENT
                               END-IF
                           END-IF
                       END-IF
                       ADD P TO I
                   END-PERFORM
               END-PERFORM
               IF COHERENT = 1
                   MOVE P TO PER
                   MOVE 1 TO TROUVE
               END-IF
           END-PERFORM.
