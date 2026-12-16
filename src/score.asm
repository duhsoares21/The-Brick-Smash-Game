bits 64
default rel

%include "../includes/SDL_structs.inc"

global score
global hiscore

global AddScore
global UpdateHiScore

global CreateScore
global CreateScoreLabel

global ScoreValueOutput

global RenderScore
global RenderScoreLabel

global DestroyScore

extern IntToString
extern CreateText
extern RenderText
extern UpdateText
extern DestroyText

section .rdata
    ScoreTitle db "Score: ", 0
    HiScoreTitle db "Hi-Score: ", 0

section .bss
    ScoreTitleOutput resq 1
    ScoreValueOutput resq 1
    scoreBuffer resb 16

    HiScoreTitleOutput resq 1
    HiScoreValueOutput resq 1
    HiScoreBuffer resb 16

section .data
    score dd 00000
    hiscore dd 00000

    ScoreRect: SDL_FRECT 15.0,10.0,0.0,0.0
    ScoreValueRect: SDL_FRECT 65.0,10.0,0.0,0.0

    HiScoreRect: SDL_FRECT 230.0,10.0,0.0,0.0
    HiScoreValueRect: SDL_FRECT 300.0,10.0,0.0,0.0

    ScoreColor: SDL_COLOR 255,255,255,255
    HiScoreColor: SDL_COLOR 255,255,255,255

section .text
    CreateScoreLabel:
        lea rdi, [ScoreTitle]
        lea rsi, [ScoreTitleOutput]
        lea rdx, [ScoreColor]

        sub rsp, 8
        call CreateText
        add rsp, 8

        lea rdi, [HiScoreTitle]
        lea rsi, [HiScoreTitleOutput]
        lea rdx, [HiScoreColor]

        sub rsp, 8
        call CreateText
        add rsp, 8

        ret

    CreateScore:
        mov edi, [score]
        lea rsi, [scoreBuffer]

        sub rsp, 8
        call IntToString
        add rsp, 8

        lea rdi, [scoreBuffer]
        lea rsi, [ScoreValueOutput]
        lea rdx, [ScoreColor]

        sub rsp, 8
        call CreateText
        add rsp, 8

        mov edi, [hiscore]
        lea rsi, [HiScoreBuffer]

        sub rsp, 8
        call IntToString
        add rsp, 8

        lea rdi, [HiScoreBuffer]
        lea rsi, [HiScoreValueOutput]
        lea rdx, [HiScoreColor]

        sub rsp, 8
        call CreateText
        add rsp, 8

        ret

    RenderScoreLabel:
        sub rsp, 8
        lea rdi, [ScoreRect]
        mov rsi, [ScoreTitleOutput]
        call RenderText

        lea rdi, [HiScoreRect]
        mov rsi, [HiScoreTitleOutput]
        call RenderText
        add rsp, 8

        ret

    RenderScore:
        sub rsp, 8
            lea rdi, [ScoreValueRect]
            mov rsi, [ScoreValueOutput]
            call RenderText

            lea rdi, [HiScoreValueRect]
            mov rsi, [HiScoreValueOutput]
            call RenderText
        add rsp, 8

        ret

    AddScore:
        add dword [score], edi

         sub rsp, 8
             call UpdateScore
         add rsp, 8

        ret

    UpdateScore:
        sub rsp, 8
            mov edi, [score]
            lea rsi, [scoreBuffer]
            call IntToString
        add rsp, 8

        sub rsp, 8
            mov rdi, [ScoreValueOutput]
            lea rsi, [scoreBuffer]
            call UpdateText
        add rsp, 8

        ret

    UpdateHiScore:
        mov eax, [score]
        mov [hiscore], eax

        sub rsp, 8
            mov edi, [hiscore]
            lea rsi, [HiScoreBuffer]
            call IntToString
        add rsp, 8

        sub rsp, 8
            mov rdi, [HiScoreValueOutput]
            lea rsi, [HiScoreBuffer]
            call UpdateText
        add rsp, 8

        ret

    DestroyScore:
        sub rsp, 8

        mov rdi, [ScoreTitleOutput]
        call DestroyText
        mov qword [ScoreTitleOutput], 0

        mov rdi, [ScoreValueOutput]
        call DestroyText
        mov qword [ScoreValueOutput], 0

        mov rdi, [HiScoreTitleOutput]
        call DestroyText
        mov qword [HiScoreTitleOutput], 0

        mov rdi, [HiScoreValueOutput]
        call DestroyText
        mov qword [HiScoreValueOutput], 0

        add rsp, 8
        ret