; Jour 11 — Sprawling Warehouse (NASM, x86-64, Linux, sans libc).
; Partie 1 : interprétation depuis acc = 2026.
; Partie 2 : remontée du programme ; ensemble des entrées possibles = union d'intervalles fermés triés.
; Usage : solve [fichier]  (défaut : input.txt)

BITS 64
%define NEGV -1000000000000000000
%define POSV 1000000000000000000
%define CAP  4000000

section .data
default_path: db "input.txt", 0
msg_inf: db "preimage infinie", 10
msg_inf_len equ $ - msg_inf

section .bss
buf:    resb 1048576
textlen: resq 1
np:     resq 1
kind:   resb 4096
cop:    resb 4096
xs:     resq 4096
ys:     resq 4096
n:      resq 1
m:      resq 1
w:      resq 1
pAlo:   resq 1
pAhi:   resq 1
pSlo:   resq 1
pShi:   resq 1
tlo_:   resq 1
thi_:   resq 1
slo_:   resq 1
shi_:   resq 1
outbuf: resb 64
stkl:   resq 256
stkh:   resq 256

section .text
global _start

; ---------- utilitaires ----------
mmap_region:            ; rsi = taille -> rax = adresse
    mov rax, 9
    xor rdi, rdi
    mov rdx, 3          ; PROT_READ|PROT_WRITE
    mov r10, 0x22       ; MAP_PRIVATE|MAP_ANONYMOUS
    mov r8, -1
    xor r9, r9
    syscall
    ret

; imprime rax (signé) suivi d'un saut de ligne
print_num:
    lea rdi, [outbuf + 63]
    mov byte [rdi], 10
    mov rcx, 0          ; négatif ?
    test rax, rax
    jns .pos
    mov rcx, 1
    neg rax
.pos:
    mov rbx, 10
.loop:
    xor rdx, rdx
    div rbx
    add dl, '0'
    dec rdi
    mov [rdi], dl
    test rax, rax
    jnz .loop
    test rcx, rcx
    jz .out
    dec rdi
    mov byte [rdi], '-'
.out:
    lea rdx, [outbuf + 64]
    sub rdx, rdi
    mov rsi, rdi
    mov rdi, 1
    mov rax, 1
    syscall
    ret

; lit un entier signé à partir de rsi ; avance rsi ; -> rax
read_int:
    xor rax, rax
    xor rcx, rcx
.skipsp:
    cmp byte [rsi], ' '
    jne .sign
    inc rsi
    jmp .skipsp
.sign:
    cmp byte [rsi], '-'
    jne .digits
    mov rcx, 1
    inc rsi
.digits:
    movzx rdx, byte [rsi]
    sub rdx, '0'
    cmp rdx, 9
    ja .done
    imul rax, rax, 10
    add rax, rdx
    inc rsi
    jmp .digits
.done:
    test rcx, rcx
    jz .ret
    neg rax
.ret:
    ret

_start:
    ; chemin
    mov rsi, default_path
    mov rax, [rsp]
    cmp rax, 2
    jl .open
    mov rsi, [rsp + 16]
.open:
    mov rax, 2
    mov rdi, rsi
    xor rsi, rsi
    xor rdx, rdx
    syscall
    mov r12, rax        ; fd
    xor r13, r13        ; total
.read:
    mov rax, 0
    mov rdi, r12
    lea rsi, [buf + r13]
    mov rdx, 1048576
    sub rdx, r13
    syscall
    test rax, rax
    jle .readdone
    add r13, rax
    jmp .read
.readdone:
    mov [textlen], r13
    mov byte [buf + r13], 0

    ; allocations : 4 tableaux de CAP qwords
    mov rsi, CAP * 8
    call mmap_region
    mov [pAlo], rax
    mov rsi, CAP * 8
    call mmap_region
    mov [pAhi], rax
    mov rsi, CAP * 8
    call mmap_region
    mov [pSlo], rax
    mov rsi, CAP * 8
    call mmap_region
    mov [pShi], rax

    call parse
    call part1
    mov r14, rax
    call part2
    mov r15, rax
    mov rax, r14
    call print_num
    mov rax, r15
    call print_num
    mov rax, 60
    xor rdi, rdi
    syscall

; ---------- analyse ----------
; ligne : "acc = acc + X" ou "acc = X - acc", suivi éventuellement de " if acc < Y" / " if acc > Y"
parse:
    lea rsi, [buf]
    xor r8, r8          ; np
.line:
    cmp byte [rsi], 0
    je .end
    cmp byte [rsi], 10
    je .skipnl
    ; trouver la fin de ligne
    mov rdi, rsi
.findeol:
    mov al, [rdi]
    test al, al
    jz .got
    cmp al, 10
    je .got
    inc rdi
    jmp .findeol
.got:
    push rdi            ; fin de ligne
    ; position après '='
.findeq:
    cmp byte [rsi], '='
    je .eq
    inc rsi
    jmp .findeq
.eq:
    inc rsi
.sp:
    cmp byte [rsi], ' '
    jne .rhs
    inc rsi
    jmp .sp
.rhs:
    ; condition ? chercher " if" dans la ligne : on la détecte plus tard ; ici on lit l'opération
    cmp byte [rsi], 'a'
    jne .minus
    ; "acc + X"
    mov byte [kind + r8], '+'
    add rsi, 5
    call read_int
    mov [xs + r8*8], rax
    jmp .cond
.minus:
    mov byte [kind + r8], '-'
    call read_int
    mov [xs + r8*8], rax
.cond:
    mov byte [cop + r8], 0
    ; rsi pointe après le nombre ; chercher " if" avant la fin
    pop rdi
    push rdi
.scan:
    cmp rsi, rdi
    jae .nocond
    cmp byte [rsi], 'i'
    jne .next
    cmp byte [rsi + 1], 'f'
    jne .next
    ; "if acc < Y"
    add rsi, 7
    mov al, [rsi]
    mov [cop + r8], al
    inc rsi
    call read_int
    mov [ys + r8*8], rax
    jmp .nocond
.next:
    inc rsi
    jmp .scan
.nocond:
    inc r8
    pop rsi
    jmp .line
.skipnl:
    inc rsi
    jmp .line
.end:
    mov [np], r8
    ret

; ---------- partie 1 ----------
part1:
    mov rax, 2026
    xor rcx, rcx
    mov r9, [np]
.loop:
    cmp rcx, r9
    jge .done
    movzx rdx, byte [cop + rcx]
    test rdx, rdx
    jz .apply
    mov r10, [ys + rcx*8]
    cmp dl, '<'
    jne .gt
    cmp rax, r10
    jl .apply
    jmp .next
.gt:
    cmp rax, r10
    jg .apply
    jmp .next
.apply:
    cmp byte [kind + rcx], '+'
    jne .sub
    add rax, [xs + rcx*8]
    jmp .next
.sub:
    mov r10, [xs + rcx*8]
    sub r10, rax
    mov rax, r10
.next:
    inc rcx
    jmp .loop
.done:
    ret

; ---------- partie 2 ----------
; tri rapide de S par borne basse, indices [rdi, rsi]
qsort:
    ; en fait un tri par tas (heap sort) croissant sur S, selon la borne basse
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r14, [pSlo]
    mov r15, [pShi]
    mov r13, rsi            ; dernier indice
    cmp r13, 1
    jl .hdone
    ; construction du tas : pour start = n/2 - 1 ... 0
    mov rax, r13
    inc rax                 ; n
    shr rax, 1
    dec rax                 ; start
.hbuild:
    cmp rax, 0
    jl .hextract
    mov rdi, rax            ; racine
    mov rsi, r13            ; fin
    call sift
    dec rax
    jmp .hbuild
.hextract:
    mov r12, r13            ; fin courante
.hext:
    cmp r12, 0
    jle .hdone
    ; échanger 0 et fin
    mov rcx, [r14]
    mov rdx, [r14 + r12*8]
    mov [r14], rdx
    mov [r14 + r12*8], rcx
    mov rcx, [r15]
    mov rdx, [r15 + r12*8]
    mov [r15], rdx
    mov [r15 + r12*8], rcx
    dec r12
    xor rdi, rdi
    mov rsi, r12
    call sift
    jmp .hext
.hdone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; sift down : rdi = racine, rsi = dernier indice inclus ; utilise rax, rcx, rdx, r8, r9, r10, r11
sift:
    mov r8, rdi
.sloop:
    lea r9, [r8*2 + 1]      ; enfant gauche
    cmp r9, rsi
    jg .sdone
    mov r10, r9             ; meilleur enfant
    lea r11, [r9 + 1]
    cmp r11, rsi
    jg .nobest
    mov rcx, [r14 + r11*8]
    cmp rcx, [r14 + r9*8]
    jle .nobest
    mov r10, r11
.nobest:
    mov rcx, [r14 + r10*8]
    cmp rcx, [r14 + r8*8]
    jle .sdone
    mov rdx, [r14 + r8*8]
    mov [r14 + r8*8], rcx
    mov [r14 + r10*8], rdx
    mov rcx, [r15 + r8*8]
    mov rdx, [r15 + r10*8]
    mov [r15 + r8*8], rdx
    mov [r15 + r10*8], rcx
    mov r8, r10
    jmp .sloop
.sdone:
    ret

; ajoute l'intervalle rax..rcx à S (si non vide)
emit:
    cmp rax, rcx
    jg .no
    mov r10, [m]
    mov r11, [pSlo]
    mov [r11 + r10*8], rax
    mov r11, [pShi]
    mov [r11 + r10*8], rcx
    inc r10
    mov [m], r10
.no:
    ret

part2:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov qword [n], 1
    mov rax, [pAlo]
    mov qword [rax], 2026
    mov rax, [pAhi]
    mov qword [rax], 2026
    mov rbx, [np]
    dec rbx                 ; i
.instr:
    cmp rbx, 0
    jl .count
    mov qword [m], 0
    movzx r12, byte [cop + rbx]
    mov r13, [xs + rbx*8]
    mov rbp, [ys + rbx*8]
    ; domaines
    test r12, r12
    jz .domdone
    cmp r12, '<'
    jne .domgt
    mov rax, NEGV
    mov [tlo_], rax
    lea rax, [rbp - 1]
    mov [thi_], rax
    mov [slo_], rbp
    mov rax, POSV
    mov [shi_], rax
    jmp .domdone
.domgt:
    lea rax, [rbp + 1]
    mov [tlo_], rax
    mov rax, POSV
    mov [thi_], rax
    mov rax, NEGV
    mov [slo_], rax
    mov [shi_], rbp
.domdone:
    xor r14, r14
.pre:
    cmp r14, [n]
    jge .skippart
    mov r10, [pAlo]
    mov r11, [pAhi]
    mov rax, [r10 + r14*8]
    mov rcx, [r11 + r14*8]
    cmp byte [kind + rbx], '+'
    jne .refl
    sub rax, r13
    sub rcx, r13
    jmp .clip
.refl:
    mov rdx, r13
    sub rdx, rcx            ; x - hi
    mov rcx, r13
    sub rcx, rax            ; x - lo
    mov rax, rdx
.clip:
    test r12, r12
    jz .emitpre
    cmp rax, [tlo_]
    jge .c2
    mov rax, [tlo_]
.c2:
    cmp rcx, [thi_]
    jle .emitpre
    mov rcx, [thi_]
.emitpre:
    call emit
    inc r14
    jmp .pre
.skippart:
    test r12, r12
    jz .normalize
    xor r14, r14
.sk:
    cmp r14, [n]
    jge .normalize
    mov r10, [pAlo]
    mov r11, [pAhi]
    mov rax, [r10 + r14*8]
    mov rcx, [r11 + r14*8]
    cmp rax, [slo_]
    jge .s2
    mov rax, [slo_]
.s2:
    cmp rcx, [shi_]
    jle .s3
    mov rcx, [shi_]
.s3:
    call emit
    inc r14
    jmp .sk
.normalize:
    ; retirer les vides déjà fait par emit ; trier S, fusionner dans A
    mov rdi, [m]
    cmp rdi, 1
    jle .nosort
    xor rdi, rdi
    mov rsi, [m]
    dec rsi
    call qsort
.nosort:
    xor r14, r14            ; j
    xor r15, r15            ; k
    mov r8, [pSlo]
    mov r9, [pShi]
    mov r10, [pAlo]
    mov r11, [pAhi]
.merge:
    cmp r14, [m]
    jge .merged
    mov rax, [r8 + r14*8]
    mov rcx, [r9 + r14*8]
    test r15, r15
    jz .newiv
    mov rdx, [r11 + r15*8 - 8]
    inc rdx
    cmp rax, rdx
    jg .newiv
    cmp rcx, [r11 + r15*8 - 8]
    jle .nextj
    mov [r11 + r15*8 - 8], rcx
    jmp .nextj
.newiv:
    mov [r10 + r15*8], rax
    mov [r11 + r15*8], rcx
    inc r15
.nextj:
    inc r14
    jmp .merge
.merged:
    mov [n], r15
    dec rbx
    jmp .instr
.count:
    xor rax, rax
    xor r14, r14
    mov r10, [pAlo]
    mov r11, [pAhi]
.cnt:
    cmp r14, [n]
    jge .cntdone
    mov rcx, [r10 + r14*8]
    mov rdx, [r11 + r14*8]
    mov rsi, NEGV
    cmp rcx, rsi
    jle .inf
    mov rsi, POSV
    cmp rdx, rsi
    jge .inf
    add rax, rdx
    sub rax, rcx
    inc rax
    inc r14
    jmp .cnt
.inf:
    mov rax, 1
    mov rdi, 2
    lea rsi, [msg_inf]
    mov rdx, msg_inf_len
    syscall
    mov rax, 60
    mov rdi, 1
    syscall
.cntdone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
