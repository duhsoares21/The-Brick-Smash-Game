bits 64
default rel

%include "../includes/SDL_structs.inc"
%include "../includes/ball.inc"
%include "../includes/ball_state_machine.inc"
%include "../includes/state_machine.inc"
%include "../includes/input.inc"
%include "../includes/powerups.inc"

%ifdef WIN32
    extern SDL_GetKeyboardState_sysv

    %define SDL_GetKeyboardState          SDL_GetKeyboardState_sysv
%else
    extern SDL_GetKeyboardState
%endif

extern set_state
extern state_machine
extern current_state

extern current_power

extern paddle_rect

extern speed
extern delta_time
extern left_screen_limit
extern right_screen_limit

extern balls
extern total_balls
extern Set_Ball_State

global input
global Process_SDL_Event

section .bss
    ball_counter resd 1    

section .text

Process_SDL_Event:
    push rbp 
    mov rbp, rsp
    
    cmp dword [rdi], SDL_KEYDOWN
    jne .done

    cmp byte [rdi + SDL_KEY_REPEAT], 0
    jne .done

    cmp dword [rdi + SDL_KEY_TYPE], SDL_SCANCODE_RETURN
    je .enter
    
    cmp dword [rdi + SDL_KEY_TYPE], SDL_SCANCODE_SPACE
    je .space
    
    cmp dword [rdi + SDL_KEY_TYPE], SDL_SCANCODE_ESCAPE
    je .escape

    jmp .done

    .enter:
        call Handle_Enter
        jmp .done
        
    .space:
        call Handle_Space
        jmp .done
        
    .escape:
        call Handle_Escape

    .done:
        pop rbp
        ret

input:    
    push rbp
    mov rbp, rsp
            
    xor edi, edi
    call SDL_GetKeyboardState

    cmp byte [rax + SDL_SCANCODE_LEFT], 0
    jne .left_pressed

    cmp byte [rax + SDL_SCANCODE_RIGHT], 0
    jne .right_pressed

    cmp byte [rax + SDL_SCANCODE_1], 0
    jne .one_pressed

    cmp byte [rax + SDL_SCANCODE_2], 0
    jne .two_pressed

    cmp byte [rax + SDL_SCANCODE_3], 0
    jne .three_pressed
    
    jmp .done
    
    .left_pressed:
        cmp dword [current_state], STATE_IN_GAME
        je .left_pressed_in_game

        jmp .done

        .left_pressed_in_game:
            movss xmm1, [speed]
            mulss xmm1, [delta_time]

            movss xmm0, [paddle_rect + SDL_FRect.x]
            subss xmm0, xmm1

            ucomiss xmm0, [left_screen_limit]
            jae .left_pressed_save_position

            movss xmm0, [left_screen_limit]

        .left_pressed_save_position:
            movss [paddle_rect + SDL_FRect.x], xmm0

            jbe .done

            movss xmm1, [speed]
            mulss xmm1, [delta_time]

            movss xmm0, [paddle_rect + SDL_FRect.x]
            subss xmm0, xmm1
            movss [paddle_rect + SDL_FRect.x], xmm0
            
            jmp .done
            
.right_pressed:    
    cmp dword [current_state], STATE_IN_GAME
    je .right_pressed_in_game

    jmp .done

    .right_pressed_in_game:
        movss xmm1, [speed]
        mulss xmm1, [delta_time]

        movss xmm0, [paddle_rect + SDL_FRect.x]
        addss xmm0, xmm1

        movss xmm1, [right_screen_limit]
        subss xmm1, [paddle_rect + SDL_FRect.w]

        ucomiss xmm0, xmm1
        jbe .right_pressed_save_position

        movss xmm0, xmm1

        .right_pressed_save_position:
            movss [paddle_rect + SDL_FRect.x], xmm0

        jae .done

        movss xmm1, [speed]
        mulss xmm1, [delta_time]

        movss xmm0, [paddle_rect + SDL_FRect.x]
        addss xmm0, xmm1
        movss [paddle_rect + SDL_FRect.x], xmm0
        
        jmp .done
        
.one_pressed:   
    mov eax, POWER_3_BALLS
    mov [current_power], eax
    jmp .done

.two_pressed:
    mov eax, POWER_STICKY_PADDLE
    mov [current_power], eax
    jmp .done

.three_pressed:
    mov eax, POWER_LARGE_PADDLE
    mov [current_power], eax
            
.done:
    pop rbp
    ret

Handle_Enter:
    push rbp
    mov rbp, rsp
    
    cmp dword [current_state], STATE_MAIN_MENU
    je .is_main_menu
    
    cmp dword [current_state], STATE_GAME_WIN
    je .is_game_win
    
    cmp dword [current_state], STATE_GAME_LOSE
    je .is_game_lose
    
    jmp .done

        .is_main_menu:
            mov rdi, STATE_IN_GAME
            call set_state
            call state_machine
            jmp .done
            
        .is_game_win:
            mov rdi, STATE_GAME_LOAD_STAGE
            call set_state
            call state_machine
            jmp .done
            
        .is_game_lose:
            mov rdi, STATE_MAIN_MENU
            call set_state
            call state_machine
            
    .done:
    pop rbp
    ret

Handle_Space:
    push rbp
    mov rbp, rsp

    cmp dword [current_state], STATE_IN_GAME
    je .is_in_game

    jmp .done

        .is_in_game:
            mov dword [ball_counter], 0

        .release_balls:
            mov eax, [ball_counter]
            cmp eax, [total_balls]
            jge .done

            lea r8, [balls]
            imul eax, BallDefinition_size

            cmp byte [r8 + rax + BallDefinition.is_active], 1
            jne .next_ball

            cmp dword [r8 + rax + BallDefinition.state], BALL_STATE_STICKY
            jne .next_ball

            mov edi, BALL_STATE_FREE
            mov esi, [ball_counter]
            call Set_Ball_State

            .next_ball:
                inc dword [ball_counter]
                jmp .release_balls

            .done:
                pop rbp
                ret

Handle_Escape: 
    push rbp
    mov rbp, rsp
    
    cmp dword [current_state], STATE_IN_GAME
    je .is_in_game
    
    cmp dword [current_state], STATE_GAME_PAUSED
    je .is_paused
    
    jmp .done
    
    .is_in_game:        
        mov rdi, STATE_GAME_PAUSED
        call set_state
        call state_machine
        jmp .done
        
    .is_paused:
        mov rdi, STATE_IN_GAME
        call set_state
        call state_machine
        
    .done:
        pop rbp
        ret
        
