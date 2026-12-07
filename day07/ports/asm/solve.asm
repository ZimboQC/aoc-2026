; AoC 2026 jour 7 — Lava Flows (lieux nommés, pelle puis X), en assembleur x86-64 (NASM, Linux).
; Aucun libc : uniquement des appels système (open, read, close, write, exit).
; Même algorithme que best.py :
;   1. « at » et « from » sont des différences N − S = (dx,dy) : union-find pondéré
;      (lieu = racine + décalage), l'origine (id 0) reste toujours racine ;
;   2. « between » : 2N − A − B = 0 réécrit sur les racines, Gauss–Jordan modulo
;      P = 999 999 937 (produits < 2^60), deux seconds membres (x et y) ;
;   3. un lieu est déterminé si sa racine est l'origine, ou un pivot dont la ligne réduite
;      ne touche aucune variable libre ; sinon « ? ».
; Noms : lettres A–Z (≤ 6), clé = base 27, table de hachage à adressage ouvert.
; Limites : fichier ≤ 1 Mio, 8 191 noms, 1 024 « between », 1 022 classes.
; Usage : ./solve <fichier>  →  « x,y » (SHOVEL) puis « x,y » (X).

%define SYS_READ  0
%define SYS_WRITE 1
%define SYS_OPEN  2
%define SYS_CLOSE 3
%define SYS_EXIT  60
%define BUFSZ     (1 << 20)
%define MAXN      8192
%define HS        16384
%define MAXB      1024
%define MATSZ     (1024 * 1026)
%define P         999999937

section .data
s_shovel: db "SHOVEL", 0
s_x:      db "X", 0

section .bss
buf:    resb BUFSZ + 16
hkey:   resq HS
hid:    resd HS
par:    resd MAXN
ox:     resq MAXN
oy:     resq MAXN
col:    resd MAXN
bt:     resd MAXB * 3
mat:    resq MATSZ
pivrow: resd 1024
nn:     resd 1
nb:     resd 1
ncol:   resd 1
ww:     resq 1                          ; largeur d'une ligne en octets (8 · (ncol + 2))
cx_:    resq 1
cy_:    resq 1
outb:   resb 64

section .text
global _start

_start:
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
    jz      fail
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

    mov     dword [par], 0              ; id 0 = origine
    mov     dword [nn], 1
    lea     rsi, [rel buf]
; ---------- lecture ----------
.line:
    mov     al, [rsi]
    test    al, al
    jz      .parsed
    cmp     al, 'A'
    jb      .skip1
    cmp     al, 'Z'
    ja      .skip1
    mov     edx, 1
    call    name_id
    mov     r12d, eax                   ; N
    add     rsi, 4                      ; " is "
    mov     al, [rsi]
    cmp     al, 'a'
    je      .at
    cmp     al, 'b'
    je      .between
    call    readnum                     ; « dx,dy from S »
    mov     r13, rax
    inc     rsi
    call    readnum
    mov     r14, rax
    add     rsi, 6                      ; " from "
    mov     edx, 1
    call    name_id
    mov     edi, r12d
    jmp     .from
.at:
    add     rsi, 3
    call    readnum
    mov     r13, rax
    inc     rsi
    call    readnum
    mov     r14, rax
    xor     eax, eax                    ; source = origine
.from:
    push    rsi
    mov     edi, r12d
    mov     esi, eax
    mov     rdx, r13
    mov     rcx, r14
    call    unite
    pop     rsi
    jmp     .eol
.between:
    add     rsi, 8
    mov     edx, 1
    call    name_id
    mov     r13d, eax                   ; A
    add     rsi, 5                      ; " and "
    mov     edx, 1
    call    name_id                     ; B dans eax
    mov     ecx, [nb]
    cmp     ecx, MAXB
    jae     fail
    lea     rdx, [rcx + rcx*2]
    mov     [bt + rdx*4], r12d
    mov     [bt + rdx*4 + 4], r13d
    mov     [bt + rdx*4 + 8], eax
    inc     dword [nb]
.eol:
    mov     al, [rsi]
    test    al, al
    jz      .parsed
    inc     rsi
    cmp     al, 10
    jne     .eol
    jmp     .line
.skip1:
    inc     rsi
    jmp     .line

.parsed:
; ---------- colonnes : une par racine (≠ origine) citée dans un « between » ----------
    mov     ecx, [nn]
    xor     eax, eax
.clr:
    mov     dword [col + rax*4], -1
    inc     eax
    cmp     eax, ecx
    jb      .clr
    xor     r12d, r12d                  ; indice dans bt (0 .. 3·nb)
    mov     r13d, [nb]
    lea     r13d, [r13d + r13d*2]
.cols:
    cmp     r12d, r13d
    jae     .colsdone
    mov     edi, [bt + r12*4]
    call    find
    test    eax, eax
    jz      .cnext
    cmp     dword [col + rax*4], -1
    jne     .cnext
    mov     edx, [ncol]
    mov     [col + rax*4], edx
    inc     dword [ncol]
.cnext:
    inc     r12d
    jmp     .cols
.colsdone:
    mov     eax, [ncol]
    cmp     eax, 1022
    ja      fail
    add     eax, 2
    shl     rax, 3
    mov     [ww], rax
; ---------- matrice ----------
    xor     r12d, r12d                  ; ligne r
.rows:
    cmp     r12d, [nb]
    jae     .rowsdone
    mov     rax, r12
    imul    rax, [ww]
    lea     r15, [mat + rax]            ; adresse de la ligne
    mov     qword [cx_], 0
    mov     qword [cy_], 0
    xor     r13d, r13d                  ; j
.rj:
    lea     eax, [r12d + r12d*2]
    add     eax, r13d
    mov     edi, [bt + rax*4]
    call    find                        ; eax racine, r8/r9 décalage
    mov     r14, -1                     ; coefficient
    test    r13d, r13d
    jnz     .cf
    mov     r14, 2
.cf:
    mov     r10, r14
    imul    r10, r8
    sub     [cx_], r10
    mov     r10, r14
    imul    r10, r9
    sub     [cy_], r10
    test    eax, eax
    jz      .rjnext
    mov     eax, [col + rax*4]
    mov     r10, [r15 + rax*8]
    add     r10, r14
    add     r10, P
    mov     r11, r10
    mov     rcx, P
    xchg    rax, r11
    xor     edx, edx
    div     rcx
    mov     [r15 + r11*8], rdx
.rjnext:
    inc     r13d
    cmp     r13d, 3
    jb      .rj
    mov     eax, [ncol]
    mov     rdi, [cx_]
    call    modp
    mov     [r15 + rax*8], rdi
    mov     rdi, [cy_]
    call    modp
    mov     [r15 + rax*8 + 8], rdi
    inc     r12d
    jmp     .rows
.rowsdone:
; ---------- Gauss–Jordan modulo P ----------
; r12 = c, r13 = pr, r14 = largeur en qwords, r15 = nb
    mov     r14d, [ncol]
    add     r14d, 2
    mov     r15d, [nb]
    xor     r12d, r12d
    xor     r13d, r13d
.gcol:
    cmp     r12d, [ncol]
    jae     .gdone
    mov     dword [pivrow + r12*4], -1
    cmp     r13d, r15d
    jae     .gnext
    mov     ecx, r13d                   ; recherche du pivot
.gsel:
    cmp     ecx, r15d
    jae     .gnext                      ; colonne libre
    mov     rax, rcx
    imul    rax, [ww]
    cmp     qword [mat + rax + r12*8], 0
    jne     .gfound
    inc     ecx
    jmp     .gsel
.gfound:
    lea     rsi, [mat + rax]            ; ligne choisie
    mov     rax, r13
    imul    rax, [ww]
    lea     rdi, [mat + rax]            ; ligne pr
    cmp     rsi, rdi
    je      .gnorm
    xor     ecx, ecx
.gswap:
    mov     rax, [rsi + rcx*8]
    mov     rdx, [rdi + rcx*8]
    mov     [rsi + rcx*8], rdx
    mov     [rdi + rcx*8], rax
    inc     ecx
    cmp     ecx, r14d
    jb      .gswap
.gnorm:
    mov     rbp, rdi                    ; rbp = ligne pivot
    mov     rax, [rbp + r12*8]
    mov     rbx, P - 2
    call    powmod                      ; rax = inverse
    mov     rbx, rax
    mov     ecx, r12d
.gn1:
    mov     rax, [rbp + rcx*8]
    imul    rax, rbx
    xor     edx, edx
    mov     r8, P
    div     r8
    mov     [rbp + rcx*8], rdx
    inc     ecx
    cmp     ecx, r14d
    jb      .gn1
    xor     r9d, r9d                    ; r9 = ligne r
.gel:
    cmp     r9d, r15d
    jae     .gelend
    cmp     r9d, r13d
    je      .gelnext
    mov     rax, r9
    imul    rax, [ww]
    lea     rdi, [mat + rax]
    mov     r10, [rdi + r12*8]
    test    r10, r10
    jz      .gelnext
    mov     r11, P
    sub     r11, r10                    ; r11 = P − f
    mov     ecx, r12d
.gk:
    mov     rax, [rbp + rcx*8]
    test    rax, rax
    jz      .gknext
    imul    rax, r11
    add     rax, [rdi + rcx*8]
    xor     edx, edx
    mov     r8, P
    div     r8
    mov     [rdi + rcx*8], rdx
.gknext:
    inc     ecx
    cmp     ecx, r14d
    jb      .gk
.gelnext:
    inc     r9d
    jmp     .gel
.gelend:
    mov     [pivrow + r12*4], r13d
    inc     r13d
.gnext:
    inc     r12d
    jmp     .gcol
.gdone:
; lignes restantes : 0 = second membre, sinon contradiction
    mov     ecx, r13d
.gchk:
    cmp     ecx, r15d
    jae     .answers
    mov     rax, rcx
    imul    rax, [ww]
    lea     rdi, [mat + rax]
    mov     eax, [ncol]
    cmp     qword [rdi + rax*8], 0
    jne     fail
    cmp     qword [rdi + rax*8 + 8], 0
    jne     fail
    inc     ecx
    jmp     .gchk
.answers:
    lea     rsi, [rel s_shovel]
    call    answer
    lea     rsi, [rel s_x]
    call    answer
    mov     eax, SYS_EXIT
    xor     edi, edi
    syscall

fail:
    mov     eax, SYS_EXIT
    mov     edi, 1
    syscall

; ---------- answer(rsi = nom) : écrit « x,y\n » ou « ?\n » ----------
answer:
    xor     edx, edx
    call    name_id
    cmp     eax, -1
    je      .unk
    mov     edi, eax
    call    find
    xor     r10, r10                    ; vx
    xor     r11, r11                    ; vy
    test    eax, eax
    jz      .print
    mov     ecx, [col + rax*4]
    cmp     ecx, -1
    je      .unk
    mov     eax, [pivrow + rcx*4]
    cmp     eax, -1
    je      .unk
    imul    rax, [ww]
    lea     rdi, [mat + rax]
    xor     edx, edx
.chk:
    cmp     edx, [ncol]
    jae     .det
    cmp     edx, ecx
    je      .chknext
    cmp     qword [rdi + rdx*8], 0
    jne     .unk
.chknext:
    inc     edx
    jmp     .chk
.det:
    mov     eax, [ncol]
    mov     r10, [rdi + rax*8]
    mov     r11, [rdi + rax*8 + 8]
    cmp     r10, P / 2
    jle     .sx
    sub     r10, P
.sx:
    cmp     r11, P / 2
    jle     .print
    sub     r11, P
.print:
    add     r10, r8
    add     r11, r9
    lea     rdi, [rel outb]
    mov     rax, r10
    call    putint
    mov     byte [rdi], ','
    inc     rdi
    mov     rax, r11
    call    putint
    jmp     .out
.unk:
    lea     rdi, [rel outb]
    mov     byte [rdi], '?'
    inc     rdi
.out:
    mov     byte [rdi], 10
    inc     rdi
    lea     rsi, [rel outb]
    mov     rdx, rdi
    sub     rdx, rsi
    mov     eax, SYS_WRITE
    mov     edi, 1
    syscall
    ret

; ---------- name_id(rsi = nom, edx = créer ?) → eax id (−1 si absent), rsi après le nom ----------
name_id:
    xor     eax, eax
.k:
    movzx   ecx, byte [rsi]
    sub     ecx, 'A'
    cmp     ecx, 25
    ja      .kend
    imul    eax, eax, 27
    lea     eax, [eax + ecx + 1]
    inc     rsi
    jmp     .k
.kend:
    mov     r10d, eax                   ; clé
    imul    ecx, eax, 0x9E3779B1
    shr     ecx, 18                     ; h dans 0 .. 16 383
.probe:
    mov     rax, [hkey + rcx*8]
    test    rax, rax
    jz      .empty
    cmp     rax, r10
    je      .hit
    inc     ecx
    and     ecx, HS - 1
    jmp     .probe
.hit:
    mov     eax, [hid + rcx*4]
    ret
.empty:
    test    edx, edx
    jz      .absent
    mov     [hkey + rcx*8], r10
    mov     eax, [nn]
    cmp     eax, MAXN
    jae     fail
    mov     [hid + rcx*4], eax
    mov     [par + rax*4], eax
    mov     qword [ox + rax*8], 0
    mov     qword [oy + rax*8], 0
    inc     dword [nn]
    ret
.absent:
    mov     eax, -1
    ret

; ---------- find(edi = v) → eax racine, r8 / r9 = décalage (pos(v) = pos(racine) + décalage) ----------
find:
    xor     r8, r8
    xor     r9, r9
    mov     eax, edi
.f:
    mov     ecx, [par + rax*4]
    cmp     ecx, eax
    je      .done
    add     r8, [ox + rax*8]
    add     r9, [oy + rax*8]
    mov     eax, ecx
    jmp     .f
.done:
    ret

; ---------- unite(edi = a, esi = b, rdx = dx, rcx = dy) : pos(a) − pos(b) = (dx,dy) ----------
unite:
    push    rbx
    push    rbp
    push    r12
    push    r13
    mov     r12, rdx
    mov     r13, rcx
    mov     ebx, esi
    call    find                        ; a
    mov     ebp, eax                    ; ra
    mov     r10, r8
    mov     r11, r9
    mov     edi, ebx
    call    find                        ; b → eax = rb, r8/r9
    cmp     eax, ebp
    jne     .diff
    mov     rcx, r10
    sub     rcx, r8
    cmp     rcx, r12
    jne     fail                        ; contradiction
    mov     rcx, r11
    sub     rcx, r9
    cmp     rcx, r13
    jne     fail
    jmp     .ret
.diff:
    ; k = d + off(b) − off(a)
    add     r12, r8
    sub     r12, r10
    add     r13, r9
    sub     r13, r11
    test    ebp, ebp
    jnz     .link
    xchg    eax, ebp                    ; l'origine reste racine
    neg     r12
    neg     r13
.link:
    mov     [par + rbp*4], eax
    mov     [ox + rbp*8], r12
    mov     [oy + rbp*8], r13
.ret:
    pop     r13
    pop     r12
    pop     rbp
    pop     rbx
    ret

; ---------- readnum(rsi) → rax entier signé (« +12 », « -3 », « 45 ») ----------
readnum:
    xor     eax, eax
    xor     r10d, r10d
    mov     cl, [rsi]
    cmp     cl, '+'
    je      .sgn
    cmp     cl, '-'
    jne     .dig
    mov     r10d, 1
.sgn:
    inc     rsi
.dig:
    movzx   ecx, byte [rsi]
    sub     ecx, '0'
    cmp     ecx, 9
    ja      .end
    imul    rax, rax, 10
    add     rax, rcx
    inc     rsi
    jmp     .dig
.end:
    test    r10d, r10d
    jz      .r
    neg     rax
.r:
    ret

; ---------- modp(rdi signé) → rdi dans [0, P) ----------
modp:
    push    rax
    mov     rax, rdi
    cqo
    mov     rcx, P
    idiv    rcx
    mov     rdi, rdx
    test    rdi, rdi
    jns     .ok
    add     rdi, P
.ok:
    pop     rax
    ret

; ---------- powmod(rax = base, rbx = exposant) → rax ----------
powmod:
    mov     r8, rax
    mov     rax, 1
    mov     rcx, P
.p:
    test    rbx, rbx
    jz      .pe
    test    rbx, 1
    jz      .sq
    imul    rax, r8
    xor     edx, edx
    div     rcx
    mov     rax, rdx
.sq:
    mov     r9, rax
    mov     rax, r8
    imul    rax, r8
    xor     edx, edx
    div     rcx
    mov     r8, rdx
    mov     rax, r9
    shr     rbx, 1
    jmp     .p
.pe:
    ret

; ---------- putint(rax signé, rdi = tampon) → rdi après les chiffres ----------
putint:
    test    rax, rax
    jns     .pos
    mov     byte [rdi], '-'
    inc     rdi
    neg     rax
.pos:
    lea     rsi, [rel outb + 63]
    mov     rcx, 10
    xor     r10d, r10d
.d:
    xor     edx, edx
    div     rcx
    add     dl, '0'
    dec     rsi
    mov     [rsi], dl
    inc     r10d
    test    rax, rax
    jnz     .d
.c:
    mov     al, [rsi]
    mov     [rdi], al
    inc     rsi
    inc     rdi
    dec     r10d
    jnz     .c
    ret
