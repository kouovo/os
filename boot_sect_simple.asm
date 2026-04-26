; 一直跳回 loop，机器码是 e9 fd ff。
loop:
    jmp loop

; 用 0 填充到第 510 字节，给最后 2 字节的启动签名留位置。
times 510-($-$$) db 0
; BIOS 通过 0xaa55 判断这是一个可启动扇区。
dw 0xaa55
