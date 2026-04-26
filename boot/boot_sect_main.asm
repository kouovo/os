[org 0x7c00]

mov bx, HELLO_MSG
call print_string

call print_nl

mov bx, GOODBYE_MSG
call print_string

call print_nl

mov dx, 0x1234
call print_hex

jmp $

%include "print_string.asm"
%include "print_hex.asm"


HELLO_MSG:
    db 'Hello, World!', 0

GOODBYE_MSG:
    db 'Goodbye!', 0

; padding and magic number
times 510-($-$$) db 0
dw 0xaa55
