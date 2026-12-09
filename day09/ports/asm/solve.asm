; AoC 2026 jour 9 -- Peaceful Parlor, assembleur x86-64 NASM, Linux, sans libc.
; Usage : ./solve <fichier>  -> partie 1 puis partie 2.
; Même algorithme que best.py et ../c/solve.c : arêtes 2p = p–(p+1) (droite), 2p+1 = p–(p+C) (bas),
; st[e] : -1 inconnue, 0 coupée, 1 posée. P1 : règle « exactement 2 sur 4 » jusqu'au point fixe.
; P2 : idem + anti-boucle prématurée (fin[] = autre bout de chaque chemin) + recherche avec retour
; arrière par journal (tr, ftr) et pile de décisions explicite.
; Limites : fichier ≤ 1 Mio, grille ≤ 65 536 cases (256 × 256 par ex.).

%define MAXN 65536
%define MAXE (2*MAXN)

section .data
default_path: db "input.txt", 0
costtab:  db 0,0,0,11,0,2,5,0,0,13,3,0,7,0,0,0     ; masque haut=1 droite=2 bas=4 gauche=8

section .bss
buf:      resb 1<<20
grid:     resb MAXN
st:       resb MAXE
shapetab: resb 256
inc:      resd 4*MAXN
fin:      resd MAXN
q:        resd MAXE+8
tr:       resd MAXE+8
ftr:      resd 2*(MAXE+8)
decs:     resd 5*(MAXE+2)          ; arête, valeur essayée, marque tr, marque ftr, non
outbuf:   resb 64
vR:       resd 1
vC:       resd 1
vN:       resd 1
vNCELL:   resd 1
vQN:      resd 1
vTRN:     resd 1
vFTRN:    resd 1
vNON:     resd 1
vLOOP:    resd 1
fsize:    resq 1
rep1:     resq 1

section .text
global _start

; setv : edi = arête, esi = valeur. Détruit eax, ecx.
%macro SETV 0
    mov byte [st+rdi], sil
    mov eax, [vQN]
    mov [q+rax*4], edi
    inc eax
    mov [vQN], eax
    mov ecx, [vTRN]
    mov [tr+rcx*4], edi
    inc ecx
    mov [vTRN], ecx
%endmacro

_start:
    mov rdi, default_path
    cmp qword [rsp], 2
    jl .open
    mov rdi, [rsp+16]
.open:
    mov eax, 2                    ; open
    xor esi, esi
    syscall
    test rax, rax
    js .err
    mov r12, rax
    xor r13, r13                  ; octets lus
.rd:
    mov eax, 0                    ; read
    mov rdi, r12
    lea rsi, [buf+r13]
    mov rdx, (1<<20)-1
    sub rdx, r13
    jz .rdone
    syscall
    test rax, rax
    js .err
    jz .rdone
    add r13, rax
    jmp .rd
.rdone:
    mov [fsize], r13
    mov eax, 3                    ; close
    mov rdi, r12
    syscall

    ; table des formes
    mov byte [shapetab+'|'], 5
    mov byte [shapetab+'-'], 10
    mov byte [shapetab+'F'], 6
    mov byte [shapetab+'7'], 12
    mov byte [shapetab+'L'], 3
    mov byte [shapetab+'J'], 9

    ; passe 1 : R et C (lignes non vides, \r ignoré)
    xor ecx, ecx                  ; i
    xor edx, edx                  ; longueur courante
    xor r8d, r8d                  ; R
    xor r9d, r9d                  ; C
.p1:
    cmp rcx, r13
    jge .p1end
    mov al, [buf+rcx]
    inc rcx
    cmp al, 13
    je .p1
    cmp al, 10
    je .p1nl
    inc edx
    jmp .p1
.p1nl:
    test edx, edx
    jz .p1z
    inc r8d
    cmp edx, r9d
    cmovg r9d, edx
.p1z:
    xor edx, edx
    jmp .p1
.p1end:
    test edx, edx
    jz .p1done
    inc r8d
    cmp edx, r9d
    cmovg r9d, edx
.p1done:
    mov [vR], r8d
    mov [vC], r9d
    mov eax, r8d
    imul eax, r9d
    mov [vN], eax
    cmp eax, MAXN
    jg .err
    ; remplit de '#'
    mov ecx, eax
    lea rdi, [grid]
    mov al, '#'
    rep stosb
    ; passe 2 : copie
    xor ecx, ecx                  ; i
    xor r10d, r10d                ; r
    xor r11d, r11d                ; c
.p2:
    cmp rcx, r13
    jge .p2end
    mov al, [buf+rcx]
    inc rcx
    cmp al, 13
    je .p2
    cmp al, 10
    je .p2nl
    mov edx, r10d
    imul edx, r9d
    add edx, r11d
    mov [grid+rdx], al
    inc r11d
    jmp .p2
.p2nl:
    test r11d, r11d
    jz .p2
    inc r10d
    xor r11d, r11d
    jmp .p2
.p2end:
    ; NCELL et arêtes incidentes
    xor ecx, ecx                  ; p
    xor ebx, ebx                  ; NCELL
.ic:
    cmp ecx, [vN]
    jge .icend
    cmp byte [grid+rcx], '#'
    je .ic1
    inc ebx
.ic1:
    mov eax, ecx
    xor edx, edx
    div dword [vC]                ; eax = r, edx = c
    mov esi, ecx
    shl rsi, 4
    add rsi, inc
    ; haut
    mov dword [rsi], -1
    test eax, eax
    jz .ic2
    mov edi, ecx
    sub edi, [vC]
    lea edi, [rdi*2+1]
    mov [rsi], edi
.ic2:                             ; droite
    mov dword [rsi+4], -1
    mov edi, [vC]
    dec edi
    cmp edx, edi
    jge .ic3
    lea edi, [rcx*2]
    mov [rsi+4], edi
.ic3:                             ; bas
    mov dword [rsi+8], -1
    mov edi, [vR]
    dec edi
    cmp eax, edi
    jge .ic4
    lea edi, [rcx*2+1]
    mov [rsi+8], edi
.ic4:                             ; gauche
    mov dword [rsi+12], -1
    test edx, edx
    jz .ic5
    lea edi, [rcx*2-2]
    mov [rsi+12], edi
.ic5:
    inc ecx
    jmp .ic
.icend:
    mov [vNCELL], ebx

    ; partie 1
    mov dword [vLOOP], 0
    call init
    test eax, eax
    jz .p1bad
    call propagate
    test eax, eax
    jz .p1bad
    mov edi, 1
    call score
    jmp .p1ok
.p1bad:
    mov rax, -1
.p1ok:
    mov [rep1], rax

    ; partie 2
    mov dword [vLOOP], 1
    call init
    test eax, eax
    jz .p2bad
    call propagate
    mov ebx, eax                  ; ok
    xor r12d, r12d                ; profondeur
    xor r13d, r13d                ; scan
    mov r14d, [vN]
    shl r14d, 1                   ; 2N
.top:
    test ebx, ebx
    jz .back
.sc:
    cmp r13d, r14d
    jge .done
    cmp byte [st+r13], 0
    jl .found
    inc r13d
    jmp .sc
.found:
    imul eax, r12d, 20
    lea r15, [decs+rax]
    mov [r15], r13d
    mov dword [r15+4], 1
    mov eax, [vTRN]
    mov [r15+8], eax
    mov eax, [vFTRN]
    mov [r15+12], eax
    mov eax, [vNON]
    mov [r15+16], eax
    inc r12d
    mov edi, r13d
    mov esi, 1
    SETV
    call propagate
    mov ebx, eax
    jmp .top
.back:
    test r12d, r12d
    jz .p2bad
    lea eax, [r12-1]
    imul eax, eax, 20
    lea r15, [decs+rax]
    cmp dword [r15+4], 0
    jne .have
    dec r12d
    jmp .back
.have:
    mov dword [r15+4], 0
.u1:
    mov eax, [vTRN]
    cmp eax, [r15+8]
    jle .u2
    dec eax
    mov [vTRN], eax
    mov ecx, [tr+rax*4]
    mov byte [st+rcx], -1
    jmp .u1
.u2:
    mov eax, [vFTRN]
    cmp eax, [r15+12]
    jle .u3
    dec eax
    mov [vFTRN], eax
    mov ecx, [ftr+rax*8]
    mov edx, [ftr+rax*8+4]
    mov [fin+rcx*4], edx
    jmp .u2
.u3:
    mov eax, [r15+16]
    mov [vNON], eax
    mov dword [vQN], 0
    mov r13d, [r15]
    mov edi, r13d
    xor esi, esi
    SETV
    call propagate
    mov ebx, eax
    jmp .top
.done:
    xor edi, edi
    call score
    jmp .p2ok
.p2bad:
    mov rax, -1
.p2ok:
    mov rbx, rax
    mov rax, [rep1]
    call print_i64
    mov rax, rbx
    call print_i64
    mov eax, 60
    xor edi, edi
    syscall
.err:
    mov eax, 60
    mov edi, 1
    syscall

; ---------------------------------------------------------------------------
; cell : edi = case p. eax = 1 si cohérent, 0 si contradiction. Règle « exactement 2 sur 4 ».
cell:
    cmp byte [grid+rdi], '#'
    je .ok
    push rbx
    push r12
    mov r12, rdi
    shl r12, 4
    add r12, inc
    xor r8d, r8d                  ; posées
    xor r9d, r9d                  ; inconnues
    xor ebx, ebx
.cnt:
    movsxd rax, dword [r12+rbx*4]
    test rax, rax
    js .cn
    movsx edx, byte [st+rax]
    cmp edx, 1
    jne .cu
    inc r8d
    jmp .cn
.cu:
    test edx, edx
    jns .cn
    inc r9d
.cn:
    inc ebx
    cmp ebx, 4
    jl .cnt
    cmp r8d, 2
    jg .bad
    lea eax, [r8+r9]
    cmp eax, 2
    jl .bad
    test r9d, r9d
    jz .good
    xor esi, esi                  ; valeur à poser
    cmp r8d, 2
    je .fix
    cmp eax, 2
    jne .good
    mov esi, 1
.fix:
    xor ebx, ebx
.fl:
    movsxd rdi, dword [r12+rbx*4]
    test rdi, rdi
    js .fn
    cmp byte [st+rdi], 0
    jge .fn
    SETV
.fn:
    inc ebx
    cmp ebx, 4
    jl .fl
.good:
    pop r12
    pop rbx
.ok:
    mov eax, 1
    ret
.bad:
    pop r12
    pop rbx
    xor eax, eax
    ret

; setfin : edi = i, esi = v (ancienne valeur au journal). Détruit eax, ecx.
setfin:
    mov eax, [vFTRN]
    mov [ftr+rax*8], edi
    mov ecx, [fin+rdi*4]
    mov [ftr+rax*8+4], ecx
    inc eax
    mov [vFTRN], eax
    mov [fin+rdi*4], esi
    ret

; propagate : vide la file. eax = 1 si cohérent, 0 sinon (file remise à zéro).
propagate:
    push rbx
    push r12
    push r13
    push r14
    push r15
.loop:
    mov eax, [vQN]
    test eax, eax
    jz .true
    dec eax
    mov [vQN], eax
    mov ebx, [q+rax*4]            ; e
    mov r12d, ebx
    shr r12d, 1                   ; a
    lea r13d, [r12+1]             ; b (droite)
    test ebx, 1
    jz .hz
    mov r13d, r12d
    add r13d, [vC]                ; b (bas)
.hz:
    cmp dword [vLOOP], 0
    je .cells
    cmp byte [st+rbx], 1
    jne .cells
    inc dword [vNON]
    mov r14d, [fin+r12*4]         ; ea
    mov r15d, [fin+r13*4]         ; eb
    cmp r14d, r13d
    jne .merge
    mov eax, [vNON]
    cmp eax, [vNCELL]
    jne .fail
    jmp .cells
.merge:
    mov edi, r14d
    mov esi, r15d
    call setfin
    mov edi, r15d
    mov esi, r14d
    call setfin
    mov eax, [vNON]
    mov ecx, [vNCELL]
    dec ecx
    cmp eax, ecx
    jge .cells
    mov eax, r15d
    sub eax, r14d                 ; d = eb - ea
    cmp eax, 1
    jne .d2
    lea edi, [r14*2]
    jmp .dch
.d2:
    cmp eax, -1
    jne .d3
    lea edi, [r15*2]
    jmp .dch
.d3:
    cmp eax, [vC]
    jne .d4
    lea edi, [r14*2+1]
    jmp .dch
.d4:
    neg eax
    cmp eax, [vC]
    jne .cells
    lea edi, [r15*2+1]
.dch:
    cmp byte [st+rdi], 0
    jge .cells
    xor esi, esi
    SETV
.cells:
    mov edi, r12d
    call cell
    test eax, eax
    jz .fail
    mov edi, r13d
    call cell
    test eax, eax
    jz .fail
    jmp .loop
.fail:
    mov dword [vQN], 0
    xor eax, eax
    jmp .out
.true:
    mov eax, 1
.out:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; init : arêtes forcées + file de départ. eax = 1 si cohérent.
init:
    push rbx
    push r12
    xor eax, eax
    mov [vQN], eax
    mov [vTRN], eax
    mov [vFTRN], eax
    mov [vNON], eax
    mov ecx, [vN]
    shl ecx, 1
    lea rdi, [st]
    rep stosb                     ; al = 0
    xor ebx, ebx                  ; p
.i1:
    cmp ebx, [vN]
    jge .i1e
    mov [fin+rbx*4], ebx
    xor ecx, ecx
    mov r11d, ebx
    shl r11, 4
.i1k:
    movsxd rax, dword [inc+r11+rcx*4]
    test rax, rax
    js .i1n
    mov byte [st+rax], -1
.i1n:
    inc ecx
    cmp ecx, 4
    jl .i1k
    inc ebx
    jmp .i1
.i1e:
    xor ebx, ebx
.i2:
    cmp ebx, [vN]
    jge .i2e
    cmp byte [grid+rbx], '#'
    jne .i2n
    xor ecx, ecx
    mov r11d, ebx
    shl r11, 4
.i2k:
    movsxd rax, dword [inc+r11+rcx*4]
    test rax, rax
    js .i2kn
    mov byte [st+rax], 0
.i2kn:
    inc ecx
    cmp ecx, 4
    jl .i2k
.i2n:
    inc ebx
    jmp .i2
.i2e:
    xor ebx, ebx
.i3:
    cmp ebx, [vN]
    jge .i3e
    movzx eax, byte [grid+rbx]
    movzx r8d, byte [shapetab+rax] ; m
    test r8d, r8d
    jz .i3n
    xor ecx, ecx
    mov r11d, ebx
    shl r11, 4
.i3k:
    mov r9d, r8d
    shr r9d, cl
    and r9d, 1                    ; w
    movsxd rax, dword [inc+r11+rcx*4]
    test rax, rax
    jns .i3in
    test r9d, r9d
    jnz .bad
    jmp .i3kn
.i3in:
    movsx edx, byte [st+rax]
    test edx, edx
    jns .i3set
    mov [st+rax], r9b
    jmp .i3kn
.i3set:
    cmp edx, r9d
    jne .bad
.i3kn:
    inc ecx
    cmp ecx, 4
    jl .i3k
.i3n:
    inc ebx
    jmp .i3
.i3e:
    ; file de départ : arêtes droite/bas déjà fixées
    xor ebx, ebx
.i4:
    cmp ebx, [vN]
    jge .i4e
    mov ecx, 1
    mov r11d, ebx
    shl r11, 4
.i4k:
    movsxd rax, dword [inc+r11+rcx*4]
    test rax, rax
    js .i4n
    cmp byte [st+rax], 0
    jl .i4n
    mov edx, [vQN]
    mov [q+rdx*4], eax
    inc edx
    mov [vQN], edx
.i4n:
    inc ecx
    cmp ecx, 3
    jl .i4k
    inc ebx
    jmp .i4
.i4e:
    xor ebx, ebx
.i5:
    cmp ebx, [vN]
    jge .i5e
    mov edi, ebx
    call cell
    test eax, eax
    jz .bad
    inc ebx
    jmp .i5
.i5e:
    mov eax, 1
    pop r12
    pop rbx
    ret
.bad:
    xor eax, eax
    pop r12
    pop rbx
    ret

; score : edi = 1 → seulement les cases connues ; 0 → toutes (sinon -1). rax = total.
score:
    push rbx
    push r12
    mov r12d, edi
    xor r8, r8                    ; total
    xor ebx, ebx                  ; p
.s1:
    cmp ebx, [vN]
    jge .se
    cmp byte [grid+rbx], '#'
    je .sn
    xor r9d, r9d                  ; masque
    xor ecx, ecx
    mov r11d, ebx
    shl r11, 4
.sk:
    movsxd rax, dword [inc+r11+rcx*4]
    test rax, rax
    js .skn
    cmp byte [st+rax], 1
    jne .skn
    mov edx, 1
    shl edx, cl
    or r9d, edx
.skn:
    inc ecx
    cmp ecx, 4
    jl .sk
    movzx r10d, byte [costtab+r9]
    test r10d, r10d
    jnz .sadd
    test r12d, r12d
    jnz .sn
    mov rax, -1
    jmp .sret
.sadd:
    mov eax, ebx
    xor edx, edx
    div dword [vC]                ; eax = r, edx = c
    imul rdx, rdx, 1000
    lea rax, [rax+rdx+1]
    imul rax, r10
    add r8, rax
.sn:
    inc ebx
    jmp .s1
.se:
    mov rax, r8
.sret:
    pop r12
    pop rbx
    ret

; print_i64 : rax = entier signé, écrit en décimal + \n. Détruit rcx, rdx, rsi, rdi, r8.
print_i64:
    lea rsi, [outbuf+63]
    mov byte [rsi], 10
    xor r8d, r8d
    test rax, rax
    jns .pp
    neg rax
    mov r8d, 1
.pp:
    mov rcx, 10
.pl:
    xor edx, edx
    div rcx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test rax, rax
    jnz .pl
    test r8d, r8d
    jz .pw
    dec rsi
    mov byte [rsi], '-'
.pw:
    lea rdx, [outbuf+64]
    sub rdx, rsi
    mov eax, 1
    mov edi, 1
    syscall
    ret
