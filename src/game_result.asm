bits 64
default rel

%include "../includes/SDL_structs.inc"
%include "../includes/state_machine.inc"
%include "../includes/ball_state_machine.inc"

extern CreateText
extern RenderText
extern DestroyText

extern LoadFont

extern current_level

extern Set_Ball_State

extern current_state
extern remaining_blue_balls

global GameWin
global GameLose
global RenderGameResult
global DestroyTexts

section .data

    YouWinTitle db "You Win!", 0
    YouLoseTitle db "You Lose!", 0
    
    WinRect: SDL_FRECT 160.0,310.0,0.0,0.0
    LoseRect: SDL_FRECT 150.0,310.0,0.0,0.0
    
    WinColor: SDL_COLOR 0,255,0,255
    LoseColor: SDL_COLOR 255,0,0,255
    
    FontSize dd 60.0
    
section .bss
    
    YouWinOutput resq 1
    YouLoseOutput resq 1

section .text

    GameWin:
        movss xmm0, [FontSize]
        sub rsp, 8
        call LoadFont
        add rsp, 8
        
        lea rdi, [YouWinTitle]
        lea rsi, [YouWinOutput]
        lea rdx, [WinColor]

        sub rsp, 8
        call CreateText
        add rsp, 8
        
        ret
            
    GameLose:
        push rbp
        mov rbp, rsp
        
        movss xmm0, [FontSize]
        call LoadFont
        
        lea rdi, [YouLoseTitle]
        lea rsi, [YouLoseOutput]
        lea rdx, [LoseColor]

        call CreateText
        
        mov dword [remaining_blue_balls], 3
                    
        mov edi, BALL_STATE_STICKY
        mov esi, 0
        call Set_Ball_State
        
        mov dword [current_level], 1
        
        pop rbp
        ret
        
    RenderGameResult:
        cmp byte [current_state], STATE_GAME_WIN
        je .win
        
        cmp byte [current_state], STATE_GAME_LOSE
        je .lose       
        
        jmp .finish
        
        .win:
            lea rdi, [WinRect]
            mov rsi, [YouWinOutput]
            
            sub rsp, 8
            call RenderText
            add rsp, 8
            
            ret
            
        .lose:
            lea rdi, [LoseRect]
            mov rsi, [YouLoseOutput]
            
            sub rsp, 8
            call RenderText
            add rsp, 8
            
        .finish:
        ret
        
    DestroyTexts:
        mov rdi, [YouWinOutput]
        
        sub rsp, 8
            call DestroyText
        add rsp, 8
        
        mov qword [YouWinOutput], 0
        
        mov rdi, [YouLoseOutput]
        
        sub rsp, 8
            call DestroyText
        add rsp, 8
        
        mov qword [YouLoseOutput], 0 
        
        ret

