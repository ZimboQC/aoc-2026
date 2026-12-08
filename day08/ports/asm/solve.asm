; Jour 8 — Word Pass, port assembleur x86-64 (NASM, Linux, sans libc).
; Même algorithme que best.py : la chaîne n'est jamais construite. Pour la lettre d'index p ≥ L0 :
;   q = p − L0 ; k = (isqrt(8q+1) − 1)/2 + 1 (étape qui l'a écrite) ; j = p − (L0 + (k−1)k/2) ;
;   p ← 2k − 2 − j ; on recommence jusqu'à p < L0, puis on lit seed[p].
; isqrt : sqrtsd (double) puis correction entière ±1 (8q+1 ≈ 8e14 < 2^53, donc l'estimation est
; déjà presque exacte). Tout est en entiers 64 bits.
; Usage : ./solve input.txt     (fichier ≤ 64 Kio, seed ≤ 255 lettres, mot de passe ≤ 255 lettres)
        global _start
        section .bss
buf:    resb 65536
outb:   resb 1024
        section .data
offset: dq 100000000000000
        section .text

; rdi = adresse du texte (après ':') → rax = entier, rdi = après le nombre
parse_int:
        xor eax, eax
.sk:    movzx ecx, byte [rdi]
        cmp cl, ' '
        jne .dg
        inc rdi
        jmp .sk
.dg:    movzx ecx, byte [rdi]
        sub ecx, '0'
        cmp ecx, 9
        ja .done
        imul rax, rax, 10
        add rax, rcx
        inc rdi
        jmp .dg
.done:  ret

; rdi = adresse → avance jusqu'après le prochain ':'
to_colon:
.l:     mov al, [rdi]
        inc rdi
        cmp al, ':'
        jne .l
        ret

; entrée : rax = p ; r12 = seed, r13 = L0 → al = lettre
letter:
.loop:  cmp rax, r13
        jb .seed
        mov rbx, rax                ; rbx = p
        sub rax, r13                ; q
        lea rcx, [rax*8+1]          ; x = 8q + 1
        cvtsi2sd xmm0, rcx
        sqrtsd xmm0, xmm0
        cvttsd2si rdx, xmm0         ; r ≈ isqrt(x)
.dn:    mov rax, rdx
        imul rax, rdx
        cmp rax, rcx
        jbe .up
        dec rdx
        jmp .dn
.up:    lea rax, [rdx+1]
        imul rax, rax
        cmp rax, rcx
        ja .ok
        inc rdx
        jmp .up
.ok:    dec rdx
        shr rdx, 1
        inc rdx                     ; k
        lea rax, [rdx-1]
        imul rax, rdx
        shr rax, 1                  ; (k−1)k/2
        add rax, r13                ; T(k−1)
        sub rbx, rax                ; j = p − T(k−1)
        lea rax, [rdx*2-2]
        sub rax, rbx                ; p = 2k − 2 − j
        jmp .loop
.seed:  mov al, [r12+rax]
        ret

_start:
        mov rdi, [rsp+16]           ; argv[1]
        test rdi, rdi
        jz fail
        mov eax, 2                  ; open
        xor esi, esi
        syscall
        test rax, rax
        js fail
        mov r15, rax
        xor r14, r14                ; octets lus
.rd:    mov eax, 0                  ; read
        mov rdi, r15
        lea rsi, [buf+r14]
        mov edx, 65535
        sub rdx, r14
        jz .eof
        syscall
        test rax, rax
        jle .eof
        add r14, rax
        jmp .rd
.eof:   mov byte [buf+r14], 0
        ; ligne 1 : seed
        lea rdi, [buf]
        call to_colon
.sp:    cmp byte [rdi], ' '
        jne .sd
        inc rdi
        jmp .sp
.sd:    mov r12, rdi                ; r12 = début du seed
.sl:    mov al, [rdi]
        cmp al, 'a'
        jb .se
        cmp al, 'z'
        ja .se
        inc rdi
        jmp .sl
.se:    mov r13, rdi
        sub r13, r12                ; r13 = L0
        call to_colon
        call parse_int
        mov r14, rax                ; r14 = départ
        call to_colon
        call parse_int
        mov r15, rax                ; r15 = longueur
        lea rdi, [outb]             ; rdi = pointeur de sortie
        xor ebp, ebp                ; partie (0, 1)
.part:  mov r8, r14
        dec r8                      ; base = départ − 1
        test ebp, ebp
        jz .nb
        add r8, [offset]
.nb:    xor r9, r9                  ; i
.ch:    cmp r9, r15
        jae .eol
        lea rax, [r8+r9]
        call letter
        mov [rdi], al
        inc rdi
        inc r9
        jmp .ch
.eol:   mov byte [rdi], 10
        inc rdi
        inc ebp
        cmp ebp, 2
        jb .part
        lea rsi, [outb]
        mov rdx, rdi
        sub rdx, rsi
        mov eax, 1                  ; write(1, outb, len)
        mov edi, 1
        syscall
        mov eax, 60
        xor edi, edi
        syscall
fail:   mov eax, 60
        mov edi, 1
        syscall
