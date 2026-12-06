; AoC 2026 jour 6 — Obscured Airfield (grille de lumières emmêlée), en assembleur x86-64
; (NASM, Linux). Aucun libc : uniquement des appels système (open, read, close, write, exit).
; Lecture : lignes « id-v,v,… » ; jusqu'à 4 voisins par lumière (tableau adj[id][4]), sans doublon.
; Grille dépliée une seule fois depuis un coin (degré 2, plus petit ID) :
;   rangée 0 le long du bord (voisin de degré < 4 qui n'est pas le précédent),
;   puis case (r,j) = l'unique voisin de (r-1,j) qui n'est ni (r-2,j) ni (r-1,j±1).
; Partie 1 : case (k/2, k/2). Partie 2 : x = colonne, y = rangée ; les 8 matrices orthogonales,
; translation fixée par la lumière 1, contrôle par 2 et 3 ; une seule réponse doit rester.
; Limites : fichier ≤ 1 Mio, ID < 65 536, côté k ≤ 256.
; Usage : ./solve <fichier> [ex]  →  partie 1 puis « x,y ». Un 2e argument = paramètres de l'exemple.

%define SYS_READ  0
%define SYS_WRITE 1
%define SYS_OPEN  2
%define SYS_CLOSE 3
%define SYS_EXIT  60
%define BUFSZ     (1 << 20)
%define MAXID     65536

section .data
; matrices (a, b, c, d) : (x, y) → (a·x + b·y, c·x + d·y)
mats:   dd 1,0,0,1,  0,-1,1,0,  -1,0,0,-1,  0,1,-1,0
        dd 1,0,0,-1, -1,0,0,1,  0,1,1,0,    0,-1,-1,0
; cibles : x1,y1, x2,y2, x3,y3, lumière cherchée
tour:   dd 47,30, 29,59, 56,35, 2026
exem:   dd 11,20, 10,22, 12,20, 7

section .bss
buf:    resb BUFSZ + 16
adj:    resd MAXID * 4
deg:    resb MAXID
pres:   resb MAXID
grid:   resd MAXID
px:     resd MAXID
py:     resd MAXID
nodes:  resd 1
kk:     resd 1
tbl:    resq 1                          ; adresse de la table de cibles choisie
found:  resd 1
sx:     resd 1
sy:     resd 1
p1:     resd 1
outb:   resb 64

section .text
global _start

_start:
    lea     rax, [rel tour]
    cmp     qword [rsp], 2              ; argc > 2 → exemple
    jle     .notex
    lea     rax, [rel exem]
.notex:
    mov     [tbl], rax
    mov     rdi, [rsp+16]               ; argv[1]
    test    rdi, rdi
    jz      fail
    mov     eax, SYS_OPEN
    xor     esi, esi
    syscall
    test    rax, rax
    js      fail
    mov     r12, rax
    xor     r13, r13
.read:
    mov     eax, SYS_READ
    mov     rdi, r12
    lea     rsi, [buf + r13]
    mov     rdx, BUFSZ
    sub     rdx, r13
    jz      fail                        ; fichier trop gros
    syscall
    test    rax, rax
    js      fail
    jz      .readdone
    add     r13, rax
    jmp     .read
.readdone:
    mov     byte [buf + r13], 0
    mov     eax, SYS_CLOSE
    mov     rdi, r12
    syscall

; ---- lecture des lignes
    lea     rsi, [buf]
.pl:
    movzx   eax, byte [rsi]
    test    al, al
    jz      .pdone
    sub     eax, '0'
    cmp     eax, 9
    jbe     .num
    inc     rsi
    jmp     .pl
.num:
    call    readnum
    mov     r8d, eax                    ; a
    mov     edi, eax
    call    touch
    cmp     byte [rsi], '-'
    jne     fail
    inc     rsi
.nb:
    call    readnum
    mov     r9d, eax                    ; b
    mov     edi, eax
    call    touch
    call    addedge
    cmp     byte [rsi], ','
    jne     .pl
    inc     rsi
    jmp     .nb
.pdone:

; ---- côté k
    xor     ecx, ecx
.ks:
    lea     eax, [rcx + 1]
    imul    eax, eax
    cmp     eax, [nodes]
    ja      .kd
    inc     ecx
    jmp     .ks
.kd:
    mov     eax, ecx
    imul    eax, eax
    cmp     eax, [nodes]
    jne     fail
    cmp     ecx, 3
    jb      fail
    cmp     ecx, 256
    ja      fail
    test    ecx, 1                      ; côté pair : pas de centre exact
    jz      fail
    mov     [kk], ecx
    mov     r12d, ecx                   ; r12 = k

; ---- coin : plus petit ID de degré 2
    mov     edi, 1
.cs:
    cmp     edi, MAXID
    jae     fail
    cmp     byte [pres + rdi], 0
    je      .cn
    cmp     byte [deg + rdi], 2
    je      .cf
.cn:
    inc     edi
    jmp     .cs
.cf:
    mov     [grid], edi
    mov     eax, edi
    shl     rax, 4
    mov     eax, [adj + rax]
    mov     [grid + 4], eax

; ---- rangée 0 le long du bord
    mov     r14d, 2                     ; j
.r0:
    cmp     r14d, r12d
    jae     .r0d
    mov     r8d, [grid + r14*4 - 8]     ; précédent
    mov     r9d, [grid + r14*4 - 4]     ; courant
    mov     rax, r9
    shl     rax, 4
    lea     r10, [adj + rax]            ; voisins du courant
    movzx   r11d, byte [deg + r9]
    xor     ecx, ecx                    ; t
    xor     edx, edx                    ; nombre de candidats
.r0t:
    cmp     ecx, r11d
    jae     .r0e
    mov     eax, [r10 + rcx*4]
    inc     ecx
    cmp     eax, r8d
    je      .r0t
    cmp     byte [deg + rax], 4
    jae     .r0t
    mov     ebx, eax
    inc     edx
    jmp     .r0t
.r0e:
    cmp     edx, 1
    jne     fail
    mov     [grid + r14*4], ebx
    inc     r14d
    jmp     .r0
.r0d:

; ---- rangées 1 à k-1 : idx = r·k + j parcourt k .. k²-1
    mov     r15d, r12d                  ; idx
    xor     r14d, r14d                  ; j
    mov     r13d, r12d
    imul    r13d, r12d                  ; k²
.rr:
    cmp     r15d, r13d
    jae     .rrd
    mov     eax, r15d
    sub     eax, r12d                   ; idx du dessus
    mov     r9d, [grid + rax*4]         ; haut
    mov     r8d, -1                     ; b1 = (r-1, j-1)
    test    r14d, r14d
    jz      .nb1
    mov     r8d, [grid + rax*4 - 4]
.nb1:
    mov     r10d, -1                    ; b2 = (r-1, j+1)
    lea     ecx, [r14 + 1]
    cmp     ecx, r12d
    jae     .nb2
    mov     r10d, [grid + rax*4 + 4]
.nb2:
    mov     r11d, -1                    ; b3 = (r-2, j)
    cmp     eax, r12d
    jb      .nb3
    mov     ecx, eax
    sub     ecx, r12d
    mov     r11d, [grid + rcx*4]
.nb3:
    mov     rax, r9
    shl     rax, 4
    lea     rsi, [adj + rax]
    movzx   edi, byte [deg + r9]
    xor     ecx, ecx
    xor     edx, edx
.rt:
    cmp     ecx, edi
    jae     .re
    mov     eax, [rsi + rcx*4]
    inc     ecx
    cmp     eax, r8d
    je      .rt
    cmp     eax, r10d
    je      .rt
    cmp     eax, r11d
    je      .rt
    mov     ebx, eax
    inc     edx
    jmp     .rt
.re:
    cmp     edx, 1
    jne     fail
    mov     [grid + r15*4], ebx
    inc     r15d
    inc     r14d
    cmp     r14d, r12d
    jb      .rr
    xor     r14d, r14d
    jmp     .rr
.rrd:

; ---- partie 1 : case (k/2, k/2)
    mov     eax, r12d
    shr     eax, 1
    mov     ecx, eax
    imul    eax, r12d
    add     eax, ecx
    mov     eax, [grid + rax*4]
    mov     [p1], eax

; ---- coordonnées : px[u] = colonne, py[u] = rangée
    xor     r15d, r15d                  ; idx
    xor     r14d, r14d                  ; j
    xor     ecx, ecx                    ; r
.pp:
    cmp     r15d, r13d
    jae     .ppd
    mov     eax, [grid + r15*4]
    mov     [px + rax*4], r14d
    mov     [py + rax*4], ecx
    inc     r15d
    inc     r14d
    cmp     r14d, r12d
    jb      .pp
    xor     r14d, r14d
    inc     ecx
    jmp     .pp
.ppd:

; ---- partie 2
    mov     rbx, [tbl]
    cmp     byte [pres + 1], 0
    je      fail
    cmp     byte [pres + 2], 0
    je      fail
    cmp     byte [pres + 3], 0
    je      fail
    mov     eax, [rbx + 24]             ; lumière cherchée
    cmp     eax, MAXID
    jae     fail
    cmp     byte [pres + rax], 0
    je      fail
    mov     dword [found], 0
    xor     r15d, r15d                  ; m
.mloop:
    cmp     r15d, 8
    jae     .mdone
    mov     eax, r15d
    shl     eax, 4
    lea     rsi, [rel mats]
    add     rsi, rax
    ; tx = x1 - (a·px1 + b·py1), ty = y1 - (c·px1 + d·py1)
    mov     edi, 1
    call    apply                       ; r8d = a·px + b·py, r9d = c·px + d·py
    mov     r10d, [rbx]
    sub     r10d, r8d                   ; tx
    mov     r11d, [rbx + 4]
    sub     r11d, r9d                   ; ty
    mov     edi, 2
    call    apply
    add     r8d, r10d
    add     r9d, r11d
    cmp     r8d, [rbx + 8]
    jne     .mnext
    cmp     r9d, [rbx + 12]
    jne     .mnext
    mov     edi, 3
    call    apply
    add     r8d, r10d
    add     r9d, r11d
    cmp     r8d, [rbx + 16]
    jne     .mnext
    cmp     r9d, [rbx + 20]
    jne     .mnext
    mov     edi, [rbx + 24]
    call    apply
    add     r8d, r10d
    add     r9d, r11d
    cmp     dword [found], 0
    je      .mstore
    cmp     r8d, [sx]                   ; deux orientations, deux réponses : refus
    jne     fail
    cmp     r9d, [sy]
    jne     fail
.mstore:
    mov     [sx], r8d
    mov     [sy], r9d
    mov     dword [found], 1
.mnext:
    inc     r15d
    jmp     .mloop
.mdone:
    cmp     dword [found], 0
    je      fail

; ---- sortie
    lea     rdi, [outb]
    mov     eax, [p1]
    call    putint
    mov     byte [rdi], 10
    inc     rdi
    movsxd  rax, dword [sx]
    call    putint
    mov     byte [rdi], ','
    inc     rdi
    movsxd  rax, dword [sy]
    call    putint
    mov     byte [rdi], 10
    inc     rdi
    lea     rsi, [outb]
    mov     rdx, rdi
    sub     rdx, rsi
    mov     eax, SYS_WRITE
    mov     edi, 1
    syscall
    mov     eax, SYS_EXIT
    xor     edi, edi
    syscall

fail:
    mov     eax, SYS_EXIT
    mov     edi, 1
    syscall

; ---- readnum : lit des chiffres à [rsi] → eax, rsi avance
readnum:
    xor     eax, eax
.l:
    movzx   ecx, byte [rsi]
    sub     ecx, '0'
    cmp     ecx, 9
    ja      .d
    imul    eax, eax, 10
    add     eax, ecx
    cmp     eax, MAXID
    jae     fail
    inc     rsi
    jmp     .l
.d:
    ret

; ---- touch(edi) : marque la lumière présente (et compte les lumières)
touch:
    test    edi, edi
    jz      fail
    cmp     byte [pres + rdi], 0
    jne     .t
    mov     byte [pres + rdi], 1
    inc     dword [nodes]
.t:
    ret

; ---- addedge(r8d = a, r9d = b) : arête a–b si elle n'y est pas déjà
addedge:
    mov     rax, r8
    shl     rax, 4
    lea     r10, [adj + rax]
    movzx   ecx, byte [deg + r8]
    xor     edx, edx
.d:
    cmp     edx, ecx
    jae     .new
    cmp     [r10 + rdx*4], r9d
    je      .ret
    inc     edx
    jmp     .d
.new:
    cmp     ecx, 4
    jae     fail
    movzx   edx, byte [deg + r9]
    cmp     edx, 4
    jae     fail
    mov     [r10 + rcx*4], r9d
    inc     byte [deg + r8]
    mov     rax, r9
    shl     rax, 4
    mov     [adj + rax + rdx*4], r8d
    inc     byte [deg + r9]
.ret:
    ret

; ---- apply(rsi = matrice, edi = lumière) → r8d = a·x + b·y, r9d = c·x + d·y
apply:
    mov     ecx, [px + rdi*4]
    mov     edx, [py + rdi*4]
    mov     r8d, [rsi]
    imul    r8d, ecx
    mov     eax, [rsi + 4]
    imul    eax, edx
    add     r8d, eax
    mov     r9d, [rsi + 8]
    imul    r9d, ecx
    mov     eax, [rsi + 12]
    imul    eax, edx
    add     r9d, eax
    ret

; ---- putint(rax signé) : écrit le nombre en décimal à [rdi], rdi avance
putint:
    test    rax, rax
    jns     .pos
    mov     byte [rdi], '-'
    inc     rdi
    neg     rax
.pos:
    lea     r8, [outb + 63]
    mov     r9, r8
    mov     ecx, 10
.dg:
    xor     edx, edx
    div     rcx
    add     dl, '0'
    dec     r8
    mov     [r8], dl
    test    rax, rax
    jnz     .dg
.cp:
    cmp     r8, r9
    jae     .ok
    mov     al, [r8]
    mov     [rdi], al
    inc     rdi
    inc     r8
    jmp     .cp
.ok:
    ret
