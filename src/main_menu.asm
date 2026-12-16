bits 64
default rel

%include "../includes/SDL_structs.inc"
%include "../includes/level_menu.inc"
%include "../includes/ball.inc"
%include "../includes/ball_state_machine.inc"

global MainMenu
global RenderMainMenuTitle

extern LoadFont
extern CreateText
extern AlignText
extern RenderText

extern Initialize_Paddle
extern Initialize_Ball

extern Brick

extern level_brick_count
extern current_brick_count
extern current_brick_index

section .rdata
    GameTitle db "Brick", 10, "Smash", 0
    FontSize dd 80.0

section .bss
    GameTitleOutput resq 1

section .data
    GameTitleColor: SDL_COLOR 255,255,255,255
    GameTitleRect: SDL_FRECT 160.0,45.0,0.0,0.0
    
    ;=====================
    ; MAIN BALL DATA
    ;=====================

    ball_x dd 250.0
    ball_y dd 600.0
    ball_radius dd 12.0

    ball_direction_x dd 1.0
    ball_direction_y dd -1.0
    ball_speed dd 0.0
    ball_offset dd 0.0

    ball_active_collision dd 0
    
    ball_color:
        SDL_COLOR 62,164,219,255

    ball_color_glow:
        SDL_COLOR 147,209,242,255

section .text

CreateMainMenuTitle:

    movss xmm0, [FontSize]
    sub rsp, 8
    call LoadFont
    add rsp, 8

    lea rdi, [GameTitle]
    lea rsi, [GameTitleOutput]
    lea rdx, [GameTitleColor]

    sub rsp, 8
    call CreateText
    call AlignText
    add rsp, 8


    ret

RenderMainMenuTitle:

    lea rdi, [GameTitleRect]
    mov rsi, [GameTitleOutput]

    sub rsp, 8
        call RenderText
    add rsp, 8

    ret

MainMenu:
    sub rsp, 8 
    call CreateMainMenuTitle
    add rsp, 8
    
    sub rsp, 8
        call Initialize_Paddle
    add rsp, 8
    
        mov edi, 0

    movss xmm0, [ball_x]
    movss xmm1, [ball_y]
    movss xmm2, [ball_radius]
    movss xmm3, [ball_direction_x]
    movss xmm4, [ball_direction_y]
    movss xmm5, [ball_speed]
    movss xmm6, [ball_offset]

    mov esi, BALL_STATE_STICKY
    mov edx, [ball_active_collision]

    lea rcx, [ball_color]
    lea r8, [ball_color_glow]

    mov r9b, 0

    sub rsp, 16
        mov byte [rsp + 8], 1
        call Initialize_Ball
    add rsp, 16
    
    lea rsi, [level_menu_bricks]
    mov ecx, level_menu_brick_total
        
    mov [level_brick_count], ecx
    mov [current_brick_count], ecx
    
    .next_brick:
        mov ecx, [current_brick_count]
        cmp ecx, 0
        jz .done

        mov eax, [level_brick_count]
        sub eax, [current_brick_count]

        mov [current_brick_index], eax

        mov rdi, rsi
        mov r8d, [current_brick_index]

        sub rsp, 8
            call Brick
        add rsp, 8

        add rsi, BrickDefinition_size
        mov ecx, [current_brick_count]
        dec ecx
        mov [current_brick_count], ecx

        jmp .next_brick
    
    .done:
    ret