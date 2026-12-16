bits 64
default rel

extern create_window

global main
global current_state

section .data
    current_state dd 1

section .text

main:
    push rbp
    mov rbp, rsp
                                                                                                                                          
    push rsi                                                                                                                                                    
    push rdi                                                                                                                                                    
    sub rsp, 160                                                                                                                             
    movdqa [rsp +   0], xmm6                                                                                                                                    
    movdqa [rsp +  16], xmm7                                                                                                                                    
    movdqa [rsp +  32], xmm8                                                                                                                                    
    movdqa [rsp +  48], xmm9                                                                                                                                    
    movdqa [rsp +  64], xmm10                                                                                                                                   
    movdqa [rsp +  80], xmm11                                                                                                                                   
    movdqa [rsp +  96], xmm12                                                                                                                                   
    movdqa [rsp + 112], xmm13                                                                                                                                   
    movdqa [rsp + 128], xmm14                                                                                                                                   
    movdqa [rsp + 144], xmm15      

    call create_window

    movdqa xmm6,  [rsp +   0]                                                                                                                                   
    movdqa xmm7,  [rsp +  16]                                                                                                                                   
    movdqa xmm8,  [rsp +  32]                                                                                                                                   
    movdqa xmm9,  [rsp +  48]                                                                                                                                   
    movdqa xmm10, [rsp +  64]                                                                                                                                   
    movdqa xmm11, [rsp +  80]                                                                                                                                   
    movdqa xmm12, [rsp +  96]                                                                                                                                   
    movdqa xmm13, [rsp + 112]                                                                                                                                   
    movdqa xmm14, [rsp + 128]                                                                                                                                   
    movdqa xmm15, [rsp + 144]                                                                                                                                   
    add rsp, 160                                                                                                                                                
    pop rdi                                                                                                                                                     
    pop rsi  

    xor rax, rax
    pop rbp

    ret