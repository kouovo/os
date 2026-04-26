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

; 填充到 512 字节，并在末尾写入 BIOS 识别用的启动签名。
times 510-($-$$) db 0
dw 0xaa55
