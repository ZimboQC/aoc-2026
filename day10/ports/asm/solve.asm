; Jour 10 — Icy Expanse, port assembleur x86-64 (NASM, Linux, aucun libc).
; Même algorithme que best.py (sans le dédoublonnage des robots) :
;   P1 : distances BFS robot → abris, affectation de coût minimal par masques (popcnt).
;   P2 : A* sur l'état joint (base mixte dans un registre 64 bits), h = max(distances seules,
;        tables de paires exactes quand |Ca|×|Cb| ≤ 1000, itération de valeur), file par seaux
;        de f (piles chaînées), table de hachage ouverte (multiplicatif de Fibonacci).
; Limites (tableaux statiques en .bss) : fichier ≤ 1 Mio, région ≤ 65 536 cases et ≤ 1024 lignes,
; ≤ 16 robots par région, ≤ 4096 cases par compartiment, ≤ 20 abris par région,
; ≤ 2^21 entrées de file et 2^20 états par région, f < 16 384.
; Usage : ./solve input.txt  → deux lignes : partie 1, partie 2.
bits 64
default rel

%define MAXROB 16
%define MAXCELL 4096
%define PAIRMAX 1000
%define HBITS 20
%define HCAP (1<<HBITS)
%define NB 16384
%define NODES (1<<21)
%define BUFSZ (1<<20)

section .data
defname db "input.txt", 0
errmsg  db "erreur (fichier ou débordement)", 10
errlen  equ $ - errmsg
INFQ    dq 0x1000000000000000

section .bss
buf     resb BUFSZ
filelen resq 1
prod1   resq 1
prod2   resq 1
tA      resq 1
tB      resq 1
grid    resb 65536
cmap    resd 65536
sid     resd 65536
lstart  resd 1024
llen    resd 1024
Hh      resd 1
Ww      resd 1
HW      resd 1
nrob    resd 1
npair   resd 1
nnodes  resd 1
szs     resd MAXROB
Tt      resd MAXROB*4*MAXCELL        ; T[r][d][k] = Tt[((r*4+d)<<12) + k]
cellabs resd MAXROB*MAXCELL
isg     resb MAXROB*MAXCELL
dsh     resd MAXROB*MAXCELL
tmpd    resd MAXCELL
queue   resd MAXCELL
srcbuf  resd MAXCELL
cost    resq MAXROB*32
dp      resq 1<<20
pa      resd 128
pb      resd 128
ptab    resd 128*PAIRMAX
mult    resq MAXROB
pos     resd MAXROB
npos    resd MAXROB
hkey    resq HCAP
hval    resd HCAP
head    resd NB
nst     resq NODES
ng      resd NODES
nnext   resd NODES
outbuf  resb 32

section .text
global _start

_start:
    mov rdi, [rsp]                  ; argc
    lea rsi, [defname]
    cmp rdi, 2
    jb .noarg
    mov rsi, [rsp+16]               ; argv[1]
.noarg:
    mov rdi, rsi
    mov eax, 2                      ; open(path, O_RDONLY)
    xor esi, esi
    xor edx, edx
    syscall
    test rax, rax
    js fail
    mov r12, rax
    xor r13, r13
.rd:
    mov rdx, BUFSZ-1
    sub rdx, r13
    jz .rdone
    xor eax, eax                    ; read
    mov rdi, r12
    lea rsi, [buf]
    add rsi, r13
    syscall
    test rax, rax
    jle .rdone
    add r13, rax
    jmp .rd
.rdone:
    mov [filelen], r13
    mov eax, 3                      ; close
    mov rdi, r12
    syscall
    mov qword [prod1], 1
    mov qword [prod2], 1
    xor r14, r14                    ; p = position dans le fichier
.region:
.skip:
    cmp r14, [filelen]
    jae .done
    cmp byte [buf + r14], 10
    jne .startreg
    inc r14
    jmp .skip
.startreg:
    xor r15d, r15d                  ; H
    xor ebx, ebx                    ; W
.line:
    cmp r14, [filelen]
    jae .endreg
    cmp byte [buf + r14], 10
    je .endreg
    mov [lstart + r15*4], r14d
    mov rcx, r14
.scan:
    cmp rcx, [filelen]
    jae .eol
    cmp byte [buf + rcx], 10
    je .eol
    inc rcx
    jmp .scan
.eol:
    mov rdx, rcx
    sub rdx, r14
    mov [llen + r15*4], edx
    cmp edx, ebx
    jbe .nw
    mov ebx, edx
.nw:
    inc r15d
    mov r14, rcx
    cmp r14, [filelen]
    jae .endreg
    inc r14
    jmp .line
.endreg:
    mov [Hh], r15d
    mov [Ww], ebx
    mov eax, r15d
    imul eax, ebx
    mov [HW], eax
    xor r8d, r8d                    ; ligne
.fr:
    cmp r8d, r15d
    jae .fdone
    xor r9d, r9d                    ; colonne
.fc:
    cmp r9d, ebx
    jae .fnext
    mov al, '#'
    cmp r9d, [llen + r8*4]
    jae .put
    mov ecx, [lstart + r8*4]
    add ecx, r9d
    mov al, [buf + rcx]
.put:
    mov edx, r8d
    imul edx, ebx
    add edx, r9d
    mov [grid + rdx], al
    inc r9d
    jmp .fc
.fnext:
    inc r8d
    jmp .fr
.fdone:
    call build
    call part1
    imul rax, [prod1]
    mov [prod1], rax
    call part2
    imul rax, [prod2]
    mov [prod2], rax
    jmp .region
.done:
    mov rax, [prod1]
    call printnum
    mov rax, [prod2]
    call printnum
    mov eax, 60
    xor edi, edi
    syscall

fail:
    mov eax, 1
    mov edi, 2
    lea rsi, [errmsg]
    mov edx, errlen
    syscall
    mov eax, 60
    mov edi, 1
    syscall

; rax → décimal + saut de ligne sur stdout
printnum:
    lea rdi, [outbuf+31]
    mov byte [rdi], 10
    mov rcx, 10
.l:
    xor edx, edx
    div rcx
    add dl, '0'
    dec rdi
    mov [rdi], dl
    test rax, rax
    jnz .l
    lea rdx, [outbuf+32]
    sub rdx, rdi
    mov rsi, rdi
    mov edi, 1
    mov eax, 1
    syscall
    ret

; voisin : esi = case (indice grille), edx = direction (0 haut, 1 bas, 2 gauche, 3 droite)
; → eax = case voisine, ou -1 (bord ou #). Détruit r8, r9.
nbr:
    push rdx
    mov eax, esi
    xor edx, edx
    div dword [Ww]
    mov r8d, eax                    ; ligne
    mov r9d, edx                    ; colonne
    pop rdx
    cmp edx, 0
    je .up
    cmp edx, 1
    je .down
    cmp edx, 2
    je .left
    mov eax, [Ww]
    dec eax
    cmp r9d, eax
    jae .no
    lea eax, [esi+1]
    jmp .chk
.up:
    test r8d, r8d
    jz .no
    mov eax, esi
    sub eax, [Ww]
    jmp .chk
.down:
    mov eax, [Hh]
    dec eax
    cmp r8d, eax
    jae .no
    mov eax, esi
    add eax, [Ww]
    jmp .chk
.left:
    test r9d, r9d
    jz .no
    lea eax, [esi-1]
.chk:
    cmp byte [grid + rax], '#'
    je .no
    ret
.no:
    mov eax, -1
    ret

; construit les robots de la région : compartiment, T, isg
build:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov dword [nrob], 0
    mov ecx, [HW]
    lea rdi, [cmap]
    mov eax, -1
    rep stosd
    xor r12d, r12d                  ; p
.bp:
    cmp r12d, [HW]
    jae .bend
    cmp byte [grid + r12], '@'
    jne .bnext
    mov r13d, [nrob]                ; r
    inc dword [nrob]
    mov eax, r13d
    shl eax, 14
    lea rbx, [cellabs]
    add rbx, rax                    ; &cellabs[r][0]
    mov [rbx], r12d
    mov dword [cmap + r12*4], 0
    mov r14d, 1                     ; n
    xor r15d, r15d                  ; k
.bfl:
    cmp r15d, r14d
    jae .bfdone
    mov esi, [rbx + r15*4]
    xor ebp, ebp
.bfd:
    mov edx, ebp
    call nbr
    cmp eax, -1
    je .bfdn
    cmp dword [cmap + rax*4], 0
    jge .bfdn
    mov [cmap + rax*4], r14d
    mov [rbx + r14*4], eax
    inc r14d
.bfdn:
    inc ebp
    cmp ebp, 4
    jb .bfd
    inc r15d
    jmp .bfl
.bfdone:
    mov [szs + r13*4], r14d
    xor r15d, r15d
.bt:
    cmp r15d, r14d
    jae .bnext
    mov esi, [rbx + r15*4]
    mov eax, r13d
    shl eax, 12
    add eax, r15d
    xor ecx, ecx
    cmp byte [grid + rsi], 'S'
    sete cl
    mov [isg + rax], cl
    xor ebp, ebp
.btd:
    mov edx, ebp
    call nbr
    cmp eax, -1
    je .self
    mov eax, [cmap + rax*4]
    jmp .st
.self:
    mov eax, r15d
.st:
    mov ecx, r13d
    shl ecx, 2
    add ecx, ebp
    shl ecx, 12
    add ecx, r15d
    mov [Tt + rcx*4], eax
    inc ebp
    cmp ebp, 4
    jb .btd
    inc r15d
    jmp .bt
.bnext:
    inc r12d
    jmp .bp
.bend:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret

; bfs : edi = robot, rsi = sources (dwords), edx = nombre, rcx = D (dwords) ; D = distance aux sources
bfs:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov r12d, edi
    mov r13, rcx
    mov r8d, [szs + r12*4]
    xor r9d, r9d
.i:
    cmp r9d, r8d
    jae .idone
    mov dword [r13 + r9*4], -1
    inc r9d
    jmp .i
.idone:
    xor r14d, r14d                  ; fin de file
    xor r9d, r9d
.s:
    cmp r9d, edx
    jae .sdone
    mov eax, [rsi + r9*4]
    mov dword [r13 + rax*4], 0
    mov [queue + r14*4], eax
    inc r14d
    inc r9d
    jmp .s
.sdone:
    xor r15d, r15d                  ; tête de file
    mov rbx, r12
    shl rbx, 16
    lea rax, [Tt]
    add rbx, rax                    ; &T[r][0][0]
.q:
    cmp r15d, r14d
    jae .qdone
    mov eax, [queue + r15*4]
    inc r15d
    mov ebp, [r13 + rax*4]
    inc ebp
    xor edx, edx
.qd:
    mov rcx, rdx
    shl rcx, 14
    add rcx, rbx
    mov ecx, [rcx + rax*4]
    cmp dword [r13 + rcx*4], 0
    jge .qn
    mov [r13 + rcx*4], ebp
    mov [queue + r14*4], ecx
    inc r14d
.qn:
    inc edx
    cmp edx, 4
    jb .qd
    jmp .q
.qdone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret

; partie 1 d'une région → rax
part1:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    xor ecx, ecx
    xor r12d, r12d                  ; ns = nombre d'abris
.sp:
    cmp ecx, [HW]
    jae .spd
    cmp byte [grid + rcx], 'S'
    jne .spn
    mov [sid + rcx*4], r12d
    inc r12d
.spn:
    inc ecx
    jmp .sp
.spd:
    xor r13d, r13d                  ; r
.cr:
    cmp r13d, [nrob]
    jae .crd
    mov dword [srcbuf], 0
    mov edi, r13d
    lea rsi, [srcbuf]
    mov edx, 1
    lea rcx, [tmpd]
    call bfs
    mov eax, r13d
    shl eax, 5
    lea rbx, [cost + rax*8]         ; ligne r de cost
    xor ecx, ecx
.cj:
    cmp ecx, r12d
    jae .cjd
    mov qword [rbx + rcx*8], -1
    inc ecx
    jmp .cj
.cjd:
    xor r14d, r14d                  ; k
    mov r15d, r13d
    shl r15d, 12
.ck:
    cmp r14d, [szs + r13*4]
    jae .ckd
    lea eax, [r15d + r14d]
    cmp byte [isg + rax], 0
    je .ckn
    mov eax, [cellabs + rax*4]
    mov eax, [sid + rax*4]
    movsxd rdx, dword [tmpd + r14*4]
    mov [rbx + rax*8], rdx
.ckn:
    inc r14d
    jmp .ck
.ckd:
    inc r13d
    jmp .cr
.crd:
    mov ecx, r12d
    mov r13d, 1
    shl r13d, cl                    ; 2^ns
    mov rax, [INFQ]
    lea rdi, [dp]
    mov ecx, r13d
    rep stosq
    mov qword [dp], 0
    mov r15, [INFQ]                 ; meilleur
    xor r14d, r14d                  ; masque
.dm:
    cmp r14d, r13d
    jae .dmd
    mov rbx, [dp + r14*8]
    cmp rbx, [INFQ]
    je .dmn
    popcnt eax, r14d
    cmp eax, [nrob]
    jne .dtry
    cmp rbx, r15
    jge .dmn
    mov r15, rbx
    jmp .dmn
.dtry:
    shl eax, 5
    lea rbp, [cost + rax*8]
    xor ecx, ecx
.dj:
    cmp ecx, r12d
    jae .dmn
    bt r14d, ecx
    jc .djn
    mov rdx, [rbp + rcx*8]
    test rdx, rdx
    js .djn
    add rdx, rbx
    mov eax, 1
    shl eax, cl
    or eax, r14d
    cmp rdx, [dp + rax*8]
    jge .djn
    mov [dp + rax*8], rdx
.djn:
    inc ecx
    jmp .dj
.dmn:
    inc r14d
    jmp .dm
.dmd:
    mov rax, r15
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret

; heuristique : rsi = positions (dwords) → eax. Détruit rcx, rdx, r8–r10.
heur:
    xor eax, eax
    xor ecx, ecx
.s:
    cmp ecx, [nrob]
    jae .sd
    mov edx, ecx
    shl edx, 12
    add edx, [rsi + rcx*4]
    mov edx, [dsh + rdx*4]
    cmp edx, eax
    jle .sn
    mov eax, edx
.sn:
    inc ecx
    jmp .s
.sd:
    xor ecx, ecx
.p:
    cmp ecx, [npair]
    jae .pd
    mov r8d, [pa + rcx*4]
    mov r9d, [pb + rcx*4]
    mov edx, [rsi + r8*4]
    imul edx, [szs + r9*4]
    add edx, [rsi + r9*4]
    imul r10d, ecx, PAIRMAX
    add edx, r10d
    mov edx, [ptab + rdx*4]
    cmp edx, eax
    jle .pn
    mov eax, edx
.pn:
    inc ecx
    jmp .p
.pd:
    ret

; hget : rdi = état → eax = g connu (2^30 si absent). Détruit rcx, rdx.
hget:
    mov rax, 0x9E3779B97F4A7C15
    imul rax, rdi
    shr rax, 64-HBITS
    lea rdx, [rdi+1]
.l:
    mov rcx, [hkey + rax*8]
    test rcx, rcx
    jz .miss
    cmp rcx, rdx
    je .hit
    inc eax
    and eax, HCAP-1
    jmp .l
.hit:
    mov eax, [hval + rax*4]
    ret
.miss:
    mov eax, 1<<30
    ret

; hput : rdi = état, esi = g. Détruit rax, rcx, rdx.
hput:
    mov rax, 0x9E3779B97F4A7C15
    imul rax, rdi
    shr rax, 64-HBITS
    lea rdx, [rdi+1]
.l:
    mov rcx, [hkey + rax*8]
    test rcx, rcx
    jz .put
    cmp rcx, rdx
    je .put
    inc eax
    and eax, HCAP-1
    jmp .l
.put:
    mov [hkey + rax*8], rdx
    mov [hval + rax*4], esi
    ret

; pushq : edi = f, rsi = état, edx = g. Détruit rax, rcx.
pushq:
    cmp edi, NB
    jae .impasse                    ; h infinie (impasse d'une abstraction de paire) : abandonné
    mov eax, [nnodes]
    cmp eax, NODES
    jae fail
    mov [nst + rax*8], rsi
    mov [ng + rax*4], edx
    mov ecx, [head + rdi*4]
    mov [nnext + rax*4], ecx
    mov [head + rdi*4], eax
    inc dword [nnodes]
.impasse:
    ret

; partie 2 d'une région → rax
part2:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    ; distances seules : BFS depuis les abris de chaque compartiment
    xor r12d, r12d
.ds:
    cmp r12d, [nrob]
    jae .dsd
    xor edx, edx
    xor ecx, ecx
    mov r8d, r12d
    shl r8d, 12
.dk:
    cmp ecx, [szs + r12*4]
    jae .dkd
    lea eax, [r8d + ecx]
    cmp byte [isg + rax], 0
    je .dkn
    mov [srcbuf + rdx*4], ecx
    inc edx
.dkn:
    inc ecx
    jmp .dk
.dkd:
    mov edi, r12d
    lea rsi, [srcbuf]
    mov eax, r12d
    shl eax, 14
    lea rcx, [dsh]
    add rcx, rax
    call bfs
    inc r12d
    jmp .ds
.dsd:
    ; tables de paires (itération de valeur)
    mov dword [npair], 0
    xor r12d, r12d                  ; a
.pa:
    cmp r12d, [nrob]
    jae .pad
    lea r13d, [r12d+1]              ; b
.pb:
    cmp r13d, [nrob]
    jae .pan
    mov r14d, [szs + r12*4]         ; na
    mov r15d, [szs + r13*4]         ; nb
    mov eax, r14d
    imul eax, r15d
    cmp eax, PAIRMAX
    ja .pbn
    mov ebp, eax                    ; na*nb
    mov ecx, [npair]
    mov [pa + rcx*4], r12d
    mov [pb + rcx*4], r13d
    imul eax, ecx, PAIRMAX*4
    lea rbx, [ptab]
    add rbx, rax                    ; D
    inc dword [npair]
    xor ecx, ecx
.pi:
    cmp ecx, ebp
    jae .pid
    mov eax, ecx
    xor edx, edx
    div r15d
    mov r8d, r12d
    shl r8d, 12
    add r8d, eax
    mov r9d, r13d
    shl r9d, 12
    add r9d, edx
    mov dword [rbx + rcx*4], 1<<29
    cmp byte [isg + r8], 0
    je .pin
    cmp byte [isg + r9], 0
    je .pin
    mov dword [rbx + rcx*4], 0
.pin:
    inc ecx
    jmp .pi
.pid:
    lea rdi, [Tt]
    mov rax, r12
    shl rax, 16
    add rax, rdi
    mov [tA], rax
    mov rax, r13
    shl rax, 16
    add rax, rdi
    mov [tB], rax
.pv:
    xor r10d, r10d                  ; changé ?
    xor ecx, ecx
.px:
    cmp ecx, ebp
    jae .pxd
    mov r11d, [rbx + rcx*4]
    test r11d, r11d
    jz .pxn
    mov eax, ecx
    xor edx, edx
    div r15d
    mov r8d, eax
    mov r9d, edx
    mov esi, 1<<29
    xor edi, edi
.pd:
    mov rax, rdi
    shl rax, 14
    add rax, [tA]
    mov eax, [rax + r8*4]
    imul eax, r15d
    mov rdx, rdi
    shl rdx, 14
    add rdx, [tB]
    add eax, [rdx + r9*4]
    mov eax, [rbx + rax*4]
    cmp eax, esi
    jge .pdn
    mov esi, eax
.pdn:
    inc edi
    cmp edi, 4
    jb .pd
    inc esi
    cmp esi, r11d
    jge .pxn
    mov [rbx + rcx*4], esi
    mov r10d, 1
.pxn:
    inc ecx
    jmp .px
.pxd:
    test r10d, r10d
    jnz .pv
.pbn:
    inc r13d
    jmp .pb
.pan:
    inc r12d
    jmp .pa
.pad:
    ; multiplicateurs de la base mixte
    mov qword [mult], 1
    mov ecx, 1
.mu:
    cmp ecx, [nrob]
    jae .mud
    mov rax, [mult + rcx*8 - 8]
    mov edx, [szs + rcx*4 - 4]
    imul rax, rdx
    mov [mult + rcx*8], rax
    inc ecx
    jmp .mu
.mud:
    lea rdi, [hkey]
    xor eax, eax
    mov ecx, HCAP
    rep stosq
    lea rdi, [head]
    mov eax, -1
    mov ecx, NB
    rep stosd
    mov dword [nnodes], 0
    xor ecx, ecx
.z:
    cmp ecx, MAXROB
    jae .zd
    mov dword [pos + rcx*4], 0
    inc ecx
    jmp .z
.zd:
    lea rsi, [pos]
    call heur
    mov r12d, eax                   ; f courant
    xor edi, edi
    xor esi, esi
    call hput
    mov edi, r12d
    xor esi, esi
    xor edx, edx
    call pushq
.main:
    mov eax, [head + r12*4]
    cmp eax, -1
    jne .pop
    inc r12d
    cmp r12d, NB
    jb .main
    mov rax, -1
    jmp .ret
.pop:
    mov ecx, [nnext + rax*4]
    mov [head + r12*4], ecx
    mov r13, [nst + rax*8]          ; état
    mov r14d, [ng + rax*4]          ; g
    mov rdi, r13
    call hget
    cmp eax, r14d
    jne .main
    cmp r14d, r12d
    jne .expand
    mov eax, r14d                   ; h = 0 : tous à l'abri
    jmp .ret
.expand:
    mov rax, r13
    xor ecx, ecx
.dec:
    cmp ecx, [nrob]
    jae .decd
    mov r8d, [szs + rcx*4]
    xor edx, edx
    div r8
    mov [pos + rcx*4], edx
    inc ecx
    jmp .dec
.decd:
    xor r15d, r15d                  ; direction
.dir:
    xor ebx, ebx                    ; nouvel état
    xor ecx, ecx
.di:
    cmp ecx, [nrob]
    jae .did
    mov eax, ecx
    shl eax, 2
    add eax, r15d
    shl eax, 12
    add eax, [pos + rcx*4]
    mov eax, [Tt + rax*4]
    mov [npos + rcx*4], eax
    imul rax, [mult + rcx*8]
    add rbx, rax
    inc ecx
    jmp .di
.did:
    mov rdi, rbx
    call hget
    lea ebp, [r14d + 1]
    cmp ebp, eax
    jge .dirn
    mov rdi, rbx
    mov esi, ebp
    call hput
    lea rsi, [npos]
    call heur
    lea edi, [rax + rbp]
    mov rsi, rbx
    mov edx, ebp
    call pushq
.dirn:
    inc r15d
    cmp r15d, 4
    jb .dir
    jmp .main
.ret:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
