; AoC 2026 jour 2 — Fulminating Farmland, en assembleur x86-64 (NASM, Linux).
; Aucun libc : uniquement des appels système (open, read, close, write, exit).
; Une passe : partie 1 (distance modulo 6) + compteurs par couleur ;
; partie 2 : glouton par couleurs (vider la couleur courante, puis sauter le plus loin).
; Usage : ./solve <fichier>   →   imprime partie 1 puis partie 2.

%define SYS_READ  0
%define SYS_WRITE 1
%define SYS_OPEN  2
%define SYS_CLOSE 3
%define SYS_EXIT  60
%define BUFSZ     (1 << 22)

section .data
; table de 256 octets : couleur 0..5 pour r o y g b v, 0FFh sinon
col:    times 256 db 0FFh

section .bss
buf:    resb BUFSZ          ; contenu du fichier
cnt:    resq 6              ; cnt[c] = nombre d'instructions de la couleur c
outb:   resb 32             ; tampon pour imprimer un nombre

section .text
global _start

_start:
    ; ---- table des couleurs ----------------------------------------------
    mov     byte [col + 'r'], 0
    mov     byte [col + 'o'], 1
    mov     byte [col + 'y'], 2
    mov     byte [col + 'g'], 3
    mov     byte [col + 'b'], 4
    mov     byte [col + 'v'], 5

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

    ; ---- partie 1 + compteurs ------------------------------------------
    ; d = ((t - pos + 5) mod 6) + 1, avec t - pos + 5 dans 0..10 :
    ; un seul « si >= 6, retirer 6 » suffit.
    xor     ecx, ecx                ; index dans buf
    xor     r8d, r8d                ; pos (couleur courante)
    xor     r9, r9                  ; total partie 1
.p1:
    cmp     rcx, r13
    jae     .p1done
    movzx   eax, byte [buf + rcx]
    inc     rcx
    movzx   eax, byte [col + rax]   ; t
    cmp     eax, 5
    ja      .p1                     ; pas une couleur (saut de ligne, etc.)
    inc     qword [cnt + rax*8]
    mov     edx, eax
    sub     edx, r8d
    add     edx, 5                  ; 0..10
    lea     esi, [rdx - 6]
    cmp     edx, 6
    cmovae  edx, esi                ; mod 6
    inc     edx                     ; 1..6
    add     r9, rdx
    mov     r8d, eax
    jmp     .p1
.p1done:
    mov     rax, r9
    call    printnum

    ; ---- partie 2 : glouton par couleurs --------------------------------
    xor     r8d, r8d                ; pos = r
    xor     r9, r9                  ; total partie 2
.p2:
    mov     rax, [cnt + r8*8]       ; vider la couleur courante : 6 par instruction
    lea     rax, [rax + rax*2]
    add     rax, rax
    add     r9, rax
    mov     qword [cnt + r8*8], 0
    mov     ecx, 5                  ; d = 5 .. 1
.try:
    lea     eax, [r8 + rcx]         ; t = (pos + d) mod 6
    lea     edx, [rax - 6]
    cmp     eax, 6
    cmovae  eax, edx
    cmp     qword [cnt + rax*8], 0
    jne     .jump
    dec     ecx
    jnz     .try
    jmp     .p2done                 ; plus rien : fini
.jump:
    add     r9, rcx
    dec     qword [cnt + rax*8]
    mov     r8d, eax
    jmp     .p2
.p2done:
    mov     rax, r9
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
