      *> AoC 2026 jour 6 -- Obscured Airfield (grille de lumieres
      *> emmelee), en COBOL (GnuCOBOL). Usage : ./solve <fichier> [ex]
      *> -> partie 1 puis partie 2 ("x,y").
      *> Lecture : lignes "id-v,v,..." ; voisins ranges dans une table
      *> VOISIN (4 par lumiere), sans doublon.
      *> Grille depliee une seule fois depuis un coin (degre 2) :
      *> rangee 0 le long du bord (voisin de degre < 4 qui n'est pas le
      *> precedent), puis case (r,j) = l'unique voisin de (r-1,j) qui
      *> n'est ni (r-2,j) ni (r-1,j-1) ni (r-1,j+1).
      *> Partie 1 : case (k/2,k/2). Partie 2 : les 8 matrices
      *> orthogonales, translation fixee par la lumiere 1, controle
      *> par 2 et 3. Un 2e argument = parametres de l'exemple.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PISTE.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ENTREE ASSIGN TO WS-FICHIER
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUT.

       DATA DIVISION.
       FILE SECTION.
       FD  ENTREE.
       01  LIGNE                 PIC X(512).

       WORKING-STORAGE SECTION.
       01  WS-FICHIER            PIC X(256) VALUE "input.txt".
       01  WS-ARG2               PIC X(16) VALUE SPACES.
       01  WS-STATUT             PIC XX.
       01  WS-FIN                PIC 9 VALUE 0.
       01  WS-EX                 PIC 9 VALUE 0.
       01  WS-I                  PIC S9(9) COMP-5.
       01  CAR                   PIC X.
       01  NOMBRE                PIC S9(9) COMP-5.
       01  ID-A                  PIC S9(9) COMP-5.
       01  ID-B                  PIC S9(9) COMP-5.
       01  MAXID                 PIC S9(9) COMP-5 VALUE 8191.
      *>   par lumiere (indice = ID) : presente, degre, 4 voisins, x, y
       01  LUMIERES.
           05 LUM OCCURS 8191 TIMES.
              10 PRESENTE         PIC 9 COMP-5 VALUE 0.
              10 DEG             PIC S9(4) COMP-5 VALUE 0.
              10 VOISIN          PIC S9(9) COMP-5 OCCURS 4 TIMES.
              10 PX              PIC S9(9) COMP-5.
              10 PY              PIC S9(9) COMP-5.
       01  NOEUDS                PIC S9(9) COMP-5 VALUE 0.
       01  DOUBLON               PIC 9 COMP-5.
       01  T                     PIC S9(4) COMP-5.
       01  U                     PIC S9(9) COMP-5.
       01  V                     PIC S9(9) COMP-5.
       01  K                     PIC S9(9) COMP-5.
       01  COIN                  PIC S9(9) COMP-5.
      *>   grille k x k, case (r,j) a l'indice r*k + j + 1
       01  GRILLE.
           05 CASE-G OCCURS 10000 TIMES PIC S9(9) COMP-5.
       01  R                     PIC S9(9) COMP-5.
       01  J                     PIC S9(9) COMP-5.
       01  HAUT                  PIC S9(9) COMP-5.
       01  B1                    PIC S9(9) COMP-5.
       01  B2                    PIC S9(9) COMP-5.
       01  B3                    PIC S9(9) COMP-5.
       01  PREC                  PIC S9(9) COMP-5.
       01  COUR                  PIC S9(9) COMP-5.
       01  SUIV                  PIC S9(9) COMP-5.
       01  CNT                   PIC S9(4) COMP-5.
       01  P1                    PIC S9(9) COMP-5.
       01  DEMI                  PIC S9(9) COMP-5.
      *>   partie 2
       01  MATRICES-V            PIC X(64) VALUE
           "+1+0+0+1+0-1+1+0-1+0+0-1+0+1-1+0+1+0+0-1-1+0+0+1+0+1+1+0+0-1-1+0".
       01  MATRICES REDEFINES MATRICES-V.
           05 MAT OCCURS 8 TIMES.
              10 MC              PIC S9 SIGN LEADING SEPARATE OCCURS 4 TIMES.
       01  CIBLES.
           05 CX                 PIC S9(9) COMP-5 OCCURS 3 TIMES.
           05 CY                 PIC S9(9) COMP-5 OCCURS 3 TIMES.
       01  CIBLE                 PIC S9(9) COMP-5.
       01  MI                    PIC S9(4) COMP-5.
       01  QI                    PIC S9(4) COMP-5.
       01  MA                    PIC S9(4) COMP-5.
       01  MB                    PIC S9(4) COMP-5.
       01  MCC                   PIC S9(4) COMP-5.
       01  MD                    PIC S9(4) COMP-5.
       01  TX                    PIC S9(9) COMP-5.
       01  TY                    PIC S9(9) COMP-5.
       01  OK                    PIC 9 COMP-5.
       01  TROUVE                PIC 9 COMP-5 VALUE 0.
       01  SX                    PIC S9(9) COMP-5.
       01  SY                    PIC S9(9) COMP-5.
       01  NX                    PIC S9(9) COMP-5.
       01  NY                    PIC S9(9) COMP-5.
       01  WS-AFF1               PIC -(9)9.
       01  WS-AFF2               PIC -(9)9.
       01  WS-AFF3               PIC -(9)9.

       PROCEDURE DIVISION.
       PRINCIPAL.
           ACCEPT WS-FICHIER FROM ARGUMENT-VALUE
           ACCEPT WS-ARG2 FROM ARGUMENT-VALUE
           IF WS-ARG2 NOT = SPACES
               MOVE 1 TO WS-EX
           END-IF
           OPEN INPUT ENTREE
           IF WS-STATUT NOT = "00"
               DISPLAY "Impossible d'ouvrir " FUNCTION TRIM(WS-FICHIER)
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL WS-FIN = 1
               MOVE SPACES TO LIGNE
               READ ENTREE
                   AT END MOVE 1 TO WS-FIN
                   NOT AT END PERFORM LIRE-LIGNE
               END-READ
           END-PERFORM
           CLOSE ENTREE
           PERFORM DEPLIER
           PERFORM PARTIE-2
           MOVE P1 TO WS-AFF1
           DISPLAY FUNCTION TRIM(WS-AFF1)
           MOVE SX TO WS-AFF2
           MOVE SY TO WS-AFF3
           DISPLAY FUNCTION TRIM(WS-AFF2) "," FUNCTION TRIM(WS-AFF3)
           STOP RUN.

      *> "a-b,c,d" : lit a, puis chaque voisin
       LIRE-LIGNE.
           MOVE 1 TO WS-I
           PERFORM LIRE-NOMBRE
           IF NOMBRE = 0
               EXIT PARAGRAPH
           END-IF
           MOVE NOMBRE TO ID-A
           PERFORM UNTIL WS-I > 512
               MOVE LIGNE(WS-I:1) TO CAR
               IF CAR = SPACE
                   EXIT PERFORM
               END-IF
               ADD 1 TO WS-I
               PERFORM LIRE-NOMBRE
               MOVE NOMBRE TO ID-B
               PERFORM AJOUTER-ARETE
           END-PERFORM.

       LIRE-NOMBRE.
           MOVE 0 TO NOMBRE
           PERFORM UNTIL WS-I > 512
               MOVE LIGNE(WS-I:1) TO CAR
               IF CAR < "0" OR CAR > "9"
                   EXIT PERFORM
               END-IF
               COMPUTE NOMBRE = NOMBRE * 10 + FUNCTION ORD(CAR)
                                - FUNCTION ORD("0")
               ADD 1 TO WS-I
           END-PERFORM.

       AJOUTER-ARETE.
           IF ID-A < 1 OR ID-A > MAXID OR ID-B < 1 OR ID-B > MAXID
               DISPLAY "ID hors bornes"
               STOP RUN RETURNING 1
           END-IF
           IF PRESENTE(ID-A) = 0
               MOVE 1 TO PRESENTE(ID-A)
               ADD 1 TO NOEUDS
           END-IF
           IF PRESENTE(ID-B) = 0
               MOVE 1 TO PRESENTE(ID-B)
               ADD 1 TO NOEUDS
           END-IF
           MOVE 0 TO DOUBLON
           PERFORM VARYING T FROM 1 BY 1 UNTIL T > DEG(ID-A)
               IF VOISIN(ID-A, T) = ID-B
                   MOVE 1 TO DOUBLON
               END-IF
           END-PERFORM
           IF DOUBLON = 1
               EXIT PARAGRAPH
           END-IF
           IF DEG(ID-A) = 4 OR DEG(ID-B) = 4
               DISPLAY "degre > 4"
               STOP RUN RETURNING 1
           END-IF
           ADD 1 TO DEG(ID-A)
           MOVE ID-B TO VOISIN(ID-A, DEG(ID-A))
           ADD 1 TO DEG(ID-B)
           MOVE ID-A TO VOISIN(ID-B, DEG(ID-B)).

       DEPLIER.
           MOVE 0 TO K
           PERFORM UNTIL (K + 1) * (K + 1) > NOEUDS
               ADD 1 TO K
           END-PERFORM
           IF K * K NOT = NOEUDS OR K < 2 OR K > 100
               DISPLAY "pas un carre (ou trop grand)"
               STOP RUN RETURNING 1
           END-IF
           MOVE 0 TO COIN
           PERFORM VARYING U FROM 1 BY 1 UNTIL U > MAXID OR COIN > 0
               IF PRESENTE(U) = 1 AND DEG(U) = 2
                   MOVE U TO COIN
               END-IF
           END-PERFORM
           IF COIN = 0
               DISPLAY "pas de coin"
               STOP RUN RETURNING 1
           END-IF
           MOVE COIN TO CASE-G(1)
           MOVE VOISIN(COIN, 1) TO CASE-G(2)
      *>   rangee 0 : le long du bord
           PERFORM VARYING J FROM 2 BY 1 UNTIL J >= K
               MOVE CASE-G(J - 1) TO PREC
               MOVE CASE-G(J) TO COUR
               MOVE 0 TO CNT
               PERFORM VARYING T FROM 1 BY 1 UNTIL T > DEG(COUR)
                   MOVE VOISIN(COUR, T) TO V
                   IF V NOT = PREC AND DEG(V) < 4
                       MOVE V TO SUIV
                       ADD 1 TO CNT
                   END-IF
               END-PERFORM
               IF CNT NOT = 1
                   DISPLAY "bord ambigu"
                   STOP RUN RETURNING 1
               END-IF
               MOVE SUIV TO CASE-G(J + 1)
           END-PERFORM
      *>   rangees 1 a k-1
           PERFORM VARYING R FROM 1 BY 1 UNTIL R >= K
               PERFORM VARYING J FROM 0 BY 1 UNTIL J >= K
                   MOVE CASE-G((R - 1) * K + J + 1) TO HAUT
                   MOVE -1 TO B1 B2 B3
                   IF J > 0
                       MOVE CASE-G((R - 1) * K + J) TO B1
                   END-IF
                   IF J + 1 < K
                       MOVE CASE-G((R - 1) * K + J + 2) TO B2
                   END-IF
                   IF R >= 2
                       MOVE CASE-G((R - 2) * K + J + 1) TO B3
                   END-IF
                   MOVE 0 TO CNT
                   PERFORM VARYING T FROM 1 BY 1 UNTIL T > DEG(HAUT)
                       MOVE VOISIN(HAUT, T) TO V
                       IF V NOT = B1 AND V NOT = B2 AND V NOT = B3
                           MOVE V TO SUIV
                           ADD 1 TO CNT
                       END-IF
                   END-PERFORM
                   IF CNT NOT = 1
                       DISPLAY "case ambigue"
                       STOP RUN RETURNING 1
                   END-IF
                   MOVE SUIV TO CASE-G(R * K + J + 1)
               END-PERFORM
           END-PERFORM
           IF FUNCTION MOD(K, 2) = 0
               DISPLAY "cote pair : pas de centre exact"
               STOP RUN RETURNING 1
           END-IF
      *>   K / 2 dans une expression garderait la decimale (20,5) :
      *>   division entiere a part, avec DIVIDE ... GIVING
           DIVIDE K BY 2 GIVING DEMI
           MOVE CASE-G(DEMI * K + DEMI + 1) TO P1.

       PARTIE-2.
           PERFORM VARYING R FROM 0 BY 1 UNTIL R >= K
               PERFORM VARYING J FROM 0 BY 1 UNTIL J >= K
                   MOVE CASE-G(R * K + J + 1) TO U
                   MOVE J TO PX(U)
                   MOVE R TO PY(U)
               END-PERFORM
           END-PERFORM
           IF WS-EX = 1
               MOVE 11 TO CX(1)  MOVE 20 TO CY(1)
               MOVE 10 TO CX(2)  MOVE 22 TO CY(2)
               MOVE 12 TO CX(3)  MOVE 20 TO CY(3)
               MOVE 7 TO CIBLE
           ELSE
               MOVE 47 TO CX(1)  MOVE 30 TO CY(1)
               MOVE 29 TO CX(2)  MOVE 59 TO CY(2)
               MOVE 56 TO CX(3)  MOVE 35 TO CY(3)
               MOVE 2026 TO CIBLE
           END-IF
           IF PRESENTE(1) = 0 OR PRESENTE(2) = 0 OR PRESENTE(3) = 0
              OR PRESENTE(CIBLE) = 0
               DISPLAY "lumiere manquante"
               STOP RUN RETURNING 1
           END-IF
           PERFORM VARYING MI FROM 1 BY 1 UNTIL MI > 8
               MOVE MC(MI, 1) TO MA
               MOVE MC(MI, 2) TO MB
               MOVE MC(MI, 3) TO MCC
               MOVE MC(MI, 4) TO MD
               COMPUTE TX = CX(1) - (MA * PX(1) + MB * PY(1))
               COMPUTE TY = CY(1) - (MCC * PX(1) + MD * PY(1))
               MOVE 1 TO OK
               PERFORM VARYING QI FROM 2 BY 1 UNTIL QI > 3
                   IF MA * PX(QI) + MB * PY(QI) + TX NOT = CX(QI)
                      OR MCC * PX(QI) + MD * PY(QI) + TY NOT = CY(QI)
                       MOVE 0 TO OK
                   END-IF
               END-PERFORM
               IF OK = 1
                   COMPUTE NX = MA * PX(CIBLE) + MB * PY(CIBLE) + TX
                   COMPUTE NY = MCC * PX(CIBLE) + MD * PY(CIBLE) + TY
                   IF TROUVE = 1 AND (NX NOT = SX OR NY NOT = SY)
                       DISPLAY "orientation non unique"
                       STOP RUN RETURNING 1
                   END-IF
                   MOVE NX TO SX
                   MOVE NY TO SY
                   MOVE 1 TO TROUVE
               END-IF
           END-PERFORM
           IF TROUVE = 0
               DISPLAY "aucune orientation"
               STOP RUN RETURNING 1
           END-IF.
