      *> AoC 2026 jour 9 -- Peaceful Parlor (traces d'un circuit), en
      *> COBOL (GnuCOBOL, format libre). Usage : ./solve <fichier>
      *> -> partie 1 puis partie 2. Meme algorithme que best.py et
      *> ../c/solve.c : on raisonne sur les aretes (2p = p-(p+1),
      *> 2p+1 = p-(p+C), index 0 ranges a +1 dans les tables).
      *> ST : -1 inconnue, 0 coupee, 1 posee. P1 : regle "exactement 2
      *> sur 4" jusqu'au point fixe. P2 : idem + anti-boucle prematuree
      *> (FIN = autre bout de chaque chemin) + recherche avec retour
      *> arriere par journal (TR, FTR), sans recursion.
      *> Grille de 256 x 256 au plus.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARLOR.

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
       01  WS-EOF                PIC 9 VALUE 0.
       01  LIGNES.
           05 LG                 PIC X(256) OCCURS 256.
       01  LONGS.
           05 LGL                PIC S9(9) COMP-5 OCCURS 256.
       01  R                     PIC S9(9) COMP-5 VALUE 0.
       01  C                     PIC S9(9) COMP-5 VALUE 0.
       01  N                     PIC S9(9) COMP-5.
       01  N2                    PIC S9(9) COMP-5.
       01  NCELL                 PIC S9(9) COMP-5.
       01  GRILLE.
           05 G                  PIC X OCCURS 65536.
       01  ARETES.
           05 ST                 PIC S9(4) COMP-5 OCCURS 131072.
       01  INCID.
           05 INC                PIC S9(9) COMP-5 OCCURS 262144.
       01  FINS.
           05 FIN                PIC S9(9) COMP-5 OCCURS 65536.
       01  FILE-Q.
           05 Q                  PIC S9(9) COMP-5 OCCURS 131080.
       01  JOURNAL.
           05 TR                 PIC S9(9) COMP-5 OCCURS 131080.
       01  JOURNAL-FIN.
           05 FTR-I              PIC S9(9) COMP-5 OCCURS 131080.
           05 FTR-V              PIC S9(9) COMP-5 OCCURS 131080.
       01  DECISIONS.
           05 DECI OCCURS 131074.
              10 D-E             PIC S9(9) COMP-5.
              10 D-V             PIC S9(9) COMP-5.
              10 D-T             PIC S9(9) COMP-5.
              10 D-F             PIC S9(9) COMP-5.
              10 D-N             PIC S9(9) COMP-5.
       01  COUTS.
           05 COUTM              PIC S9(4) COMP-5 OCCURS 16.
       01  QN                    PIC S9(9) COMP-5.
       01  TRN                   PIC S9(9) COMP-5.
       01  FTRN                  PIC S9(9) COMP-5.
       01  NON                   PIC S9(9) COMP-5.
       01  BOUCLE                PIC 9.
       01  OK                    PIC 9.
       01  CONNU-SEUL            PIC 9.
       01  DEPTH                 PIC S9(9) COMP-5.
       01  SCAN                  PIC S9(9) COMP-5.
       01  FINI                  PIC 9.
       01  I                     PIC S9(9) COMP-5.
       01  J                     PIC S9(9) COMP-5.
       01  P                     PIC S9(9) COMP-5.
       01  K                     PIC S9(9) COMP-5.
       01  RR                    PIC S9(9) COMP-5.
       01  CC                    PIC S9(9) COMP-5.
       01  E                     PIC S9(9) COMP-5.
       01  A                     PIC S9(9) COMP-5.
       01  B                     PIC S9(9) COMP-5.
       01  EA                    PIC S9(9) COMP-5.
       01  EB                    PIC S9(9) COMP-5.
       01  DD                    PIC S9(9) COMP-5.
       01  FF                    PIC S9(9) COMP-5.
       01  M                     PIC S9(9) COMP-5.
       01  W                     PIC S9(9) COMP-5.
       01  X                     PIC S9(9) COMP-5.
       01  SV-E                  PIC S9(9) COMP-5.
       01  SV-V                  PIC S9(9) COMP-5.
       01  CP                    PIC S9(9) COMP-5.
       01  CK                    PIC S9(9) COMP-5.
       01  CX                    PIC S9(9) COMP-5.
       01  C-ON                  PIC S9(9) COMP-5.
       01  C-UN                  PIC S9(9) COMP-5.
       01  C-V                   PIC S9(9) COMP-5.
       01  C-OK                  PIC 9.
       01  SF-I                  PIC S9(9) COMP-5.
       01  SF-V                  PIC S9(9) COMP-5.
       01  TOTAL                 PIC S9(18) COMP-5.
       01  REP1                  PIC S9(18) COMP-5.
       01  REP2                  PIC S9(18) COMP-5.
       01  AFF                   PIC -(18)9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           OPEN INPUT ENTREE
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL WS-EOF = 1
               MOVE SPACES TO LIGNE
               READ ENTREE
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       INSPECT LIGNE REPLACING ALL X"0D" BY SPACE
                       IF LIGNE NOT = SPACES
                           ADD 1 TO R
                           MOVE LIGNE TO LG(R)
                           COMPUTE LGL(R) = FUNCTION LENGTH(
                               FUNCTION TRIM(LIGNE TRAILING))
                           IF LGL(R) > C MOVE LGL(R) TO C END-IF
                       END-IF
               END-READ
           END-PERFORM
           CLOSE ENTREE
           COMPUTE N = R * C
           COMPUTE N2 = 2 * N
           MOVE 0 TO NCELL
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > R
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > C
                   COMPUTE P = (I - 1) * C + J
                   IF J <= LGL(I)
                       MOVE LG(I)(J:1) TO G(P)
                   ELSE
                       MOVE "#" TO G(P)
                   END-IF
                   IF G(P) NOT = "#" ADD 1 TO NCELL END-IF
               END-PERFORM
           END-PERFORM
           *> aretes incidentes : haut, droite, bas, gauche (-1 hors grille)
           PERFORM VARYING P FROM 0 BY 1 UNTIL P >= N
               DIVIDE P BY C GIVING RR REMAINDER CC
               IF RR > 0 COMPUTE INC(4 * P + 1) = 2 * (P - C) + 1
               ELSE MOVE -1 TO INC(4 * P + 1) END-IF
               IF CC < C - 1 COMPUTE INC(4 * P + 2) = 2 * P
               ELSE MOVE -1 TO INC(4 * P + 2) END-IF
               IF RR < R - 1 COMPUTE INC(4 * P + 3) = 2 * P + 1
               ELSE MOVE -1 TO INC(4 * P + 3) END-IF
               IF CC > 0 COMPUTE INC(4 * P + 4) = 2 * (P - 1)
               ELSE MOVE -1 TO INC(4 * P + 4) END-IF
           END-PERFORM
           *> cout par masque (haut=1 droite=2 bas=4 gauche=8), index +1
           INITIALIZE COUTS
           MOVE 11 TO COUTM(4)
           MOVE 2 TO COUTM(6)
           MOVE 5 TO COUTM(7)
           MOVE 13 TO COUTM(10)
           MOVE 3 TO COUTM(11)
           MOVE 7 TO COUTM(13)

           *> partie 1
           MOVE 0 TO BOUCLE
           PERFORM INITIALISER
           IF OK = 1 PERFORM PROPAGER END-IF
           IF OK = 1
               MOVE 1 TO CONNU-SEUL
               PERFORM SCORER
               MOVE TOTAL TO REP1
           ELSE
               MOVE -1 TO REP1
           END-IF
           *> partie 2
           MOVE 1 TO BOUCLE
           MOVE -1 TO REP2
           PERFORM INITIALISER
           IF OK = 1
               PERFORM PROPAGER
               MOVE 0 TO DEPTH
               MOVE 0 TO SCAN
               MOVE 0 TO FINI
               PERFORM UNTIL FINI = 1
                   IF OK = 1
                       PERFORM UNTIL SCAN >= N2
                               OR ST(SCAN + 1) < 0
                           ADD 1 TO SCAN
                       END-PERFORM
                       IF SCAN >= N2
                           MOVE 0 TO CONNU-SEUL
                           PERFORM SCORER
                           MOVE TOTAL TO REP2
                           MOVE 1 TO FINI
                       ELSE
                           ADD 1 TO DEPTH
                           MOVE SCAN TO D-E(DEPTH)
                           MOVE 1 TO D-V(DEPTH)
                           MOVE TRN TO D-T(DEPTH)
                           MOVE FTRN TO D-F(DEPTH)
                           MOVE NON TO D-N(DEPTH)
                           MOVE SCAN TO SV-E
                           MOVE 1 TO SV-V
                           PERFORM POSER
                           PERFORM PROPAGER
                       END-IF
                   ELSE
                       PERFORM UNTIL DEPTH = 0 OR D-V(DEPTH) NOT = 0
                           SUBTRACT 1 FROM DEPTH
                       END-PERFORM
                       IF DEPTH = 0
                           MOVE 1 TO FINI
                       ELSE
                           PERFORM UNTIL TRN <= D-T(DEPTH)
                               MOVE -1 TO ST(TR(TRN) + 1)
                               SUBTRACT 1 FROM TRN
                           END-PERFORM
                           PERFORM UNTIL FTRN <= D-F(DEPTH)
                               MOVE FTR-V(FTRN) TO FIN(FTR-I(FTRN) + 1)
                               SUBTRACT 1 FROM FTRN
                           END-PERFORM
                           MOVE D-N(DEPTH) TO NON
                           MOVE 0 TO QN
                           MOVE D-E(DEPTH) TO SCAN
                           MOVE 0 TO D-V(DEPTH)
                           MOVE D-E(DEPTH) TO SV-E
                           MOVE 0 TO SV-V
                           PERFORM POSER
                           PERFORM PROPAGER
                       END-IF
                   END-IF
               END-PERFORM
           END-IF
           MOVE REP1 TO AFF
           DISPLAY FUNCTION TRIM(AFF)
           MOVE REP2 TO AFF
           DISPLAY FUNCTION TRIM(AFF)
           STOP RUN.

       *> SV-E <- SV-V, dans la file et dans le journal
       POSER.
           MOVE SV-V TO ST(SV-E + 1)
           ADD 1 TO QN
           MOVE SV-E TO Q(QN)
           ADD 1 TO TRN
           MOVE SV-E TO TR(TRN).

       *> FIN(SF-I) <- SF-V, ancienne valeur au journal
       CHANGER-FIN.
           ADD 1 TO FTRN
           MOVE SF-I TO FTR-I(FTRN)
           MOVE FIN(SF-I + 1) TO FTR-V(FTRN)
           MOVE SF-V TO FIN(SF-I + 1).

       *> regle "exactement 2 sur 4" sur la case CP ; C-OK = 0 si contradiction
       CASE-REGLE.
           MOVE 1 TO C-OK
           IF G(CP + 1) = "#" EXIT PARAGRAPH END-IF
           MOVE 0 TO C-ON
           MOVE 0 TO C-UN
           PERFORM VARYING CK FROM 1 BY 1 UNTIL CK > 4
               MOVE INC(4 * CP + CK) TO CX
               IF CX >= 0
                   IF ST(CX + 1) = 1 ADD 1 TO C-ON END-IF
                   IF ST(CX + 1) < 0 ADD 1 TO C-UN END-IF
               END-IF
           END-PERFORM
           IF C-ON > 2 OR C-ON + C-UN < 2
               MOVE 0 TO C-OK
               EXIT PARAGRAPH
           END-IF
           IF C-UN > 0 AND (C-ON = 2 OR C-ON + C-UN = 2)
               IF C-ON = 2 MOVE 0 TO C-V ELSE MOVE 1 TO C-V END-IF
               PERFORM VARYING CK FROM 1 BY 1 UNTIL CK > 4
                   MOVE INC(4 * CP + CK) TO CX
                   IF CX >= 0
                       IF ST(CX + 1) < 0
                           MOVE CX TO SV-E
                           MOVE C-V TO SV-V
                           PERFORM POSER
                       END-IF
                   END-IF
               END-PERFORM
           END-IF.

       PROPAGER.
           MOVE 1 TO OK
           PERFORM UNTIL QN = 0
               MOVE Q(QN) TO E
               SUBTRACT 1 FROM QN
               DIVIDE E BY 2 GIVING A REMAINDER X
               IF X = 1 COMPUTE B = A + C ELSE COMPUTE B = A + 1 END-IF
               IF BOUCLE = 1 AND ST(E + 1) = 1
                   ADD 1 TO NON
                   MOVE FIN(A + 1) TO EA
                   MOVE FIN(B + 1) TO EB
                   IF EA = B
                       IF NON NOT = NCELL
                           MOVE 0 TO OK
                           MOVE 0 TO QN
                           EXIT PARAGRAPH
                       END-IF
                   ELSE
                       MOVE EA TO SF-I
                       MOVE EB TO SF-V
                       PERFORM CHANGER-FIN
                       MOVE EB TO SF-I
                       MOVE EA TO SF-V
                       PERFORM CHANGER-FIN
                       IF NON < NCELL - 1
                           COMPUTE DD = EB - EA
                           EVALUATE TRUE
                               WHEN DD = 1      COMPUTE FF = 2 * EA
                               WHEN DD = -1     COMPUTE FF = 2 * EB
                               WHEN DD = C      COMPUTE FF = 2 * EA + 1
                               WHEN DD = 0 - C  COMPUTE FF = 2 * EB + 1
                               WHEN OTHER       MOVE -1 TO FF
                           END-EVALUATE
                           IF FF >= 0
                               IF ST(FF + 1) < 0
                                   MOVE FF TO SV-E
                                   MOVE 0 TO SV-V
                                   PERFORM POSER
                               END-IF
                           END-IF
                       END-IF
                   END-IF
               END-IF
               MOVE A TO CP
               PERFORM CASE-REGLE
               IF C-OK = 1
                   MOVE B TO CP
                   PERFORM CASE-REGLE
               END-IF
               IF C-OK = 0
                   MOVE 0 TO OK
                   MOVE 0 TO QN
                   EXIT PARAGRAPH
               END-IF
           END-PERFORM.

       INITIALISER.
           MOVE 1 TO OK
           MOVE 0 TO QN
           MOVE 0 TO TRN
           MOVE 0 TO FTRN
           MOVE 0 TO NON
           PERFORM VARYING E FROM 1 BY 1 UNTIL E > N2
               MOVE 0 TO ST(E)
           END-PERFORM
           PERFORM VARYING P FROM 0 BY 1 UNTIL P >= N
               MOVE P TO FIN(P + 1)
               PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
                   MOVE INC(4 * P + K) TO X
                   IF X >= 0 MOVE -1 TO ST(X + 1) END-IF
               END-PERFORM
           END-PERFORM
           PERFORM VARYING P FROM 0 BY 1 UNTIL P >= N
               IF G(P + 1) = "#"
                   PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
                       MOVE INC(4 * P + K) TO X
                       IF X >= 0 MOVE 0 TO ST(X + 1) END-IF
                   END-PERFORM
               END-IF
           END-PERFORM
           PERFORM VARYING P FROM 0 BY 1 UNTIL P >= N
               EVALUATE G(P + 1)
                   WHEN "|" MOVE 5 TO M
                   WHEN "-" MOVE 10 TO M
                   WHEN "F" MOVE 6 TO M
                   WHEN "7" MOVE 12 TO M
                   WHEN "L" MOVE 3 TO M
                   WHEN "J" MOVE 9 TO M
                   WHEN OTHER MOVE 0 TO M
               END-EVALUATE
               IF M > 0
                   PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
                       MOVE INC(4 * P + K) TO X
                       MOVE FUNCTION MOD(M, 2) TO W
                       DIVIDE M BY 2 GIVING M
                       IF X < 0
                           IF W = 1 MOVE 0 TO OK END-IF
                       ELSE
                           IF ST(X + 1) < 0
                               MOVE W TO ST(X + 1)
                           ELSE
                               IF ST(X + 1) NOT = W MOVE 0 TO OK END-IF
                           END-IF
                       END-IF
                   END-PERFORM
               END-IF
           END-PERFORM
           IF OK = 0 EXIT PARAGRAPH END-IF
           *> file de depart : aretes fixees, puis un passage sur chaque case
           PERFORM VARYING P FROM 0 BY 1 UNTIL P >= N
               PERFORM VARYING K FROM 2 BY 1 UNTIL K > 3
                   MOVE INC(4 * P + K) TO X
                   IF X >= 0
                       IF ST(X + 1) >= 0
                           ADD 1 TO QN
                           MOVE X TO Q(QN)
                       END-IF
                   END-IF
               END-PERFORM
           END-PERFORM
           PERFORM VARYING P FROM 0 BY 1 UNTIL P >= N
               MOVE P TO CP
               PERFORM CASE-REGLE
               IF C-OK = 0
                   MOVE 0 TO OK
                   EXIT PARAGRAPH
               END-IF
           END-PERFORM.

       SCORER.
           MOVE 0 TO TOTAL
           PERFORM VARYING P FROM 0 BY 1 UNTIL P >= N
               IF G(P + 1) NOT = "#"
                   MOVE 0 TO M
                   MOVE 1 TO W
                   PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
                       MOVE INC(4 * P + K) TO X
                       IF X >= 0
                           IF ST(X + 1) = 1 ADD W TO M END-IF
                       END-IF
                       MULTIPLY 2 BY W
                   END-PERFORM
                   IF COUTM(M + 1) > 0
                       DIVIDE P BY C GIVING RR REMAINDER CC
                       COMPUTE TOTAL = TOTAL
                           + COUTM(M + 1) * (1 + RR + 1000 * CC)
                   ELSE
                       IF CONNU-SEUL = 0
                           MOVE -1 TO TOTAL
                           EXIT PARAGRAPH
                       END-IF
                   END-IF
               END-IF
           END-PERFORM.
