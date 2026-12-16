%include "bricks.inc"

%macro LEVEL_BRICK 5
    dd %1 ; x
    dd %2 ; y
    dd %3 ; width
    dd %4 ; height
    dd %5 ; material
%endmacro

section .data

level_menu_bricks:
    ;GREEN LINE

    LEVEL_BRICK 97.0, 393.0, 84.0, 28.0, 2
    LEVEL_BRICK 182.0, 393.0, 84.0, 28.0, 2
    LEVEL_BRICK 267.0, 393.0, 84.0, 28.0, 2
    LEVEL_BRICK 352.0, 393.0, 84.0, 28.0, 2


    ;BLUE LINE

    LEVEL_BRICK 97.0, 422.0, 84.0, 28.0, 5
    LEVEL_BRICK 182.0, 422.0, 84.0, 28.0, 5
    LEVEL_BRICK 267.0, 422.0, 84.0, 28.0, 5
    LEVEL_BRICK 352.0, 422.0, 84.0, 28.0, 5


    ;PINK LINE

    LEVEL_BRICK 97.0, 451.0, 84.0, 28.0, 8
    LEVEL_BRICK 182.0, 451.0, 84.0, 28.0, 8
    LEVEL_BRICK 267.0, 451.0, 84.0, 28.0, 8
    LEVEL_BRICK 352.0, 451.0, 84.0, 28.0, 8

    
    ;YELLOW LINE

    LEVEL_BRICK 97.0, 480.0, 84.0, 28.0, 11
    LEVEL_BRICK 182.0, 480.0, 84.0, 28.0, 11
    LEVEL_BRICK 267.0, 480.0, 84.0, 28.0, 11
    LEVEL_BRICK 352.0, 480.0, 84.0, 28.0, 11


    ;PURPLE LINE

    LEVEL_BRICK 97.0, 509.0, 84.0, 28.0, 14
    LEVEL_BRICK 182.0, 509.0, 84.0, 28.0, 14
    ;LEVEL_BRICK 267.0, 509.0, 84.0, 28.0, 14
    LEVEL_BRICK 352.0, 509.0, 84.0, 28.0, 14
level_menu_bricks_end:

level_menu_brick_total equ (level_menu_bricks_end - level_menu_bricks) / BrickDefinition_size
