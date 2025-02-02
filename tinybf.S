; 
; (c)2025 Ira Parsons
; tinybf - a tiny brainf*ck interpreter for linux in x86_64 assembly
;

	BITS 64

	org 0x40000             

Elf64_Ehdr:
            db 0x7f, 'E', 'L', 'F'  
            db 2                    
            db 1                    
            db 1                    
            db 0                    
    times 8 db 0                    
            dw 2                    
            dw 0x3e                 
            dd 1                    
            dq _start               
            dq Elf64_Phdr - $$      
            dq 0                    
            dd 0                    
            dw 64                   
            dw 56                   
Elf64_Phdr: dd 1                    
            dd 1                    
            dq 0                                                                                   
            dq $$                                                                                  
            dq $$                                                                                  
            dq filelen                                                                             
            dq filelen                                                                             
            dq 0x1000                                                                              

_start:

    mov al, BYTE [rsp]  
    cmp al, 2
    jl .fail            

    mov rdi, [rsp+16]   
    mov al, 2           
    syscall             
    test rax, rax
    jl .fail            
    push rax            

    mov rdx, 2          
    xor rsi, rsi        
    mov rdi, rax        
    mov rax, 8          
    syscall             
    cmp rax, -1
    je .fail
    push rax            

    xor rdx, rdx        
    mov rax, 8          
    syscall             
    test rax, rax
    jl .fail

    xor r9, r9          
    mov r8, -1          
    mov r10, 34         
    mov rdx, 7          
    mov rsi, [rsp]      
    mov rdi, r9         
    mov rax, 9          
    syscall             
    test rax, rax
    jl .fail

    pop rdx             
    mov rsi, rax        
    pop rdi             
    push rsi            
    xor rax, rax        
    syscall             
    test rax, rax
    jl .fail

    pop rax             
    mov rcx, rax        
    xor bl, bl          
    mov rbp, rsp        
    dec rsp             
    mov r9, rsp         
    mov BYTE [rsp], bl  
    mov bl, BYTE [rax]  

.run:
    cmp bl, '>'         
    jne .r1
    dec rsp             
    cmp rsp, r9         
    jl .r0              
    jmp .run.loop       
.r0:
    dec r9              
    xor dl, dl
    mov BYTE [rsp], dl  
    jmp .run.loop
.r1:
    cmp bl, '<'         
    jne .r2
    mov r12, rbp
    sub r12, rsp
    cmp r12, 1          
    jle .run.loop       
    inc rsp             
    jmp .run.loop
.r2:
    cmp bl, '+'         
    jne .r3
    mov dl, BYTE [rsp]
    inc dl              
    mov BYTE [rsp], dl
    jmp .run.loop
.r3:
    cmp bl, '-'         
    jne .r4
    mov dl, BYTE [rsp]
    dec dl              
    mov BYTE [rsp], dl
    jmp .run.loop
.r4:
    cmp bl, '.'         
    jne .r5
    mov rsi, rsp        
    mov rsp, r9         
    dec rsp             
    push rsi            
    push rax            
    push rbx            
    push rcx            
    push r9             
    mov rdx, 1          
    mov rdi, 1          
    mov rax, 1          
    syscall             
    pop r9              
    pop rcx             
    pop rbx             
    pop rax             
    pop rsp             
    jmp .run.loop
.r5:
    cmp bl, ','         
    jne .r6
    xor dl, dl
    mov dl, BYTE [rsp]  
    mov rsi, rsp        
    mov rsp, r9         
    dec rsp             
    push rsi            
    push rax            
    push rbx            
    push rcx            
    push r9             
    push rdx            
    mov rdx, 1          
    xor rdi, rdi        
    mov rax, rdi        
    syscall             
    pop rdx             
    test rax, rax       
    jle .r51            
    jmp .r52            
.r51:
    mov BYTE [rsi], dl
.r52:                   
    pop r9              
    pop rcx             
    pop rbx             
    pop rax             
    pop rsp             
    jmp .run.loop
.r6:
    cmp bl, '['         
    jne .r7
    mov dl, BYTE [rsp]
    test dl, dl         
    jne .run.loop       
    mov r8, 1           
.r61:
    inc rax             
    mov dl, BYTE [rax]
    test dl, dl         
    je .fail            
    cmp dl, '['         
    je .r62             
    cmp dl, ']'         
    je .r63             
    jmp .r64
.r62:
    inc r8
    jmp .r64
.r63:
    dec r8              
.r64:
    test r8, r8         
    jne .r61            
    jmp .run.loop
.r7:
    cmp bl, ']'         
    jne .run.loop
    mov dl, BYTE [rsp]
    test dl, dl         
    je .run.loop        
    mov r8, 1           
.r71:
    dec rax             
    cmp rax, rcx        
    jl .fail            
    mov dl, BYTE [rax]
    cmp dl, ']'         
    je .r72             
    cmp dl, '['         
    je .r73             
    jmp .r74
.r72:
    inc r8
    jmp .r74
.r73:
    dec r8              
.r74:
    test r8, r8         
    jne .r71            
    jmp .run.loop
.run.loop:
    inc rax             
    mov bl, BYTE [rax]  
    test bl, bl         
    jne .run            

    xor rdi, rdi        
    jmp .exit

.fail:
    mov rdi, 1          
.exit:                  
    mov rax, 60         
    syscall             

filelen equ $ - $$
