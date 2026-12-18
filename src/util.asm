bits 64
default rel

global RandomRange

section .text

RandomRange:
    rdrand eax
    jnc RandomRange

    xor edx, edx
    div edi

    mov eax, edx
    ret