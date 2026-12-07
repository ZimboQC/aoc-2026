      *> AoC 2026 jour 7 -- Lava Flows (lieux nommes, pelle et X),
      *> en COBOL (GnuCOBOL). Usage : ./solve <fichier>
      *> -> partie 1 (SHOVEL) puis partie 2 (X), "x,y" ou "?".
      *> Meme algorithme que best.py :
      *>  1. "at" et "from" sont des differences N - S = (dx,dy) :
      *>     union-find pondere (lieu = racine + decalage), l'origine
      *>     (id 1) reste toujours racine ;
      *>  2. "between" : 2N - A - B = 0 reecrit sur les racines,
      *>     Gauss-Jordan modulo P = 999 999 937 (produits < 10^18,
      *>     donc tiennent dans S9(18)), deux seconds membres (x, y) ;
      *>  3. un lieu est determine si sa racine est l'origine, ou un
      *>     pivot dont la ligne reduite n'a aucune variable libre.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LAVE.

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
       01  P                     PIC S9(18) COMP-5 VALUE 999999937.
       01  W1                    PIC X(32).
       01  W2                    PIC X(32).
       01  W3                    PIC X(32).
       01  W4                    PIC X(32).
       01  W5                    PIC X(32).
       01  W6                    PIC X(32).
       01  WA                    PIC X(32).
       01  WB                    PIC X(32).
       01  WNOM                  PIC X(32).
       01  CREER                 PIC 9 COMP-5.
       01  CLE                   PIC S9(18) COMP-5.
       01  H                     PIC S9(9) COMP-5.
       01  I                     PIC S9(9) COMP-5.
       01  J                     PIC S9(9) COMP-5.
       01  K                     PIC S9(9) COMP-5.
       01  R                     PIC S9(9) COMP-5.
       01  C                     PIC S9(9) COMP-5.
       01  IDN                   PIC S9(9) COMP-5.
       01  ID-N                  PIC S9(9) COMP-5.
       01  ID-A                  PIC S9(9) COMP-5.
       01  ID-B                  PIC S9(9) COMP-5.
       01  NN                    PIC S9(9) COMP-5 VALUE 1.
      *>   table de hachage des noms (cle = nom en base 27)
       01  HACHE.
           05 HK                 PIC S9(18) COMP-5 OCCURS 16384 VALUE 0.
           05 HI                 PIC S9(9) COMP-5 OCCURS 16384.
      *>   union-find : parent et decalage vers le parent
       01  UF.
           05 PAR                PIC S9(9) COMP-5 OCCURS 8192.
           05 OX                 PIC S9(18) COMP-5 OCCURS 8192.
           05 OY                 PIC S9(18) COMP-5 OCCURS 8192.
           05 KOL                PIC S9(9) COMP-5 OCCURS 8192.
       01  V                     PIC S9(9) COMP-5.
       01  RT                    PIC S9(9) COMP-5.
       01  FX                    PIC S9(18) COMP-5.
       01  FY                    PIC S9(18) COMP-5.
       01  RA                    PIC S9(9) COMP-5.
       01  RB                    PIC S9(9) COMP-5.
       01  AX                    PIC S9(18) COMP-5.
       01  AY                    PIC S9(18) COMP-5.
       01  BX                    PIC S9(18) COMP-5.
       01  BBY                   PIC S9(18) COMP-5.
       01  DX                    PIC S9(18) COMP-5.
       01  DY                    PIC S9(18) COMP-5.
       01  KX                    PIC S9(18) COMP-5.
       01  KY                    PIC S9(18) COMP-5.
      *>   instructions "between" : N, A, B
       01  BTS.
           05 BT OCCURS 2048.
              10 BTN             PIC S9(9) COMP-5.
              10 BTA             PIC S9(9) COMP-5.
              10 BTB             PIC S9(9) COMP-5.
       01  NB                    PIC S9(9) COMP-5 VALUE 0.
       01  NCOL                  PIC S9(9) COMP-5 VALUE 0.
       01  WW                    PIC S9(9) COMP-5.
       01  KF                    PIC S9(9) COMP-5.
       01  CX                    PIC S9(18) COMP-5.
       01  CY                    PIC S9(18) COMP-5.
      *>   matrice : 1 024 lignes x (1 024 colonnes + 2 seconds membres)
       01  MATRICE.
           05 MROW OCCURS 1024.
              10 MV              PIC S9(18) COMP-5 OCCURS 1026 VALUE 0.
       01  PIVROW                PIC S9(9) COMP-5 OCCURS 1024.
       01  PR                    PIC S9(9) COMP-5.
       01  SEL                   PIC S9(9) COMP-5.
       01  T                     PIC S9(18) COMP-5.
       01  Q                     PIC S9(18) COMP-5.
       01  F                     PIC S9(18) COMP-5.
       01  NF                    PIC S9(18) COMP-5.
       01  INV                   PIC S9(18) COMP-5.
       01  BASE                  PIC S9(18) COMP-5.
       01  EXPO                  PIC S9(18) COMP-5.
       01  QQ                    PIC S9(18) COMP-5.
       01  OK                    PIC 9 COMP-5.
       01  VX                    PIC S9(18) COMP-5.
       01  VY                    PIC S9(18) COMP-5.
       01  CIBLE                 PIC X(32).
       01  REP                   PIC X(64).
       01  AFF1                  PIC -(17)9.
       01  AFF2                  PIC -(17)9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           OPEN INPUT ENTREE
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           MOVE 1 TO PAR(1)
           MOVE 0 TO OX(1) OY(1)
           PERFORM UNTIL WS-FIN = 1
               MOVE SPACES TO LIGNE
               READ ENTREE
                   AT END MOVE 1 TO WS-FIN
                   NOT AT END PERFORM LIRE-LIGNE
               END-READ
           END-PERFORM
           CLOSE ENTREE
           PERFORM CONSTRUIRE
           PERFORM GAUSS
           MOVE "SHOVEL" TO CIBLE
           PERFORM REPONDRE
           MOVE "X" TO CIBLE
           PERFORM REPONDRE
           STOP RUN.

       LIRE-LIGNE.
           IF LIGNE = SPACES
               EXIT PARAGRAPH
           END-IF
           MOVE SPACES TO W1 W2 W3 W4 W5 W6
           UNSTRING LIGNE DELIMITED BY ALL SPACE
               INTO W1 W2 W3 W4 W5 W6
           END-UNSTRING
           MOVE 1 TO CREER
           MOVE W1 TO WNOM
           PERFORM NOM-ID
           MOVE IDN TO ID-N
           EVALUATE TRUE
               WHEN W3 = "at"
                   PERFORM LIRE-XY-W4
                   MOVE ID-N TO ID-A
                   MOVE 1 TO ID-B
                   PERFORM UNIR
               WHEN W3 = "between"
                   MOVE W4 TO WNOM
                   PERFORM NOM-ID
                   MOVE IDN TO ID-A
                   MOVE W6 TO WNOM
                   PERFORM NOM-ID
                   ADD 1 TO NB
                   MOVE ID-N TO BTN(NB)
                   MOVE ID-A TO BTA(NB)
                   MOVE IDN TO BTB(NB)
               WHEN OTHER
                   MOVE W3 TO W4
                   PERFORM LIRE-XY-W4
                   MOVE W5 TO WNOM
                   PERFORM NOM-ID
                   MOVE ID-N TO ID-A
                   MOVE IDN TO ID-B
                   PERFORM UNIR
           END-EVALUATE.

       LIRE-XY-W4.
           MOVE SPACES TO WA WB
           UNSTRING W4 DELIMITED BY "," INTO WA WB END-UNSTRING
           COMPUTE DX = FUNCTION NUMVAL(WA)
           COMPUTE DY = FUNCTION NUMVAL(WB).

      *>   WNOM -> IDN (CREER = 1 : ajoute le nom s'il est nouveau,
      *>   sinon IDN = 0 s'il est absent)
       NOM-ID.
           MOVE 0 TO CLE
           PERFORM VARYING I FROM 1 BY 1
                   UNTIL I > 32 OR WNOM(I:1) = SPACE
               COMPUTE CLE = CLE * 27 + FUNCTION ORD(WNOM(I:1)) - 65
           END-PERFORM
           COMPUTE H = FUNCTION MOD(CLE, 16381) + 1
           PERFORM UNTIL HK(H) = 0 OR HK(H) = CLE
               ADD 1 TO H
               IF H > 16384
                   MOVE 1 TO H
               END-IF
           END-PERFORM
           IF HK(H) = CLE
               MOVE HI(H) TO IDN
           ELSE
               IF CREER = 1
                   ADD 1 TO NN
                   MOVE CLE TO HK(H)
                   MOVE NN TO HI(H)
                   MOVE NN TO PAR(NN)
                   MOVE 0 TO OX(NN) OY(NN)
                   MOVE NN TO IDN
               ELSE
                   MOVE 0 TO IDN
               END-IF
           END-IF.

      *>   V -> racine RT et decalage (FX, FY)
       TROUVER.
           MOVE 0 TO FX FY
           PERFORM UNTIL PAR(V) = V
               ADD OX(V) TO FX
               ADD OY(V) TO FY
               MOVE PAR(V) TO V
           END-PERFORM
           MOVE V TO RT.

      *>   pos(ID-A) - pos(ID-B) = (DX, DY)
       UNIR.
           MOVE ID-A TO V
           PERFORM TROUVER
           MOVE RT TO RA
           MOVE FX TO AX
           MOVE FY TO AY
           MOVE ID-B TO V
           PERFORM TROUVER
           MOVE RT TO RB
           MOVE FX TO BX
           MOVE FY TO BBY
           IF RA = RB
               IF AX - BX NOT = DX OR AY - BBY NOT = DY
                   DISPLAY "contradiction" UPON SYSERR
                   STOP RUN RETURNING 1
               END-IF
               EXIT PARAGRAPH
           END-IF
           COMPUTE KX = DX + BX - AX
           COMPUTE KY = DY + BBY - AY
           IF RA = 1
               MOVE RB TO RA
               MOVE 1 TO RB
               COMPUTE KX = 0 - KX
               COMPUTE KY = 0 - KY
           END-IF
           MOVE RB TO PAR(RA)
           MOVE KX TO OX(RA)
           MOVE KY TO OY(RA).

       CONSTRUIRE.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > NN
               MOVE 0 TO KOL(I)
           END-PERFORM
           IF NB > 1024
               DISPLAY "trop de between" UPON SYSERR
               STOP RUN RETURNING 1
           END-IF
           PERFORM VARYING R FROM 1 BY 1 UNTIL R > NB
               MOVE 0 TO CX CY
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 3
                   EVALUATE J
                       WHEN 1 MOVE BTN(R) TO V
                              MOVE 2 TO KF
                       WHEN 2 MOVE BTA(R) TO V
                              MOVE -1 TO KF
                       WHEN 3 MOVE BTB(R) TO V
                              MOVE -1 TO KF
                   END-EVALUATE
                   PERFORM TROUVER
                   COMPUTE CX = CX - KF * FX
                   COMPUTE CY = CY - KF * FY
                   IF RT NOT = 1
                       IF KOL(RT) = 0
                           ADD 1 TO NCOL
                           MOVE NCOL TO KOL(RT)
                       END-IF
                       MOVE KOL(RT) TO C
                       COMPUTE MV(R, C) =
                           FUNCTION MOD(MV(R, C) + KF + P, P)
                   END-IF
               END-PERFORM
               COMPUTE MV(R, 1025) = FUNCTION MOD(CX, P)
               COMPUTE MV(R, 1026) = FUNCTION MOD(CY, P)
           END-PERFORM
           IF NCOL > 1024
               DISPLAY "trop de classes" UPON SYSERR
               STOP RUN RETURNING 1
           END-IF.

      *>   Gauss-Jordan modulo P ; colonnes 1..NCOL, puis 1025 et 1026
       GAUSS.
           MOVE 1 TO PR
           PERFORM VARYING C FROM 1 BY 1 UNTIL C > NCOL
               MOVE 0 TO PIVROW(C)
               MOVE 0 TO SEL
               PERFORM VARYING R FROM PR BY 1
                       UNTIL R > NB OR SEL > 0
                   IF MV(R, C) NOT = 0
                       MOVE R TO SEL
                   END-IF
               END-PERFORM
               IF SEL > 0
                   IF SEL NOT = PR
                       PERFORM VARYING K FROM 1 BY 1 UNTIL K > 1026
                           MOVE MV(SEL, K) TO T
                           MOVE MV(PR, K) TO MV(SEL, K)
                           MOVE T TO MV(PR, K)
                       END-PERFORM
                   END-IF
                   MOVE MV(PR, C) TO BASE
                   COMPUTE EXPO = P - 2
                   PERFORM PUISSANCE
                   PERFORM VARYING K FROM C BY 1 UNTIL K > 1026
                       IF MV(PR, K) NOT = 0
                           COMPUTE T = MV(PR, K) * INV
                           DIVIDE T BY P GIVING QQ REMAINDER MV(PR, K)
                       END-IF
                       IF K = NCOL
                           MOVE 1024 TO K
                       END-IF
                   END-PERFORM
                   PERFORM VARYING R FROM 1 BY 1 UNTIL R > NB
                       IF R NOT = PR AND MV(R, C) NOT = 0
                           COMPUTE NF = P - MV(R, C)
                           PERFORM VARYING K FROM C BY 1 UNTIL K > 1026
                               IF MV(PR, K) NOT = 0
                                   COMPUTE T = MV(R, K) + NF * MV(PR, K)
                                   DIVIDE T BY P GIVING QQ
                                       REMAINDER MV(R, K)
                               END-IF
                               IF K = NCOL
                                   MOVE 1024 TO K
                               END-IF
                           END-PERFORM
                       END-IF
                   END-PERFORM
                   MOVE PR TO PIVROW(C)
                   ADD 1 TO PR
               END-IF
           END-PERFORM
           PERFORM VARYING R FROM PR BY 1 UNTIL R > NB
               IF MV(R, 1025) NOT = 0 OR MV(R, 1026) NOT = 0
                   DISPLAY "contradiction" UPON SYSERR
                   STOP RUN RETURNING 1
               END-IF
           END-PERFORM.

      *>   INV = BASE ^ EXPO mod P
       PUISSANCE.
           MOVE 1 TO INV
           PERFORM UNTIL EXPO = 0
               IF FUNCTION MOD(EXPO, 2) = 1
                   COMPUTE T = INV * BASE
                   DIVIDE T BY P GIVING QQ REMAINDER INV
               END-IF
               COMPUTE T = BASE * BASE
               DIVIDE T BY P GIVING QQ REMAINDER BASE
               DIVIDE EXPO BY 2 GIVING EXPO
           END-PERFORM.

       REPONDRE.
           MOVE "?" TO REP
           MOVE 0 TO CREER
           MOVE CIBLE TO WNOM
           PERFORM NOM-ID
           IF IDN > 0
               MOVE IDN TO V
               PERFORM TROUVER
               MOVE 0 TO VX VY
               MOVE 1 TO OK
               IF RT NOT = 1
                   MOVE KOL(RT) TO C
                   IF C = 0
                       MOVE 0 TO OK
                   ELSE
                       IF PIVROW(C) = 0
                           MOVE 0 TO OK
                       END-IF
                   END-IF
                   IF OK = 1
                       MOVE PIVROW(C) TO R
                       PERFORM VARYING K FROM 1 BY 1 UNTIL K > NCOL
                           IF K NOT = C AND MV(R, K) NOT = 0
                               MOVE 0 TO OK
                           END-IF
                       END-PERFORM
                   END-IF
                   IF OK = 1
                       MOVE MV(R, 1025) TO VX
                       MOVE MV(R, 1026) TO VY
                       IF VX > P / 2
                           SUBTRACT P FROM VX
                       END-IF
                       IF VY > P / 2
                           SUBTRACT P FROM VY
                       END-IF
                   END-IF
               END-IF
               IF OK = 1
                   COMPUTE AFF1 = VX + FX
                   COMPUTE AFF2 = VY + FY
                   MOVE SPACES TO REP
                   STRING FUNCTION TRIM(AFF1) DELIMITED BY SIZE
                          "," DELIMITED BY SIZE
                          FUNCTION TRIM(AFF2) DELIMITED BY SIZE
                          INTO REP
                   END-STRING
               END-IF
           END-IF
           DISPLAY FUNCTION TRIM(REP).
