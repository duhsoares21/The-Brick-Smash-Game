bits 64
default rel

%include "../includes/ball.inc"

extern balls
extern total_balls

global Ball_Animation

section .data
    animation_counter dd 0
    ball_animation_duration dd 25
    ball_counter dd 0

section .text

Ball_Animation:
    mov eax, [total_balls]
    cmp [ball_counter], eax

    je .loop_end

    jmp .proceed

    .loop_end:
        mov dword [ball_counter], 0

    .proceed:
        lea r8, [balls]
        mov ecx, [ball_counter]
        imul ecx, BallDefinition_size

        cmp dword [r8 + rcx + BallDefinition.collision], 0
        je .end

        inc dword [animation_counter]
        mov eax, [animation_counter]
                
        cmp eax, [ball_animation_duration]
        je .reset

        jmp .end

    .reset:
        lea r8, [balls]
        mov ecx, [ball_counter]
        imul ecx, BallDefinition_size
        
        mov dword [r8 + rcx + BallDefinition.collision], 0
        mov dword [animation_counter], 0

    .end:
       mov eax, [ball_counter]
       inc eax
       mov dword [ball_counter], eax
       ret