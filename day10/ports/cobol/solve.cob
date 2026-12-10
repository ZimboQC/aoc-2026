*> Jour 10 — Icy Expanse, port COBOL (GnuCOBOL, format libre).
*> Même algorithme que best.py (sans le dédoublonnage des robots) :
*>   P1 : distances BFS robot → abris, affectation de coût minimal par masques.
*>   P2 : A* sur l'état joint (base mixte, S9(18) COMP-5), h = max(distances seules, tables de
*>        paires exactes quand |Ca|×|Cb| ≤ 1000, itération de valeur), file par seaux de f
*>        (piles chaînées), table de hachage ouverte (clé MOD 524287, sondage linéaire).
*> Tables OCCURS : indices 0 rangés à +1. Limites : 1024 lignes de 1024 car. par région,
*> 65 536 cases, 16 robots, 4096 cases par compartiment, 16 abris, 2^19 états et entrées de file
*> par région, f < 8192.
*> Usage : ./solve input.txt  → deux lignes : partie 1, partie 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SOLVE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT INFILE ASSIGN TO DYNAMIC WS-FNAME
        ORGANIZATION IS LINE SEQUENTIAL
        FILE STATUS IS WS-FS.
DATA DIVISION.
FILE SECTION.
FD INFILE.
01 IN-REC                PIC X(1024).
WORKING-STORAGE SECTION.
01 WS-FNAME              PIC X(512) VALUE SPACES.
01 WS-FS                 PIC XX.
01 WS-EOF                PIC 9 VALUE 0.
01 HH                    PIC S9(9) COMP-5 VALUE 0.
01 WW                    PIC S9(9) COMP-5 VALUE 0.
01 HW                    PIC S9(9) COMP-5 VALUE 0.
01 LINES-TAB.
   05 LINE-E OCCURS 1024.
      10 LTXT            PIC X(1024).
      10 LLEN            PIC S9(9) COMP-5.
01 GRID-TAB.
   05 GRID               PIC X OCCURS 65536.
01 CMAP-TAB.
   05 CMAP               PIC S9(9) COMP-5 OCCURS 65536.
01 SID-TAB.
   05 SID                PIC S9(9) COMP-5 OCCURS 65536.
01 NROB                  PIC S9(9) COMP-5 VALUE 0.
01 ROBTAB.
   05 ROB OCCURS 16.
      10 RSZ             PIC S9(9) COMP-5.
      10 RCELL OCCURS 4096.
         15 CABS         PIC S9(9) COMP-5.
         15 CISG         PIC S9(4) COMP-5.
         15 CDSH         PIC S9(9) COMP-5.
         15 CT           PIC S9(9) COMP-5 OCCURS 4.
01 QUEUE-TAB.
   05 QU                 PIC S9(9) COMP-5 OCCURS 4096.
01 TMPD-TAB.
   05 TMPD               PIC S9(9) COMP-5 OCCURS 4096.
01 SRC-TAB.
   05 SRCB               PIC S9(9) COMP-5 OCCURS 4096.
01 COST-TAB.
   05 COST-ROW OCCURS 16.
      10 COST            PIC S9(18) COMP-5 OCCURS 16.
01 POW2-TAB.
   05 POW2               PIC S9(9) COMP-5 OCCURS 17.
01 DP-TAB.
   05 DP                 PIC S9(18) COMP-5 OCCURS 65536.
01 PAIR-TAB.
   05 PAIR-E OCCURS 128.
      10 PA              PIC S9(9) COMP-5.
      10 PB              PIC S9(9) COMP-5.
      10 PV              PIC S9(9) COMP-5 OCCURS 1000.
01 MULT-TAB.
   05 MULT               PIC S9(18) COMP-5 OCCURS 16.
01 POS-TAB.
   05 POS                PIC S9(9) COMP-5 OCCURS 16.
01 NPOS-TAB.
   05 NPOS               PIC S9(9) COMP-5 OCCURS 16.
01 HASH-TAB.
   05 HENT OCCURS 524288.
      10 HKEY            PIC S9(18) COMP-5.
      10 HVAL            PIC S9(9) COMP-5.
01 HEAD-TAB.
   05 HEAD               PIC S9(9) COMP-5 OCCURS 8192.
01 NODE-TAB.
   05 NODE-E OCCURS 524288.
      10 NST             PIC S9(18) COMP-5.
      10 NG              PIC S9(9) COMP-5.
      10 NNEXT           PIC S9(9) COMP-5.
01 NNODES                PIC S9(9) COMP-5.
01 NPAIR                 PIC S9(9) COMP-5.
01 PROD1                 PIC S9(18) COMP-5 VALUE 1.
01 PROD2                 PIC S9(18) COMP-5 VALUE 1.
01 RES                   PIC S9(18) COMP-5.
01 BEST                  PIC S9(18) COMP-5.
01 INF                   PIC S9(18) COMP-5 VALUE 1000000000000000000.
01 VV                    PIC S9(18) COMP-5.
01 S                     PIC S9(18) COMP-5.
01 NSTATE                PIC S9(18) COMP-5.
01 HKY                   PIC S9(18) COMP-5.
01 TQ                    PIC S9(18) COMP-5.
01 SLOT                  PIC S9(9) COMP-5.
01 HV                    PIC S9(9) COMP-5.
01 HFOUND                PIC 9.
01 I                     PIC S9(9) COMP-5.
01 J                     PIC S9(9) COMP-5.
01 K                     PIC S9(9) COMP-5.
01 D                     PIC S9(9) COMP-5.
01 R                     PIC S9(9) COMP-5.
01 C                     PIC S9(9) COMP-5.
01 A                     PIC S9(9) COMP-5.
01 B                     PIC S9(9) COMP-5.
01 P                     PIC S9(9) COMP-5.
01 Q                     PIC S9(9) COMP-5.
01 X                     PIC S9(9) COMP-5.
01 Y                     PIC S9(9) COMP-5.
01 XA                    PIC S9(9) COMP-5.
01 XB                    PIC S9(9) COMP-5.
01 NA                    PIC S9(9) COMP-5.
01 NB                    PIC S9(9) COMP-5.
01 NT                    PIC S9(9) COMP-5.
01 M                     PIC S9(9) COMP-5.
01 MM                    PIC S9(9) COMP-5.
01 NM                    PIC S9(9) COMP-5.
01 V                     PIC S9(9) COMP-5.
01 CHG                    PIC S9(9) COMP-5.
01 N                     PIC S9(9) COMP-5.
01 NS                    PIC S9(9) COMP-5.
01 NSRC                  PIC S9(9) COMP-5.
01 BR                    PIC S9(9) COMP-5.
01 QH                    PIC S9(9) COMP-5.
01 QT                    PIC S9(9) COMP-5.
01 CELL                  PIC S9(9) COMP-5.
01 PR                    PIC S9(9) COMP-5.
01 PC                    PIC S9(9) COMP-5.
01 PCNT                  PIC S9(9) COMP-5.
01 BITV                  PIC S9(9) COMP-5.
01 F                     PIC S9(9) COMP-5.
01 F2                    PIC S9(9) COMP-5.
01 G                     PIC S9(9) COMP-5.
01 G1                    PIC S9(9) COMP-5.
01 H                     PIC S9(9) COMP-5.
01 ND                    PIC S9(9) COMP-5.
01 DONE-FLAG             PIC 9.
01 OUT-NUM               PIC Z(17)9.

PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT WS-FNAME FROM ARGUMENT-VALUE
    IF WS-FNAME = SPACES
        MOVE "input.txt" TO WS-FNAME
    END-IF
    MOVE 1 TO POW2(1)
    PERFORM VARYING I FROM 2 BY 1 UNTIL I > 17
        COMPUTE POW2(I) = POW2(I - 1) * 2
    END-PERFORM
    OPEN INPUT INFILE
    IF WS-FS NOT = "00"
        DISPLAY "erreur : impossible d'ouvrir " FUNCTION TRIM(WS-FNAME) UPON SYSERR
        STOP RUN RETURNING 1
    END-IF
    PERFORM UNTIL WS-EOF = 1
        READ INFILE
            AT END
                MOVE 1 TO WS-EOF
                IF HH > 0
                    PERFORM DO-REGION
                END-IF
            NOT AT END
                IF IN-REC = SPACES
                    IF HH > 0
                        PERFORM DO-REGION
                    END-IF
                ELSE
                    ADD 1 TO HH
                    MOVE IN-REC TO LTXT(HH)
                    COMPUTE LLEN(HH) = FUNCTION LENGTH(FUNCTION TRIM(IN-REC TRAILING))
                    IF LLEN(HH) > WW
                        MOVE LLEN(HH) TO WW
                    END-IF
                END-IF
        END-READ
    END-PERFORM
    CLOSE INFILE
    MOVE PROD1 TO OUT-NUM
    DISPLAY FUNCTION TRIM(OUT-NUM)
    MOVE PROD2 TO OUT-NUM
    DISPLAY FUNCTION TRIM(OUT-NUM)
    STOP RUN.

DO-REGION.
    PERFORM BUILD-REGION
    PERFORM PART1
    COMPUTE PROD1 = PROD1 * RES
    PERFORM PART2
    COMPUTE PROD2 = PROD2 * RES
    MOVE 0 TO HH
    MOVE 0 TO WW.

*> voisin de CELL dans la direction D (0 haut, 1 bas, 2 gauche, 3 droite) → Q, ou -1
NBR.
    DIVIDE CELL BY WW GIVING PR REMAINDER PC
    MOVE -1 TO Q
    EVALUATE D
        WHEN 0
            IF PR > 0
                COMPUTE Q = CELL - WW
            END-IF
        WHEN 1
            IF PR < HH - 1
                COMPUTE Q = CELL + WW
            END-IF
        WHEN 2
            IF PC > 0
                COMPUTE Q = CELL - 1
            END-IF
        WHEN OTHER
            IF PC < WW - 1
                COMPUTE Q = CELL + 1
            END-IF
    END-EVALUATE
    IF Q >= 0
        IF GRID(Q + 1) = "#"
            MOVE -1 TO Q
        END-IF
    END-IF.

BUILD-REGION.
    COMPUTE HW = HH * WW
    PERFORM VARYING R FROM 1 BY 1 UNTIL R > HH
        PERFORM VARYING C FROM 1 BY 1 UNTIL C > WW
            COMPUTE P = (R - 1) * WW + C
            IF C <= LLEN(R)
                MOVE LTXT(R)(C:1) TO GRID(P)
            ELSE
                MOVE "#" TO GRID(P)
            END-IF
            MOVE -1 TO CMAP(P)
        END-PERFORM
    END-PERFORM
    MOVE 0 TO NROB
    PERFORM VARYING P FROM 0 BY 1 UNTIL P >= HW
        IF GRID(P + 1) = "@"
            ADD 1 TO NROB
            MOVE P TO CABS(NROB, 1)
            MOVE 0 TO CMAP(P + 1)
            MOVE 1 TO N
            MOVE 0 TO K
            PERFORM UNTIL K >= N
                MOVE CABS(NROB, K + 1) TO CELL
                PERFORM VARYING D FROM 0 BY 1 UNTIL D > 3
                    PERFORM NBR
                    IF Q >= 0
                        IF CMAP(Q + 1) < 0
                            MOVE N TO CMAP(Q + 1)
                            ADD 1 TO N
                            MOVE Q TO CABS(NROB, N)
                        END-IF
                    END-IF
                END-PERFORM
                ADD 1 TO K
            END-PERFORM
            MOVE N TO RSZ(NROB)
            PERFORM VARYING K FROM 0 BY 1 UNTIL K >= N
                MOVE CABS(NROB, K + 1) TO CELL
                IF GRID(CELL + 1) = "S"
                    MOVE 1 TO CISG(NROB, K + 1)
                ELSE
                    MOVE 0 TO CISG(NROB, K + 1)
                END-IF
                PERFORM VARYING D FROM 0 BY 1 UNTIL D > 3
                    PERFORM NBR
                    IF Q < 0
                        MOVE K TO CT(NROB, K + 1, D + 1)
                    ELSE
                        MOVE CMAP(Q + 1) TO CT(NROB, K + 1, D + 1)
                    END-IF
                END-PERFORM
            END-PERFORM
        END-IF
    END-PERFORM.

*> BFS dans le compartiment du robot BR depuis SRCB(1..NSRC) → TMPD
BFS-PARA.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > RSZ(BR)
        MOVE -1 TO TMPD(I)
    END-PERFORM
    MOVE 0 TO QT
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > NSRC
        MOVE SRCB(I) TO X
        MOVE 0 TO TMPD(X + 1)
        ADD 1 TO QT
        MOVE X TO QU(QT)
    END-PERFORM
    MOVE 0 TO QH
    PERFORM UNTIL QH >= QT
        ADD 1 TO QH
        MOVE QU(QH) TO X
        COMPUTE V = TMPD(X + 1) + 1
        PERFORM VARYING D FROM 1 BY 1 UNTIL D > 4
            MOVE CT(BR, X + 1, D) TO Y
            IF TMPD(Y + 1) < 0
                MOVE V TO TMPD(Y + 1)
                ADD 1 TO QT
                MOVE Y TO QU(QT)
            END-IF
        END-PERFORM
    END-PERFORM.

PART1.
    MOVE 0 TO NS
    PERFORM VARYING P FROM 1 BY 1 UNTIL P > HW
        IF GRID(P) = "S"
            MOVE NS TO SID(P)
            ADD 1 TO NS
        END-IF
    END-PERFORM
    PERFORM VARYING R FROM 1 BY 1 UNTIL R > NROB
        MOVE R TO BR
        MOVE 1 TO NSRC
        MOVE 0 TO SRCB(1)
        PERFORM BFS-PARA
        PERFORM VARYING J FROM 1 BY 1 UNTIL J > NS
            MOVE -1 TO COST(R, J)
        END-PERFORM
        PERFORM VARYING K FROM 1 BY 1 UNTIL K > RSZ(R)
            IF CISG(R, K) = 1
                MOVE CABS(R, K) TO X
                MOVE SID(X + 1) TO Y
                MOVE TMPD(K) TO COST(R, Y + 1)
            END-IF
        END-PERFORM
    END-PERFORM
    MOVE POW2(NS + 1) TO NM
    PERFORM VARYING M FROM 1 BY 1 UNTIL M > NM
        MOVE INF TO DP(M)
    END-PERFORM
    MOVE 0 TO DP(1)
    MOVE INF TO BEST
    PERFORM VARYING M FROM 0 BY 1 UNTIL M >= NM
        IF DP(M + 1) NOT = INF
            MOVE 0 TO PCNT
            MOVE M TO MM
            PERFORM UNTIL MM = 0
                DIVIDE MM BY 2 GIVING MM REMAINDER BITV
                ADD BITV TO PCNT
            END-PERFORM
            IF PCNT = NROB
                IF DP(M + 1) < BEST
                    MOVE DP(M + 1) TO BEST
                END-IF
            ELSE
                PERFORM VARYING J FROM 1 BY 1 UNTIL J > NS
                    DIVIDE M BY POW2(J) GIVING MM
                    DIVIDE MM BY 2 GIVING MM REMAINDER BITV
                    IF BITV = 0 AND COST(PCNT + 1, J) >= 0
                        COMPUTE VV = DP(M + 1) + COST(PCNT + 1, J)
                        COMPUTE X = M + POW2(J) + 1
                        IF VV < DP(X)
                            MOVE VV TO DP(X)
                        END-IF
                    END-IF
                END-PERFORM
            END-IF
        END-IF
    END-PERFORM
    MOVE BEST TO RES.

*> heuristique sur NPOS → H
HEUR.
    MOVE 0 TO H
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > NROB
        IF CDSH(I, NPOS(I) + 1) > H
            MOVE CDSH(I, NPOS(I) + 1) TO H
        END-IF
    END-PERFORM
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > NPAIR
        MOVE PA(K) TO A
        MOVE PB(K) TO B
        COMPUTE X = NPOS(A) * RSZ(B) + NPOS(B) + 1
        IF PV(K, X) > H
            MOVE PV(K, X) TO H
        END-IF
    END-PERFORM.

*> table de hachage : HKY → HV (2^30 si absent), SLOT = case trouvée
HFIND.
    DIVIDE HKY BY 524287 GIVING TQ REMAINDER SLOT
    MOVE 0 TO HFOUND
    MOVE 1073741824 TO HV
    PERFORM UNTIL HFOUND = 1
        IF HKEY(SLOT + 1) = 0
            MOVE 1 TO HFOUND
        ELSE
            IF HKEY(SLOT + 1) = HKY + 1
                MOVE HVAL(SLOT + 1) TO HV
                MOVE 1 TO HFOUND
            ELSE
                ADD 1 TO SLOT
                IF SLOT >= 524288
                    MOVE 0 TO SLOT
                END-IF
            END-IF
        END-IF
    END-PERFORM.

PART2.
*>  distances seules : BFS depuis les abris
    PERFORM VARYING R FROM 1 BY 1 UNTIL R > NROB
        MOVE 0 TO NSRC
        PERFORM VARYING K FROM 1 BY 1 UNTIL K > RSZ(R)
            IF CISG(R, K) = 1
                ADD 1 TO NSRC
                COMPUTE SRCB(NSRC) = K - 1
            END-IF
        END-PERFORM
        MOVE R TO BR
        PERFORM BFS-PARA
        PERFORM VARYING K FROM 1 BY 1 UNTIL K > RSZ(R)
            MOVE TMPD(K) TO CDSH(R, K)
        END-PERFORM
    END-PERFORM
*>  tables de paires : itération de valeur D = 1 + min_d D∘T_d
    MOVE 0 TO NPAIR
    PERFORM VARYING A FROM 1 BY 1 UNTIL A > NROB
        COMPUTE B = A + 1
        PERFORM UNTIL B > NROB
            MOVE RSZ(A) TO NA
            MOVE RSZ(B) TO NB
            COMPUTE NT = NA * NB
            IF NT <= 1000
                ADD 1 TO NPAIR
                MOVE A TO PA(NPAIR)
                MOVE B TO PB(NPAIR)
                PERFORM VARYING X FROM 0 BY 1 UNTIL X >= NT
                    DIVIDE X BY NB GIVING XA REMAINDER XB
                    IF CISG(A, XA + 1) = 1 AND CISG(B, XB + 1) = 1
                        MOVE 0 TO PV(NPAIR, X + 1)
                    ELSE
                        MOVE 536870912 TO PV(NPAIR, X + 1)
                    END-IF
                END-PERFORM
                MOVE 1 TO CHG
                PERFORM UNTIL CHG = 0
                    MOVE 0 TO CHG
                    PERFORM VARYING X FROM 0 BY 1 UNTIL X >= NT
                        IF PV(NPAIR, X + 1) > 0
                            DIVIDE X BY NB GIVING XA REMAINDER XB
                            MOVE 536870912 TO M
                            PERFORM VARYING D FROM 1 BY 1 UNTIL D > 4
                                COMPUTE Y = CT(A, XA + 1, D) * NB + CT(B, XB + 1, D) + 1
                                IF PV(NPAIR, Y) < M
                                    MOVE PV(NPAIR, Y) TO M
                                END-IF
                            END-PERFORM
                            ADD 1 TO M
                            IF M < PV(NPAIR, X + 1)
                                MOVE M TO PV(NPAIR, X + 1)
                                MOVE 1 TO CHG
                            END-IF
                        END-IF
                    END-PERFORM
                END-PERFORM
            END-IF
            ADD 1 TO B
        END-PERFORM
    END-PERFORM
*>  base mixte
    MOVE 1 TO MULT(1)
    PERFORM VARYING I FROM 2 BY 1 UNTIL I > NROB
        COMPUTE MULT(I) = MULT(I - 1) * RSZ(I - 1)
    END-PERFORM
*>  A* : file par seaux de f
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 524288
        MOVE 0 TO HKEY(I)
    END-PERFORM
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 8192
        MOVE -1 TO HEAD(I)
    END-PERFORM
    MOVE 0 TO NNODES
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > NROB
        MOVE 0 TO NPOS(I)
    END-PERFORM
    PERFORM HEUR
    MOVE H TO F
    MOVE 0 TO HKY
    PERFORM HFIND
    MOVE 1 TO HKEY(SLOT + 1)
    MOVE 0 TO HVAL(SLOT + 1)
    MOVE F TO F2
    MOVE 0 TO NSTATE
    MOVE 0 TO G1
    PERFORM PUSH-NODE
    MOVE 0 TO DONE-FLAG
    PERFORM UNTIL DONE-FLAG = 1
        IF HEAD(F + 1) < 0
            ADD 1 TO F
            IF F >= 8192
                DISPLAY "débordement des seaux" UPON SYSERR
                STOP RUN RETURNING 2
            END-IF
        ELSE
            MOVE HEAD(F + 1) TO ND
            MOVE NNEXT(ND) TO HEAD(F + 1)
            MOVE NST(ND) TO S
            MOVE NG(ND) TO G
            MOVE S TO HKY
            PERFORM HFIND
            IF HV = G
                IF G = F
                    MOVE G TO RES
                    MOVE 1 TO DONE-FLAG
                ELSE
                    PERFORM EXPAND
                END-IF
            END-IF
        END-IF
    END-PERFORM.

EXPAND.
    MOVE S TO TQ
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > NROB
        DIVIDE TQ BY RSZ(I) GIVING TQ REMAINDER POS(I)
    END-PERFORM
    COMPUTE G1 = G + 1
    PERFORM VARYING D FROM 1 BY 1 UNTIL D > 4
        MOVE 0 TO NSTATE
        PERFORM VARYING I FROM 1 BY 1 UNTIL I > NROB
            MOVE CT(I, POS(I) + 1, D) TO NPOS(I)
            COMPUTE NSTATE = NSTATE + NPOS(I) * MULT(I)
        END-PERFORM
        MOVE NSTATE TO HKY
        PERFORM HFIND
        IF G1 < HV
            COMPUTE HKEY(SLOT + 1) = NSTATE + 1
            MOVE G1 TO HVAL(SLOT + 1)
            PERFORM HEUR
            COMPUTE F2 = G1 + H
            PERFORM PUSH-NODE
        END-IF
    END-PERFORM.

*> empile (NSTATE, G1) dans le seau F2
PUSH-NODE.
    IF F2 >= 8192
        EXIT PARAGRAPH
    END-IF
    IF NNODES >= 524288
        DISPLAY "débordement de la file" UPON SYSERR
        STOP RUN RETURNING 2
    END-IF
    ADD 1 TO NNODES
    MOVE NSTATE TO NST(NNODES)
    MOVE G1 TO NG(NNODES)
    MOVE HEAD(F2 + 1) TO NNEXT(NNODES)
    MOVE NNODES TO HEAD(F2 + 1).
