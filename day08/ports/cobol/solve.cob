      *> AoC 2026 jour 8 -- Word Pass (mot de passe tire d'une chaine
      *> qui s'allonge), en COBOL (GnuCOBOL). Usage : ./solve <fichier>
      *> -> partie 1 puis partie 2 (depart + 100 000 000 000 000).
      *> Meme algorithme que best.py : la chaine n'est jamais construite.
      *> Lettre d'index p (0-indexe) >= L0 : q = p - L0 ; m = le plus
      *> grand entier tel que m(m+1)/2 <= q (recherche binaire) ;
      *> k = m + 1 est l'etape qui l'a ecrite ; j = p - (L0 + m*k/2) ;
      *> p <- 2k - 2 - j, jusqu'a p < L0. Tout est en PIC S9(18)
      *> COMP-5 (entiers 64 bits) : p ~ 1e14, m*(m+1) < 1e17.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOTPASSE.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ENTREE ASSIGN TO WS-FICHIER
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUT.

       DATA DIVISION.
       FILE SECTION.
       FD  ENTREE.
       01  LIGNE                 PIC X(256).

       WORKING-STORAGE SECTION.
       01  WS-FICHIER            PIC X(256) VALUE "input.txt".
       01  WS-STATUT             PIC XX.
       01  WS-FIN                PIC 9 VALUE 0.
       01  NL                    PIC 9 COMP-5 VALUE 0.
       01  W1                    PIC X(256).
       01  W2                    PIC X(256).
       01  GRAINE                PIC X(256).
       01  L0                    PIC S9(18) COMP-5.
       01  DEPART                PIC S9(18) COMP-5.
       01  LONGUEUR              PIC S9(18) COMP-5.
       01  DECALAGE              PIC S9(18) COMP-5
                                 VALUE 100000000000000.
       01  BASE-P                PIC S9(18) COMP-5.
       01  PP                    PIC S9(18) COMP-5.
       01  QQ                    PIC S9(18) COMP-5.
       01  MM                    PIC S9(18) COMP-5.
       01  KK                    PIC S9(18) COMP-5.
       01  JJ                    PIC S9(18) COMP-5.
       01  LO                    PIC S9(18) COMP-5.
       01  HAUT                  PIC S9(18) COMP-5.
       01  MI                    PIC S9(18) COMP-5.
       01  TRI                   PIC S9(18) COMP-5.
       01  I                     PIC S9(9) COMP-5.
       01  PARTIE                PIC S9(9) COMP-5.
       01  SORTIE                PIC X(256).

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           OPEN INPUT ENTREE
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL WS-FIN = 1 OR NL = 3
               READ ENTREE
                   AT END MOVE 1 TO WS-FIN
                   NOT AT END
                       IF LIGNE NOT = SPACES
                           MOVE SPACES TO W1 W2
                           UNSTRING LIGNE DELIMITED BY ":" INTO W1 W2
                           ADD 1 TO NL
                           EVALUATE NL
                               WHEN 1
                                   MOVE FUNCTION TRIM(W2) TO GRAINE
                                   COMPUTE L0 = FUNCTION LENGTH(
                                       FUNCTION TRIM(W2))
                               WHEN 2
                                   COMPUTE DEPART = FUNCTION NUMVAL(W2)
                               WHEN 3
                                   COMPUTE LONGUEUR =
                                       FUNCTION NUMVAL(W2)
                           END-EVALUATE
                       END-IF
               END-READ
           END-PERFORM
           CLOSE ENTREE
           PERFORM VARYING PARTIE FROM 0 BY 1 UNTIL PARTIE > 1
               COMPUTE BASE-P = DEPART - 1 + PARTIE * DECALAGE
               MOVE SPACES TO SORTIE
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > LONGUEUR
                   COMPUTE PP = BASE-P + I - 1
                   PERFORM REMONTER
                   MOVE GRAINE(PP + 1:1) TO SORTIE(I:1)
               END-PERFORM
               DISPLAY SORTIE(1:LONGUEUR)
           END-PERFORM
           STOP RUN.

      *> Remonte PP vers le seed (PP < L0 a la sortie).
       REMONTER.
           PERFORM UNTIL PP < L0
               COMPUTE QQ = PP - L0
      *>       plus grand MM tel que MM(MM+1)/2 <= QQ
               MOVE 0 TO LO
               MOVE 1 TO HAUT
               PERFORM UNTIL HAUT * (HAUT + 1) / 2 > QQ
                   COMPUTE HAUT = HAUT * 2
               END-PERFORM
      *>       invariant : LO(LO+1)/2 <= QQ < HAUT(HAUT+1)/2
               PERFORM UNTIL HAUT - LO <= 1
                   COMPUTE MI = (LO + HAUT) / 2
                   COMPUTE TRI = MI * (MI + 1) / 2
                   IF TRI <= QQ
                       MOVE MI TO LO
                   ELSE
                       MOVE MI TO HAUT
                   END-IF
               END-PERFORM
               MOVE LO TO MM
               COMPUTE KK = MM + 1
               COMPUTE JJ = PP - (L0 + MM * KK / 2)
               COMPUTE PP = 2 * KK - 2 - JJ
           END-PERFORM.
