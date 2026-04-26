mov ah, 0x0e
mov al, 'H'
int 0x10
mov al, 'e'
int 0x10
mov al, 'l'
int 0x10
int 0x10
mov al, 'o'
int 0x10

jmp $

; 填充到 512 字节，并在末尾写入 BIOS 识别用的启动签名。
times 510 - ($-$$) db 0
dw 0xaa55
