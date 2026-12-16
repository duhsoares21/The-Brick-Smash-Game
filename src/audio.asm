bits 64
default rel

%ifdef WIN32
    extern SDL_free_sysv
    extern SDL_GetError_sysv
    extern SDL_GetBasePath_sysv
    extern SDL_asprintf_sysv
    extern SDL_Log_sysv

    extern MIX_LoadAudio_sysv
    extern MIX_PlayTrack_sysv

    %define SDL_free SDL_free_sysv
    %define SDL_GetError SDL_GetError_sysv
    %define SDL_GetBasePath SDL_GetBasePath_sysv
    %define SDL_asprintf SDL_asprintf_sysv
    %define SDL_Log SDL_Log_sysv

    %define MIX_LoadAudio MIX_LoadAudio_sysv
    %define MIX_PlayTrack MIX_PlayTrack_sysv
%else
    extern SDL_free
    extern SDL_GetError
    extern SDL_GetBasePath
    extern SDL_asprintf
    extern SDL_Log

    extern MIX_LoadAudio
    extern MIX_PlayTrack
%endif


global mixer

global audio_wall
global audio_brick
global audio_paddle
global audio_lose

global track_wall
global track_brick
global track_paddle
global track_lose

global LoadAudio
global PlayAudio

section .bss
    mixer resq 1

    audio_wall   resq 1
    audio_brick  resq 1
    audio_paddle resq 1
    audio_lose   resq 1

    track_wall resq 1
    track_brick resq 1
    track_paddle resq 1
    track_lose resq 1

    fname resq 1
    path resq 1
    audio resq 1

section .rdata
    fname_string db "%s%s", 0
    error_message db "Couldn't load %s: %s", 0

section .text

;=========================
; RDI = address filename
;=========================
LoadAudio:
    push rbp
    mov rbp, rsp

    mov qword [fname], rdi

    call SDL_GetBasePath
    mov rdx, rax

    lea rdi, [path]
    lea rsi, [fname_string]
    mov rcx, [fname]

    call SDL_asprintf

    cmp eax, 0
    jl .error

    mov rdi, [mixer]
    mov rsi, [path]
    xor rdx, rdx
    call MIX_LoadAudio

    test rax, rax
    jz .error

    mov qword [audio], rax

    mov rdi, [path]
    call SDL_free

    mov rax, [audio]

    jmp .done

    .error:
        call SDL_GetError
        mov rdx, rax
        
        lea rdi, [error_message]
        mov rsi, [path]

        call SDL_Log
        
        xor rax, rax

    .done:
    pop rbp

    ret

;=========================
; RDI = Track
;=========================
PlayAudio:
    push rbp
    mov rbp, rsp

    xor rsi, rsi
    call MIX_PlayTrack

    test al, al
    jz .error

    jmp .done

   .error:
       call SDL_GetError

   .done:
       pop rbp
       ret