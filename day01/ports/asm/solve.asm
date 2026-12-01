; AoC 2026 jour 1 — Dusty Shed, en assembleur x86-64 (NASM, Linux).
; Aucun libc : uniquement des appels système (open, read, write, exit).
; Usage : ./solve <fichier>   →   imprime partie 1 puis partie 2.

%define SYS_READ  0
%define SYS_WRITE 1
%define SYS_OPEN  2
%define SYS_CLOSE 3
%define SYS_EXIT  60
%define MAXID     100000
%define BUFSZ     (1 << 22)

section .bss
buf:    resb BUFSZ          ; contenu du fichier
cnt:    resd MAXID          ; cnt[id] = nombre de caisses portant cet ID
outb:   resb 32             ; tampon pour imprimer un nombre
used:   resq 3              ; IDs déjà choisis par pick3
hi:     resq 1              ; plus grand ID vu (borne des balayages)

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

    ; ---- analyser : chaque suite de chiffres est un ID ------------------
    xor     rcx, rcx                ; index dans buf
    xor     rdx, rdx                ; valeur en cours
    xor     r8d, r8d                ; 1 si on est dans un nombre
    xor     r9, r9                  ; plus grand ID vu
.parse:
    cmp     rcx, r13
    jae     .eof
    movzx   eax, byte [buf + rcx]
    inc     rcx
    sub     eax, '0'
    cmp     eax, 9
    ja      .sep                    ; pas un chiffre (non signé : couvre < '0')
    imul    rdx, rdx, 10
    add     rdx, rax
    mov     r8d, 1
    jmp     .parse
.sep:
    test    r8d, r8d
    jz      .parse
    inc     dword [cnt + rdx*4]
    cmp     rdx, r9
    cmova   r9, rdx
    xor     edx, edx
    xor     r8d, r8d
    jmp     .parse
.eof:
    test    r8d, r8d                ; dernier nombre sans saut de ligne
    jz      .counted
    inc     dword [cnt + rdx*4]
    cmp     rdx, r9
    cmova   r9, rdx
.counted:
    mov     [hi], r9

    mov     edi, 1                  ; partie 1 : les plus fréquents
    call    pick3
    call    printnum
    xor     edi, edi                ; partie 2 : les plus rares
    call    pick3
    call    printnum

    mov     eax, SYS_EXIT
    xor     edi, edi
    syscall

fail:
    mov     eax, SYS_EXIT
    mov     edi, 1
    syscall

; ---- pick3(edi = 1 plus fréquents / 0 plus rares) → rax = produit des 3 IDs
pick3:
    push    rbx
    push    r12
    push    r13
    push    r14
    mov     r14d, edi
    mov     qword [used], -1
    mov     qword [used+8], -1
    mov     qword [used+16], -1
    mov     r13, 1                  ; produit
    xor     r12, r12                ; k = 0..2
.k:
    mov     rbx, -1                 ; meilleur ID (aucun)
    xor     rcx, rcx                ; id
.scan:
    cmp     rcx, [hi]
    ja      .scandone
    mov     eax, [cnt + rcx*4]
    test    eax, eax
    jz      .next
    cmp     rcx, [used]
    je      .next
    cmp     rcx, [used+8]
    je      .next
    cmp     rbx, -1
    je      .take
    mov     edx, [cnt + rbx*4]
    test    r14d, r14d
    jz      .rare
    cmp     eax, edx                ; plus fréquent : cnt[id] > cnt[best]
    ja      .take
    jmp     .next
.rare:
    cmp     eax, edx                ; plus rare : cnt[id] < cnt[best]
    jb      .take
    jmp     .next
.take:
    mov     rbx, rcx
.next:
    inc     rcx
    jmp     .scan
.scandone:
    mov     [used + r12*8], rbx
    imul    r13, rbx
    inc     r12
    cmp     r12, 3
    jb      .k
    mov     rax, r13
    pop     r14
    pop     r13
    pop     r12
    pop     rbx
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
