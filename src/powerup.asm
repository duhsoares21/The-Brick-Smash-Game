bits 64
default rel

%include "../includes/ball.inc"
%include "../includes/ball_state_machine.inc"
%include "../includes/powerups.inc"

extern RandomRange

extern Resize_Paddle
extern default_paddle_blocks_quantity
extern paddle_current_blocks_quantity
extern paddle_rect

extern bottom_screen_limit
extern delta_time

extern ball_counter_animation
extern balls
extern total_balls

extern Initialize_Ball

global current_power
global previous_power
global active_extra_balls

global active_capsule_x1
global active_capsule_y1
global active_capsule_x2
global active_capsule_y2
global active_capsule_rad
global active_capsule_color

global PowerUps
global SpawnPowerup
global MovePowerUp

section .bss 

    ;CAPSULE
    active_capsule_x1 resd 1
    active_capsule_y1 resd 1
    active_capsule_x2 resd 1
    active_capsule_y2 resd 1
    active_capsule_rad resd 1
    active_capsule_color resb 4

section .data
    ball_counter dd 0
    active_extra_balls dd 0
    
    large_paddle_blocks_quantity dd 11

    generated_power dd POWER_NONE
    current_power dd POWER_NONE
    previous_power dd POWER_NONE
    minus_one dd -1.0
    zero dd 0.0
    fifty dd 50.0
    
    ;CAPSULE 
        
    rad dd 12.0
    capsule_speed dd 100.0
       
    ball_color:
        SDL_COLOR 255,140,0,255

    ball_color_glow:
        SDL_COLOR 255,180,50,255
        
    power_3_balls_capsule_color: SDL_COLOR 255,140,0,255
    power_sticky_paddle_capsule_color: SDL_COLOR 172, 146, 255,255
    power_large_paddle_capsule_color: SDL_COLOR 84, 145, 89,255

section .text

PowerUps:
    sub rsp, 8
        call State_Machine
    add rsp, 8
    ret

State_Machine:
    cmp dword [current_power], POWER_NONE
    je .check_none

    mov eax, [previous_power]

    cmp [current_power], eax
    je .end
        
    .check_powers:
        cmp dword [current_power], POWER_3_BALLS
        je Power_3_Balls_Proc

        cmp dword [current_power], POWER_STICKY_PADDLE
        je Power_Sticky_Paddle_Proc

        cmp dword [current_power], POWER_LARGE_PADDLE
        je Power_Large_Paddle_Proc

        jmp .end
        
    .check_none:
        cmp dword [previous_power], POWER_NONE
        jne .check_powers 
    
        push rbp
        mov rbp, rsp
        
        call Reset_Powers
        
        pop rbp
        
    .end:
        ret

Reset_Powers:
    push rbp
    mov rbp, rsp
    
    mov eax, [default_paddle_blocks_quantity]
    mov [paddle_current_blocks_quantity], eax

    call Resize_Paddle    
    
    mov dword [ball_counter], 0

    .ball_loop:       
        mov eax, dword [ball_counter]
        cmp eax, dword [total_balls]
        jge .end
                 
        lea r8, [balls]
        mov ecx, [ball_counter]
        imul ecx, BallDefinition_size
        
        cmp byte [r8 + rcx + BallDefinition.is_extra], 1
        je .deactivate_ball
        
        inc dword [ball_counter]
        
        jmp .ball_loop

        .deactivate_ball:
            inc dword [ball_counter]
            
            cmp byte [r8 + rcx + BallDefinition.is_active], 0
            je .ball_loop
             
            mov byte [r8 + rcx + BallDefinition.is_active], 0
            dec dword [active_extra_balls]
               
            jmp .ball_loop

    .end:
    mov dword [ball_counter_animation], 0
    mov dword [active_extra_balls], 0
    mov dword [total_balls], 1
    pop rbp
    ret

Power_3_Balls_Proc:

   push rbp
   mov rbp, rsp
   
   call Reset_Powers

    mov dword [previous_power], POWER_3_BALLS
    mov dword [ball_counter], 0

    .check_is_extra:

        mov eax, [total_balls]
        cmp [ball_counter], eax
        je .create_new_ball

        mov eax, [ball_counter]
        lea r8, [balls]
        imul eax, BallDefinition_size

        cmp byte [r8 + rax + BallDefinition.is_extra], 1
        je .check_is_active

        jmp .next_ball

    .check_is_active:
        mov eax, [ball_counter]
        lea r8, [balls]
        imul eax, BallDefinition_size

        cmp byte [r8 + rax + BallDefinition.is_active], 0
        je .reuse_ball

        jmp .next_ball

    .reuse_ball:
        mov eax, [ball_counter]
        lea r8, [balls]
        imul eax, BallDefinition_size

        movss xmm0, [r8 + BallDefinition.x]

        cmp dword [active_extra_balls], 0
        je .adds_fifty

        jmp .subs_fifty

        .adds_fifty:
            addss xmm0, [fifty]
            movss xmm3, [r8 + BallDefinition.direction_x]
            jmp .define_ball

        .subs_fifty:
            subss xmm0, [fifty]
            movss xmm3, [r8 + BallDefinition.direction_x]
            mulss xmm3, [minus_one]

        .define_ball:
            movss xmm1, [r8 + BallDefinition.y]
            movss xmm2, [r8 + BallDefinition.radius]

            movss xmm4, [r8 + BallDefinition.direction_y]
            movss xmm5, [r8 + BallDefinition.speed]

            movss [r8 + rax + BallDefinition.x], xmm0
            movss [r8 + rax + BallDefinition.y], xmm1
            movss [r8 + rax + BallDefinition.radius], xmm2
            movss [r8 + rax + BallDefinition.direction_x], xmm3
            movss [r8 + rax + BallDefinition.direction_y], xmm4
            movss [r8 + rax + BallDefinition.speed], xmm5
            movss xmm6, [zero]
            movss [r8 + rax + BallDefinition.offset], xmm6
            mov dword [r8 + rax + BallDefinition.state], BALL_STATE_FREE

            mov byte [r8 + rax + BallDefinition.is_extra], 1
            mov byte [r8 + rax + BallDefinition.is_active], 1

            inc dword [active_extra_balls]

            jmp .next_ball

    .create_new_ball:

        cmp dword [active_extra_balls], 2
        je .end

        cmp dword [total_balls], MAX_BALLS
        je .end

        lea r8, [balls]

        mov edi, [total_balls]

        movss xmm0, [r8 + BallDefinition.x]

        cmp dword [active_extra_balls], 0
        je .create_adds_fifty

        jmp .create_subs_fifty

        .create_adds_fifty:
            addss xmm0, [fifty]
            movss xmm3, [r8 + BallDefinition.direction_x]
            jmp .create_define_ball

        .create_subs_fifty:
            subss xmm0, [fifty]
            movss xmm3, [r8 + BallDefinition.direction_x]
            mulss xmm3, [minus_one]

        .create_define_ball:
            movss xmm1, [r8 + BallDefinition.y]
            movss xmm2, [r8 + BallDefinition.radius]
            movss xmm4, [r8 + BallDefinition.direction_y]
            movss xmm5, [r8 + BallDefinition.speed]
            movss xmm6, [zero]

            mov esi, BALL_STATE_FREE
            mov edx, 0

            lea rcx, [ball_color]
            lea r8, [ball_color_glow]
            mov r9b, 1
            
            sub rbp, 8
                mov byte [rbp+8], 1
                call Initialize_Ball
            add rbp, 8

            inc dword [active_extra_balls]
            jmp .create_new_ball

    .next_ball:
       inc dword [ball_counter]
       jmp .check_is_extra
       
    .end:
        pop rbp
        ret

Power_Sticky_Paddle_Proc:
    
    push rbp
    mov rbp, rsp

    call Reset_Powers
    
    mov dword [previous_power], POWER_STICKY_PADDLE

    mov eax, [default_paddle_blocks_quantity]
    mov [paddle_current_blocks_quantity], eax

    call Resize_Paddle
    
    pop rbp
    ret

Power_Large_Paddle_Proc:

    push rbp
    mov rbp, rsp

    call Reset_Powers
    
    mov dword [previous_power], POWER_LARGE_PADDLE

    mov eax, [large_paddle_blocks_quantity]
    mov [paddle_current_blocks_quantity], eax

    call Resize_Paddle
    
    pop rbp
    
    ret
        
SpawnPowerup:
    push rbp 
    mov rbp, rsp

    movss xmm5, [zero]
    ucomiss xmm5, dword [active_capsule_y1]
    jne .end

    ;mov rdi, 2
    ;call RandomRange
    
    ;cmp eax, 0
    ;je .end

    ;mov rdi, 3
    ;call RandomRange

    ;cmp eax, 2
    ;jg .end

    ;inc eax
    
    mov eax, POWER_3_BALLS

    cmp eax, POWER_3_BALLS
    je .color_3_balls

    cmp eax, POWER_STICKY_PADDLE
    je .color_sticky_paddle

    cmp eax, POWER_LARGE_PADDLE
    je .color_large_paddle

    jmp .end

    .color_3_balls:
        mov eax, [power_3_balls_capsule_color]
        mov dword [generated_power], POWER_3_BALLS
        
        jmp .define_capsule

    .color_sticky_paddle:
        mov eax, [power_sticky_paddle_capsule_color]
        mov dword [generated_power], POWER_STICKY_PADDLE
        
        jmp .define_capsule

    .color_large_paddle:
        mov eax, [power_large_paddle_capsule_color]
        mov dword [generated_power], POWER_LARGE_PADDLE

    .define_capsule:
        movss dword [active_capsule_x1], xmm0
        movss dword [active_capsule_y1], xmm1
        movss dword [active_capsule_x2], xmm2
        movss dword [active_capsule_y2], xmm3

        movss xmm4, [rad]
        movss dword [active_capsule_rad], xmm4

        mov dword [active_capsule_color], eax
    
    .end:  
        pop rbp
        ret
    
MovePowerUp:

    movss xmm5, [zero]
    ucomiss xmm5, dword [active_capsule_y1]
    je .end

    ;Update Capsule Position
    movss xmm0, [capsule_speed]
    mulss xmm0, [delta_time]
    
    movss xmm1, dword [active_capsule_y1]
    addss xmm1, xmm0
    
    movss dword [active_capsule_y1], xmm1
    
    movss xmm1, dword [active_capsule_y2]
    addss xmm1, xmm0
    
    movss dword [active_capsule_y2], xmm1

    ;Check if capsule passed screen bottom
    movss xmm1, dword [active_capsule_y1]

    ucomiss xmm1, [bottom_screen_limit]
    ja .destroy_capsule

    ;Start paddle collision checks
    movss xmm1, dword [active_capsule_y2]
    movss xmm0, [paddle_rect + SDL_FRect.y]

    ;Verifica que a capsula se encontra acima da linha superior do paddle
    ucomiss xmm1, xmm0
    jae .check_x1
    
    jmp .end
    
    .check_x1:
        movss xmm0, dword [active_capsule_x1]
        movss xmm1, dword [active_capsule_x2]
        
        ;Verifica se o lado esquerdo da capsula está em uma posição menor que o lado direito do paddle
        movss xmm2, [paddle_rect + SDL_FRect.w]
        addss xmm2, [paddle_rect + SDL_FRect.x]
        
        ucomiss xmm0, xmm2
        jbe .check_x2
        
        jmp .end
    
    .check_x2:    
        ;Verifica se o lado direito da capsula está em uma posição maior que o lado esquerdo do paddle
        ucomiss xmm1, [paddle_rect + SDL_FRect.x]
        jae .hit_paddle
        
        jmp .end

    ;A capsula colidiu com o paddle        
    .hit_paddle:
        mov eax, [generated_power]
        mov [current_power], eax

    .destroy_capsule:
        movss xmm0, [zero]
        movss [active_capsule_x1], xmm0
        movss [active_capsule_y1], xmm0
        movss [active_capsule_x2], xmm0
        movss [active_capsule_y2], xmm0
        movss [active_capsule_rad], xmm0
        movss [active_capsule_color], xmm0
    
    .end:
    ret
