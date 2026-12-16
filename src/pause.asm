bits 64
default rel

%include "../includes/SDL_structs.inc"
%include "../includes/state_machine.inc"

extern CreateText
extern RenderText
extern DestroyText

extern LoadFont

global GamePause
global RenderGamePause
global DestroyPause

extern current_state

section .data

    PauseTitle db "Pause", 0
    
    PauseRect: SDL_FRECT 185.0,310.0,0.0,0.0
    
    PauseColor: SDL_COLOR 255,255,255,255
    
    FontSize dd 60.0
    
section .bss
    
    PauseOutput resq 1

section .text

    GamePause:
        movss xmm0, [FontSize]
        sub rsp, 8
        call LoadFont
        add rsp, 8
        
        lea rdi, [PauseTitle]
        lea rsi, [PauseOutput]
        lea rdx, [PauseColor]

        sub rsp, 8
        call CreateText
        add rsp, 8
        
        ret
                    
    RenderGamePause:
        cmp byte [current_state], STATE_GAME_PAUSED
        je .pause
              
        ret 
          
        .pause:
            lea rdi, [PauseRect]
            mov rsi, [PauseOutput]
            
            sub rsp, 8
            call RenderText
            add rsp, 8
            
            ret
        
    DestroyPause:
        mov rdi, [PauseOutput]
        
        sub rsp, 8
            call DestroyText
        add rsp, 8
        
        mov qword [PauseOutput], 0
        
        ret
