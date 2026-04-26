mov ah, 0x0e

; 尝试 1：把标签地址本身当成字符输出。
; 这里输出的是地址的低字节，不是 the_secret 指向的内容。
mov al, "1"
int 0x10
mov al, the_secret
int 0x10

; 尝试 2：改为解引用标签地址。
; 问题是 BIOS 会把 boot sector 加载到物理地址 0x7c00，
; 而这里的 the_secret 只是相对本文件开头的偏移量。
mov al, "2"
int 0x10
mov al, [the_secret]
int 0x10

; 尝试 3：先把偏移量加上 BIOS 的加载地址，再读取该地址中的字节。
; 需要借助 bx 保存地址，因为 16 位实模式下不能写成 mov al, [ax]。
mov al, "3"
int 0x10
mov bx, the_secret
add bx, 0x7c00
mov al, [bx]
int 0x10

; 尝试 4：直接读取已知的绝对地址。
; 这能工作，但代码一变偏移量就可能变化，所以不适合长期维护。
mov al, "4"
int 0x10
mov al, [0x7c2d]
int 0x10


jmp $ ; 停在当前位置，避免继续执行后面的数据区。

the_secret:
    db "X"

times 510-($-$$) db 0
dw 0xaa55
