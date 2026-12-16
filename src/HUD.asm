bits 64
default rel

%include "../includes/HUD.inc"
%include "../includes/SDL_structs.inc"

global InitText
global LoadFont
global CreateText
global AlignText
global RenderText
global UpdateText
global DestroyText
global ShutdownText

%ifdef WIN32
    extern TTF_CreateRendererTextEngine_sysv
    extern TTF_CreateText_sysv
    extern TTF_SetFontWrapAlignment_sysv
    extern TTF_SetTextString_sysv
    extern TTF_SetTextColor_sysv
    extern TTF_DrawRendererText_sysv
    extern TTF_DestroyText_sysv
    extern TTF_DestroyRendererTextEngine_sysv

    extern SDL_GetError_sysv
    extern SDL_Log_sysv
    extern TTF_Init_sysv
    extern TTF_OpenFont_sysv
    extern TTF_CloseFont_sysv
    extern TTF_Quit_sysv

    %define TTF_CreateRendererTextEngine TTF_CreateRendererTextEngine_sysv
    %define TTF_CreateText TTF_CreateText_sysv
    %define TTF_SetFontWrapAlignment TTF_SetFontWrapAlignment_sysv
    %define TTF_SetTextString TTF_SetTextString_sysv
    %define TTF_SetTextColor TTF_SetTextColor_sysv
    %define TTF_DrawRendererText TTF_DrawRendererText_sysv
    %define TTF_DestroyText TTF_DestroyText_sysv
    %define TTF_DestroyRendererTextEngine TTF_DestroyRendererTextEngine_sysv

    %define SDL_GetError                  SDL_GetError_sysv
    %define SDL_Log                       SDL_Log_sysv
    %define TTF_Init                      TTF_Init_sysv
    %define TTF_OpenFont                  TTF_OpenFont_sysv
    %define TTF_CloseFont                 TTF_CloseFont_sysv
    %define TTF_Quit                      TTF_Quit_sysv
%else
    extern TTF_CreateRendererTextEngine
    extern TTF_CreateText
    extern TTF_SetFontWrapAlignment
    extern TTF_SetTextString
    extern TTF_SetTextColor
    extern TTF_DrawRendererText
    extern TTF_DestroyText
    extern TTF_DestroyRendererTextEngine

    extern SDL_GetError
    extern SDL_Log
    extern TTF_Init
    extern TTF_OpenFont
    extern TTF_CloseFont
    extern TTF_Quit
%endif

extern renderer

section .rdata
    error_msg db "SDL error: %s", 10, 0

section .bss
    defaultFontFace resq 1
    FontSize resd 1
    textEngine resq 1
    textInput resq 1
    textColor resb 4
    textOutput resq 1

section .data
    defaultFont db "..\fonts\synth.ttf", 0

section .text

InitText:
    sub rsp, 8
        call TTF_Init
    add rsp, 8

    test al, al
    jz .error

    sub rsp, 8
        lea rdi, [renderer]
        call TTF_CreateRendererTextEngine
    add rsp, 8

    test rax, rax
    jz .error

    mov [textEngine], rax

    ret

    .error:
        sub rsp, 8
            call PrintError
        add rsp, 8

        ret

LoadFont:
    movss [FontSize], xmm0

    sub rsp, 8
        lea rdi, [defaultFont]
        movss dword xmm0, [FontSize]
        call TTF_OpenFont
        mov [defaultFontFace], rax
    add rsp, 8

    test rax, rax
    jz .error

    ret

    .error:
        sub rsp, 8
            call PrintError
        add rsp, 8

        ret

CreateText:
    ; rdi = text string
    ; rsi = TTF_Text** output

   mov [textInput], rdi
   mov [textOutput], rsi
   mov eax, [rdx]
   mov [textColor], eax

   sub rsp, 8
        mov rdi, [textEngine]
        mov rsi, [defaultFontFace]
        mov rdx, [textInput]
        xor rcx, rcx
        call TTF_CreateText
    add rsp, 8

    test rax, rax
    jz .error

    mov rdx, [textOutput]
    mov [rdx], rax

    mov rdi, rax
    movzx esi, byte [textColor + SDL_Color.r]
    movzx edx, byte [textColor + SDL_Color.g]
    movzx ecx, byte [textColor + SDL_Color.b]
    movzx r8d, byte [textColor + SDL_Color.a]

    sub rsp, 8
        call TTF_SetTextColor
    add rsp, 8

    ret

    .error:
        sub rsp, 8
            call PrintError
        add rsp, 8

        xor rax, rax

        ret

AlignText:
    mov rdi, [defaultFontFace]
    mov esi, TTF_HORIZONTAL_ALIGN_CENTER
    sub rsp, 8
        call TTF_SetFontWrapAlignment
    add rsp, 8
    ret

RenderText:
    movss xmm0, [rdi + SDL_FRect.x]
    movss xmm1, [rdi + SDL_FRect.y]

    mov rdi, rsi
    sub rsp, 8
        call TTF_DrawRendererText
    add rsp, 8

    test al, al
    jz .error

    ret

   .error:
       sub rsp, 8
           call PrintError
       add rsp, 8

    ret

UpdateText:
    sub rsp, 8
        xor edx, edx
        call TTF_SetTextString
    add rsp, 8

    ret

DestroyText:

    test rdi, rdi
    jz .done

    sub rsp, 8
        call TTF_DestroyText
    add rsp, 8

    .done:
        ret

ShutdownText:
    sub rsp, 8
        mov rdi, [defaultFontFace]

        test rdi, rdi
        jz .no_font
        call TTF_CloseFont
        mov qword [defaultFontFace], 0

        .no_font:
            mov rdi, [textEngine]

            test rdi, rdi
            jz .no_engine

            call TTF_DestroyRendererTextEngine
            mov qword [textEngine], 0

        .no_engine:
            call TTF_Quit
    add rsp, 8
    ret

PrintError:
    sub rsp, 8
        call SDL_GetError
    add rsp, 8

    sub rsp, 8
        lea rdi, [error_msg]
        mov rsi, rax
        xor rdx, rdx
        call SDL_Log
    add rsp, 8
    ret