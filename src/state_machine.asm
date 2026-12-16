bits 64
default rel

%include "../includes/state_machine.inc"
%include "../includes/ball.inc"

extern MainMenu
extern GameStart

extern GameWin
extern GameLose
extern GamePause
extern PrepareLevel

extern ResetBalls

extern current_state
global set_state
global state_machine 

section .data 
	game_started dd 0

section .text

set_state:
    mov [current_state], edi
    ret

state_machine:
    mov eax, [current_state]

	cmp eax, STATE_MAIN_MENU
	je .menu

	cmp eax, STATE_IN_GAME
	je .game
	
	cmp eax, STATE_GAME_WIN
	je .win

	cmp eax, STATE_GAME_LOSE
	je .lose
	
	cmp eax, STATE_GAME_LOAD_STAGE
	je .level
	
	cmp eax, STATE_GAME_PAUSED
	je .pause

	ret

.menu:
    push rbp
    mov rbp, rsp
	call MainMenu
	pop rbp
	ret

.game:
    push rbp
    mov rbp, rsp
    
    cmp dword [game_started], 1
    je .done
    
    call GameStart
    mov dword [game_started], 1
    
    .done:
    pop rbp
    ret

.win:
	push rbp
    mov rbp, rsp
	call GameWin
	mov dword [game_started], 0
	pop rbp
    ret

.lose:
    push rbp
    mov rbp, rsp
	call GameLose
	call ResetBalls
	mov dword [game_started], 0
	pop rbp
    ret
    
.level:
	push rbp
    mov rbp, rsp
	call PrepareLevel
	pop rbp
	ret
	
.pause:	
	push rbp
    mov rbp, rsp
	call GamePause
	pop rbp
	ret
	
