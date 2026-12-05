; AoC 2026 jour 5 — Rhythmic Factory (micro-ondes « fancy »), en assembleur x86-64 (NASM, Linux).
; Aucun libc : uniquement des appels système (open, read, close, write, exit).
; Boutons : [A] ajout de chiffres, [*A], [/A], [A->B] (un chiffre chacun), [oct], [bksp],
; tous calculés en entier, chiffre par chiffre (div par 10, ou décalage de 3 bits pour l'octal).
; Partie 1 : valeurs distinctes en ≤ 3 pressions : BFS par couches, déduplication par recherche
;            linéaire dans le tableau des valeurs vues (pas de plafond, entiers de 64 bits).
; Partie 2 : BFS sur 0..9999 (un octet « vu » par valeur, une file de 10 000 entiers) ;
;            un bouton qui dépasserait 9999 ne fait rien.
; Fichier limité à 64 Kio, 64 boutons au plus. Usage : ./solve <fichier>  →  partie 1 puis partie 2.

%define SYS_READ  0
%define SYS_WRITE 1
%define SYS_OPEN  2
%define SYS_CLOSE 3
%define SYS_EXIT  60
%define BUFSZ     (1 << 16)
%define APP  0
%define MUL  1
%define DIV  2
%define REP  3
%define OCT  4
%define BKSP 5

section .bss
buf:    resb BUFSZ + 16                 ; contenu du fichier (+ zéros de garde)
kind:   resq 64                         ; type de chaque bouton
ba:     resq 64                         ; A (nombre, multiplicateur, diviseur, chiffre à remplacer)
bb:     resq 64                         ; B (10^longueur pour l'ajout, chiffre de remplacement)
seen1:  resq 1 << 16                    ; partie 1 : valeurs vues
vis:    resb 10000                      ; partie 2 : valeur déjà atteinte ?
q:      resd 10000                      ; partie 2 : file du BFS
outb:   resb 32

section .text
global _start

_start:
    mov     rdi, [rsp+16]           ; argv[1]
    test    rdi, rdi
    jz      fail
    mov     eax, SYS_OPEN
    xor     esi, esi
    syscall
    test    rax, rax
    js      fail
    mov     r12, rax
    xor     r13, r13                ; octets lus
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

    ; ---- lecture des boutons ------------------------------------------------
    xor     ecx, ecx                ; position dans buf
    xor     r15d, r15d              ; nombre de boutons
.ps:
    cmp     rcx, r13
    jae     .pdone
    cmp     byte [buf + rcx], '['
    je      .tok
    inc     rcx
    jmp     .ps
.tok:
    cmp     r15, 64
    jae     fail
    inc     rcx
    movzx   eax, byte [buf + rcx]
    cmp     al, 'o'
    jne     .t1
    mov     qword [kind + r15*8], OCT
    jmp     .skip
.t1:
    cmp     al, 'b'
    jne     .t2
    mov     qword [kind + r15*8], BKSP
    jmp     .skip
.t2:
    cmp     al, '*'
    jne     .t3
    mov     qword [kind + r15*8], MUL
    inc     rcx
    call    num
    mov     [ba + r15*8], rax
    jmp     .skip
.t3:
    cmp     al, '/'
    jne     .t4
    mov     qword [kind + r15*8], DIV
    inc     rcx
    call    num
    test    rax, rax
    jz      fail                    ; [/0] : refusé
    mov     [ba + r15*8], rax
    jmp     .skip
.t4:
    sub     al, '0'
    cmp     al, 9
    ja      fail                    ; bouton inconnu
    call    num                     ; rax = nombre, rdx = 10^longueur
    cmp     byte [buf + rcx], '-'
    jne     .app
    cmp     rax, 9
    ja      fail                    ; [A->B] : A doit tenir en un chiffre
    cmp     byte [buf + rcx + 3], ']'
    jne     fail                    ; … et B aussi
    mov     qword [kind + r15*8], REP
    mov     [ba + r15*8], rax
    movzx   eax, byte [buf + rcx + 2]
    sub     eax, '0'
    mov     [bb + r15*8], rax
    jmp     .skip
.app:
    mov     qword [kind + r15*8], APP
    mov     [ba + r15*8], rax
    mov     [bb + r15*8], rdx
.skip:                              ; avancer jusqu'au ']'
    cmp     rcx, r13
    jae     .closed
    cmp     byte [buf + rcx], ']'
    je      .closed
    inc     rcx
    jmp     .skip
.closed:
    inc     r15
    inc     rcx
    jmp     .ps
.pdone:

    ; ---- partie 1 : trois couches ------------------------------------------
    mov     qword [seen1], 0
    mov     r12d, 1                 ; m = nombre de valeurs vues
    xor     r13d, r13d              ; i (début de la couche courante)
    mov     r14d, 3                 ; couches restantes
.k:
    mov     rbp, r12                ; fin de la couche courante
.i:
    cmp     r13, rbp
    jae     .kend
    xor     ebx, ebx
.j:
    cmp     rbx, r15
    jae     .inext
    mov     rax, [seen1 + r13*8]
    call    press
    xor     ecx, ecx
.s:
    cmp     rcx, r12
    jae     .add
    cmp     [seen1 + rcx*8], rax
    je      .found
    inc     rcx
    jmp     .s
.add:
    cmp     r12, 1 << 16
    jae     fail
    mov     [seen1 + r12*8], rax
    inc     r12
.found:
    inc     rbx
    jmp     .j
.inext:
    inc     r13
    jmp     .i
.kend:
    dec     r14
    jnz     .k
    xor     eax, eax
    xor     ecx, ecx
.sum:
    add     rax, [seen1 + rcx*8]
    inc     rcx
    cmp     rcx, r12
    jb      .sum
    call    printnum

    ; ---- partie 2 : BFS sur 0..9999 ------------------------------------------
    mov     byte [vis], 1
    mov     dword [q], 0
    xor     r12d, r12d              ; tête de file
    mov     r13d, 1                 ; queue de file
    xor     r14d, r14d              ; somme
.bfs:
    cmp     r12, r13
    jae     .bdone
    mov     ebp, [q + r12*4]
    inc     r12
    add     r14, rbp
    xor     ebx, ebx
.bj:
    cmp     rbx, r15
    jae     .bfs
    mov     rax, rbp
    call    press
    cmp     rax, 9999
    ja      .bn                     ; dépasserait 4 chiffres : le bouton ne fait rien
    cmp     byte [vis + rax], 0
    jne     .bn
    mov     byte [vis + rax], 1
    mov     [q + r13*4], eax
    inc     r13
.bn:
    inc     rbx
    jmp     .bj
.bdone:
    mov     rax, r14
    call    printnum
    mov     eax, SYS_EXIT
    xor     edi, edi
    syscall

fail:
    mov     eax, SYS_EXIT
    mov     edi, 1
    syscall

; ---- num : lit les chiffres à buf+rcx (avance rcx) → rax = valeur, rdx = 10^longueur
num:
    xor     eax, eax
    mov     edx, 1
.l:
    movzx   esi, byte [buf + rcx]
    sub     esi, '0'
    cmp     esi, 9
    ja      .d
    imul    rax, rax, 10
    add     rax, rsi
    imul    rdx, rdx, 10
    inc     rcx
    jmp     .l
.d:
    ret

; ---- press(rax = valeur, rbx = n° du bouton) → rax ; utilise rcx, rdx, rdi, r8–r11
press:
    mov     rcx, [kind + rbx*8]
    mov     r8, [ba + rbx*8]
    mov     r9, [bb + rbx*8]
    cmp     ecx, APP
    jne     .n1
    test    rax, rax
    jnz     .app
    mov     rax, r8                 ; l'écran montrait 0 : il devient A
    ret
.app:
    imul    rax, r9
    add     rax, r8
    ret
.n1:
    cmp     ecx, MUL
    jne     .n2
    imul    rax, r8
    ret
.n2:
    cmp     ecx, DIV
    jne     .n3
    xor     edx, edx
    div     r8
    ret
.n3:
    cmp     ecx, BKSP
    jne     .n4
    mov     r10d, 10
    xor     edx, edx
    div     r10
    ret
.n4:
    xor     r11d, r11d              ; résultat
    mov     edi, 1                  ; rang décimal (1, 10, 100, …)
    cmp     ecx, OCT
    jne     .rep
.octl:                              ; chiffres octaux (3 bits) réécrits en décimal
    mov     rdx, rax
    and     edx, 7
    imul    rdx, rdi
    add     r11, rdx
    imul    rdi, rdi, 10
    shr     rax, 3
    jnz     .octl
    mov     rax, r11
    ret
.rep:                               ; chaque chiffre décimal égal à A devient B
    mov     r10d, 10
.repl:
    xor     edx, edx
    div     r10
    cmp     rdx, r8
    jne     .keep
    mov     rdx, r9
.keep:
    imul    rdx, rdi
    add     r11, rdx
    imul    rdi, rdi, 10
    test    rax, rax
    jnz     .repl
    mov     rax, r11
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
    sub     rdx, rsi
    mov     eax, SYS_WRITE
    mov     edi, 1
    syscall
    ret
