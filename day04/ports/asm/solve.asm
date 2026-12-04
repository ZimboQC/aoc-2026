; AoC 2026 jour 4 — Perilous Pier, en assembleur x86-64 (NASM, Linux).
; Aucun libc : uniquement des appels système (open, read, close, write, exit).
; Période minimale d'un code-barres avec « ? » : plus petit p tel que chaque colonne r
; (positions r, r+p, r+2p, …) n'a qu'une seule couleur connue. On teste p = 1, 2, …,
; et on passe au p suivant dès la première couleur qui contredit sa colonne.
; Partie 1 : somme sur les lignes. Partie 2 : les lignes recollées (sans les sauts de ligne).
; Fichier limité à 4 Mio. Usage : ./solve <fichier>   →   imprime partie 1 puis partie 2.

%define SYS_READ  0
%define SYS_WRITE 1
%define SYS_OPEN  2
%define SYS_CLOSE 3
%define SYS_EXIT  60
%define BUFSZ     (1 << 22)

section .bss
buf:    resb BUFSZ                      ; contenu du fichier
all:    resb BUFSZ                      ; les lignes recollées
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

    ; ---- découper en lignes, recoller, partie 1 au passage -----------------
    xor     ecx, ecx                ; index dans buf
    xor     r12d, r12d              ; m = longueur de all
    xor     ebp, ebp                ; début de la ligne courante dans all
    xor     r14d, r14d              ; partie 1
.scan:
    cmp     rcx, r13
    jae     .sep                    ; fin du fichier = séparateur
    movzx   eax, byte [buf + rcx]
    cmp     al, ' '
    jbe     .sep                    ; \n, \r, espace
    mov     [all + r12], al
    inc     r12
    inc     rcx
    jmp     .scan
.sep:
    mov     rdx, r12
    sub     rdx, rbp                ; longueur de la ligne
    jz      .nextsep
    lea     rsi, [all + rbp]
    call    period
    add     r14, rax
    mov     rbp, r12
.nextsep:
    inc     rcx
    cmp     rcx, r13
    jbe     .scan                   ; (rcx = r13 : un dernier passage pour la ligne finale)

    ; ---- partie 2 : le long code-barres -----------------------------------
    lea     rsi, [all]
    mov     rdx, r12
    call    period
    mov     r15, rax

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

; ---- period(rsi = s, rdx = n) → rax ; utilise r8–r11 -------------------------
period:
    xor     eax, eax
    test    rdx, rdx
    jz      .ret                    ; code-barres vide
    mov     r8d, 1                  ; p
.pl:
    xor     r9d, r9d                ; r (colonne)
.rl:
    xor     r11d, r11d              ; c0 = première couleur connue de la colonne (0 = aucune)
    mov     r10, r9                 ; i
.il:
    cmp     r10, rdx
    jae     .colok
    movzx   eax, byte [rsi + r10]
    add     r10, r8
    cmp     al, '?'
    je      .il
    test    r11d, r11d
    jz      .set
    cmp     eax, r11d
    je      .il
    inc     r8                      ; conflit : p suivant (p = n réussit toujours)
    jmp     .pl
.set:
    mov     r11d, eax
    jmp     .il
.colok:
    inc     r9
    cmp     r9, r8
    jb      .rl
    mov     rax, r8
.ret:
    ret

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
