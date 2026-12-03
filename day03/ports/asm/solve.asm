; AoC 2026 jour 3 — Foggy Forest, en assembleur x86-64 (NASM, Linux).
; Aucun libc : uniquement des appels système (open, read, close, write, exit).
; Arbres listés en ordre de lecture. Pour chaque paire (p, q) avec v = q − p = (a, b),
; a > 0 et b ≥ 0 (vecteur d'arête canonique), on teste les coins q + rot(v) et p + rot(v),
; rot(a, b) = (−b, a). Chaque carré est vu une seule fois.
; Partie 1 : b = 0 (carrés alignés) ; partie 2 : tous.
; Grille fixe de 1536 × 1024 octets, origine des rangées décalée de 512 : un coin qui sort
; de la carte (rangée négative, colonne trop grande) tombe dans une case restée à zéro,
; donc aucun test de bornes dans la boucle. Carte limitée à 512 × 512.
; Usage : ./solve <fichier>   →   imprime partie 1 puis partie 2.

%define SYS_READ  0
%define SYS_WRITE 1
%define SYS_OPEN  2
%define SYS_CLOSE 3
%define SYS_EXIT  60
%define BUFSZ     (1 << 22)
%define STRIDE    1024          ; octets par rangée de la grille (décalage de 10 bits)
%define ROWOFF    512           ; rangée 0 de la carte = rangée 512 de la grille
%define MAXDIM    512
%define MAXT      (MAXDIM * MAXDIM)

section .bss
buf:    resb BUFSZ                      ; contenu du fichier
grid:   resb (ROWOFF + MAXDIM + ROWOFF) * STRIDE
tr:     resd MAXT                       ; rangée de chaque arbre
tc:     resd MAXT                       ; colonne de chaque arbre
tix:    resd MAXT                       ; indice de l'arbre dans la grille
outb:   resb 32                         ; tampon pour imprimer un nombre

section .text
global _start

_start:
    ; ---- ouvrir argv[1] -------------------------------------------------
    mov     rdi, [rsp+16]           ; argv[1]
    test    rdi, rdi
    jz      fail
    mov     eax, SYS_OPEN
    xor     esi, esi                ; O_RDONLY
    syscall
    test    rax, rax
    js      fail
    mov     r12, rax                ; fd

    ; ---- lire tout le fichier (boucle jusqu'à EOF) ------------------------
    xor     r13, r13                ; octets lus au total
.read:
    mov     eax, SYS_READ
    mov     rdi, r12
    lea     rsi, [buf + r13]
    mov     rdx, BUFSZ
    sub     rdx, r13
    jz      .readdone
    syscall
    test    rax, rax
    js      fail
    jz      .readdone
    add     r13, rax
    jmp     .read
.readdone:
    mov     eax, SYS_CLOSE
    mov     rdi, r12
    syscall

    ; ---- lecture de la carte -------------------------------------------
    xor     ecx, ecx                ; index dans buf
    xor     r8d, r8d                ; rangée courante
    xor     r9d, r9d                ; colonne courante
    xor     r10d, r10d              ; nombre d'arbres
.parse:
    cmp     rcx, r13
    jae     .parsed
    movzx   eax, byte [buf + rcx]
    inc     rcx
    cmp     al, 10
    je      .nl
    cmp     al, 13
    je      .parse
    cmp     r9d, MAXDIM
    jae     fail                    ; carte trop large
    cmp     al, '#'
    jne     .nexcol
    cmp     r8d, MAXDIM
    jae     fail                    ; carte trop haute
    mov     [tr + r10*4], r8d
    mov     [tc + r10*4], r9d
    lea     eax, [r8 + ROWOFF]
    shl     eax, 10
    add     eax, r9d                ; (rangée + 512) * 1024 + colonne
    mov     [tix + r10*4], eax
    mov     byte [grid + rax], 1
    inc     r10d
.nexcol:
    inc     r9d
    jmp     .parse
.nl:
    test    r9d, r9d                ; une ligne vide ne compte pas
    jz      .parse
    inc     r8d
    xor     r9d, r9d
    jmp     .parse
.parsed:

    ; ---- paires d'arbres ------------------------------------------------
    xor     r14, r14                ; partie 1
    xor     r15, r15                ; partie 2
    xor     esi, esi                ; x
.outer:
    cmp     esi, r10d
    jae     .done
    mov     r8d, [tr + rsi*4]       ; pr
    mov     r9d, [tc + rsi*4]       ; pc
    mov     r11d, [tix + rsi*4]     ; indice de p
    lea     edi, [esi + 1]          ; y
.inner:
    cmp     edi, r10d
    jae     .nextx
    mov     eax, [tr + rdi*4]
    sub     eax, r8d                ; a = qr − pr
    jle     .nexty
    mov     edx, [tc + rdi*4]
    sub     edx, r9d                ; b = qc − pc
    js      .nexty
    mov     ecx, edx
    shl     ecx, 10                 ; b * 1024
    mov     ebx, [tix + rdi*4]
    sub     ebx, ecx
    add     ebx, eax                ; q + rot(v) = q + (−b, a)
    cmp     byte [grid + rbx], 0
    je      .nexty
    mov     ebx, r11d
    sub     ebx, ecx
    add     ebx, eax                ; p + rot(v)
    cmp     byte [grid + rbx], 0
    je      .nexty
    inc     r15
    test    edx, edx
    jnz     .nexty
    inc     r14                     ; b = 0 : carré aligné
.nexty:
    inc     edi
    jmp     .inner
.nextx:
    inc     esi
    jmp     .outer
.done:
    mov     rax, r14
    call    printnum
    mov     rax, r15
    call    printnum

    mov     eax, SYS_EXIT
    xor     edi, edi
    syscall

fail:
    mov     eax, SYS_EXIT
    mov     edi, 1
    syscall

; ---- printnum(rax) : écrit le nombre en décimal suivi d'un saut de ligne
printnum:
    lea     rsi, [outb + 31]
    mov     byte [rsi], 10
    mov     rcx, 10
.digit:
    xor     edx, edx
    div     rcx
    add     dl, '0'
    dec     rsi
    mov     [rsi], dl
    test    rax, rax
    jnz     .digit
    lea     rdx, [outb + 32]
    sub     rdx, rsi                ; longueur
    mov     eax, SYS_WRITE
    mov     edi, 1
    syscall
    ret
