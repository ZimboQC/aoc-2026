      *> Jour 11 — Sprawling Warehouse. Partie 1 : interprétation depuis acc = 2026.
      *> Partie 2 : remontée du programme ; ensemble des entrées possibles = union
      *> d'intervalles fermés triés (tri rapide maison). Format libre.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SOLVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IN ASSIGN TO WS-PATH
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-IN.
       01 F-LINE PIC X(256).
       WORKING-STORAGE SECTION.
       01 WS-PATH PIC X(256).
       01 WS-EOF PIC 9 VALUE 0.
       01 NP PIC 9(6) VALUE 0.
       01 I PIC S9(9) COMP-5.
       01 J PIC S9(9) COMP-5.
       01 K PIC S9(9) COMP-5.
       01 M PIC S9(9) COMP-5.
       01 N PIC S9(9) COMP-5.
       01 W PIC S9(9) COMP-5.
       01 WS-POS PIC S9(9) COMP-5.
       01 WS-BODY PIC X(256).
       01 WS-COND PIC X(64).
       01 WS-RHS PIC X(64).
       01 WS-TMP PIC X(64).
       01 ACC PIC S9(18) COMP-5.
       01 P1 PIC S9(18) COMP-5.
       01 P2 PIC S9(18) COMP-5.
       01 NEG PIC S9(18) COMP-5 VALUE -1000000000000000000.
       01 POSV PIC S9(18) COMP-5 VALUE 1000000000000000000.
       01 TLO PIC S9(18) COMP-5.
       01 THI PIC S9(18) COMP-5.
       01 SLO PIC S9(18) COMP-5.
       01 SHI PIC S9(18) COMP-5.
       01 PA PIC S9(18) COMP-5.
       01 PB PIC S9(18) COMP-5.
       01 AA PIC S9(18) COMP-5.
       01 BB PIC S9(18) COMP-5.
       01 OUT-NUM PIC -(17)9.
       01 PROG-TAB.
          05 PROG OCCURS 1000 TIMES.
             10 P-KIND PIC X.
             10 P-X PIC S9(18) COMP-5.
             10 P-COP PIC X.
             10 P-Y PIC S9(18) COMP-5.
       01 CAP PIC S9(9) COMP-5 VALUE 4000000.
       01 A-LO OCCURS 4000000 TIMES PIC S9(18) COMP-5.
       01 A-HI OCCURS 4000000 TIMES PIC S9(18) COMP-5.
       01 T-LO OCCURS 4000000 TIMES PIC S9(18) COMP-5.
       01 T-HI OCCURS 4000000 TIMES PIC S9(18) COMP-5.
       01 S-LO OCCURS 4000000 TIMES PIC S9(18) COMP-5.
       01 S-HI OCCURS 4000000 TIMES PIC S9(18) COMP-5.
      *> pile du tri rapide
       01 STK-L OCCURS 200 TIMES PIC S9(9) COMP-5.
       01 STK-H OCCURS 200 TIMES PIC S9(9) COMP-5.
       01 SP PIC S9(9) COMP-5.
       01 QL PIC S9(9) COMP-5.
       01 QH PIC S9(9) COMP-5.
       01 PIV PIC S9(18) COMP-5.
       01 II PIC S9(9) COMP-5.
       01 JJ PIC S9(9) COMP-5.
       01 MID PIC S9(9) COMP-5.
       01 SWL PIC S9(18) COMP-5.
       01 SWH PIC S9(18) COMP-5.
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT WS-PATH FROM COMMAND-LINE
           IF WS-PATH = SPACES MOVE "input.txt" TO WS-PATH END-IF
           OPEN INPUT F-IN
           PERFORM UNTIL WS-EOF = 1
               MOVE SPACES TO F-LINE
               READ F-IN AT END MOVE 1 TO WS-EOF
               NOT AT END
                   IF FUNCTION TRIM(F-LINE) NOT = SPACES
                       ADD 1 TO NP
                       PERFORM PARSE-LINE
                   END-IF
               END-READ
           END-PERFORM
           CLOSE F-IN
           PERFORM PART1
           PERFORM PART2
           MOVE P1 TO OUT-NUM DISPLAY FUNCTION TRIM(OUT-NUM)
           MOVE P2 TO OUT-NUM DISPLAY FUNCTION TRIM(OUT-NUM)
           STOP RUN.

       PARSE-LINE.
           MOVE F-LINE TO WS-BODY
           MOVE SPACE TO P-COP(NP)
           MOVE 0 TO P-Y(NP)
           MOVE FUNCTION TRIM(WS-BODY) TO WS-BODY
           MOVE 0 TO WS-POS
           INSPECT WS-BODY TALLYING WS-POS FOR CHARACTERS BEFORE " if acc "
           IF WS-POS < FUNCTION LENGTH(FUNCTION TRIM(WS-BODY))
               COMPUTE I = WS-POS + 1
               MOVE WS-BODY(WS-POS + 9:) TO WS-COND
               MOVE WS-BODY(1:WS-POS) TO WS-TMP
               MOVE FUNCTION TRIM(WS-COND) TO WS-COND
               MOVE WS-COND(1:1) TO P-COP(NP)
               MOVE FUNCTION NUMVAL(WS-COND(2:)) TO P-Y(NP)
               MOVE WS-TMP TO WS-BODY
           END-IF
           MOVE 0 TO WS-POS
           INSPECT WS-BODY TALLYING WS-POS FOR CHARACTERS BEFORE "="
           MOVE FUNCTION TRIM(WS-BODY(WS-POS + 2:)) TO WS-RHS
           IF WS-RHS(1:5) = "acc +"
               MOVE "+" TO P-KIND(NP)
               MOVE FUNCTION NUMVAL(WS-RHS(6:)) TO P-X(NP)
           ELSE
               MOVE "-" TO P-KIND(NP)
               MOVE 0 TO WS-POS
               INSPECT WS-RHS TALLYING WS-POS FOR CHARACTERS BEFORE " - "
               MOVE FUNCTION NUMVAL(WS-RHS(1:WS-POS)) TO P-X(NP)
           END-IF.

       PART1.
           MOVE 2026 TO ACC
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > NP
               EVALUATE TRUE
               WHEN P-COP(I) = "<" AND NOT (ACC < P-Y(I)) CONTINUE
               WHEN P-COP(I) = ">" AND NOT (ACC > P-Y(I)) CONTINUE
               WHEN OTHER
                   IF P-KIND(I) = "+" COMPUTE ACC = ACC + P-X(I)
                   ELSE COMPUTE ACC = P-X(I) - ACC END-IF
               END-EVALUATE
           END-PERFORM
           MOVE ACC TO P1.

       PART2.
           MOVE 1 TO N
           MOVE 2026 TO A-LO(1) A-HI(1)
           PERFORM VARYING I FROM NP BY -1 UNTIL I < 1
               IF P-COP(I) = "<"
                   MOVE NEG TO TLO COMPUTE THI = P-Y(I) - 1
                   MOVE P-Y(I) TO SLO MOVE POSV TO SHI
               ELSE
                   COMPUTE TLO = P-Y(I) + 1 MOVE POSV TO THI
                   MOVE NEG TO SLO MOVE P-Y(I) TO SHI
               END-IF
               MOVE 0 TO M
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > N
                   IF P-KIND(I) = "+"
                       COMPUTE PA = A-LO(J) - P-X(I)
                       COMPUTE PB = A-HI(J) - P-X(I)
                   ELSE
                       COMPUTE PA = P-X(I) - A-HI(J)
                       COMPUTE PB = P-X(I) - A-LO(J)
                   END-IF
                   IF P-COP(I) NOT = SPACE
                       IF PA < TLO MOVE TLO TO PA END-IF
                       IF PB > THI MOVE THI TO PB END-IF
                   END-IF
                   ADD 1 TO M
                   MOVE PA TO T-LO(M) MOVE PB TO T-HI(M)
               END-PERFORM
               IF P-COP(I) NOT = SPACE
                   PERFORM VARYING J FROM 1 BY 1 UNTIL J > N
                       MOVE A-LO(J) TO AA MOVE A-HI(J) TO BB
                       IF AA < SLO MOVE SLO TO AA END-IF
                       IF BB > SHI MOVE SHI TO BB END-IF
                       ADD 1 TO M
                       MOVE AA TO T-LO(M) MOVE BB TO T-HI(M)
                   END-PERFORM
               END-IF
               PERFORM NORM
           END-PERFORM
           MOVE 0 TO P2
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > N
               IF A-LO(J) <= NEG OR A-HI(J) >= POSV
                   DISPLAY "preimage infinie" UPON SYSERR
                   MOVE 1 TO RETURN-CODE STOP RUN
               END-IF
               COMPUTE P2 = P2 + A-HI(J) - A-LO(J) + 1
           END-PERFORM.

      *> retire les vides, trie T par borne basse, fusionne dans A ; N = nombre
       NORM.
           MOVE 0 TO W
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > M
               IF T-LO(J) <= T-HI(J)
                   ADD 1 TO W
                   MOVE T-LO(J) TO S-LO(W) MOVE T-HI(J) TO S-HI(W)
               END-IF
           END-PERFORM
           IF W > 1 PERFORM QSORT END-IF
           MOVE 0 TO K
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > W
               IF K > 0 AND S-LO(J) <= A-HI(K) + 1
                   IF S-HI(J) > A-HI(K) MOVE S-HI(J) TO A-HI(K) END-IF
               ELSE
                   ADD 1 TO K
                   MOVE S-LO(J) TO A-LO(K) MOVE S-HI(J) TO A-HI(K)
               END-IF
           END-PERFORM
           MOVE K TO N.

       QSORT.
           MOVE 1 TO SP
           MOVE 1 TO STK-L(1) MOVE W TO STK-H(1)
           PERFORM UNTIL SP = 0
               MOVE STK-L(SP) TO QL MOVE STK-H(SP) TO QH
               SUBTRACT 1 FROM SP
               PERFORM UNTIL QL >= QH
                   COMPUTE MID = QL + (QH - QL) / 2
                   MOVE S-LO(MID) TO PIV
                   MOVE QL TO II MOVE QH TO JJ
                   PERFORM UNTIL II > JJ
                       PERFORM UNTIL S-LO(II) >= PIV ADD 1 TO II END-PERFORM
                       PERFORM UNTIL S-LO(JJ) <= PIV SUBTRACT 1 FROM JJ END-PERFORM
                       IF II <= JJ
                           MOVE S-LO(II) TO SWL MOVE S-HI(II) TO SWH
                           MOVE S-LO(JJ) TO S-LO(II) MOVE S-HI(JJ) TO S-HI(II)
                           MOVE SWL TO S-LO(JJ) MOVE SWH TO S-HI(JJ)
                           ADD 1 TO II SUBTRACT 1 FROM JJ
                       END-IF
                   END-PERFORM
      *>            empiler la plus grande partie, boucler sur la plus petite
                   IF JJ - QL < QH - II
                       IF II < QH
                           ADD 1 TO SP MOVE II TO STK-L(SP) MOVE QH TO STK-H(SP)
                       END-IF
                       MOVE JJ TO QH
                   ELSE
                       IF QL < JJ
                           ADD 1 TO SP MOVE QL TO STK-L(SP) MOVE JJ TO STK-H(SP)
                       END-IF
                       MOVE II TO QL
                   END-IF
               END-PERFORM
           END-PERFORM.
