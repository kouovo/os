; 输入：dx 保存要打印的 16 位数。
; 例：dx=0x1234 时，最终输出字符串 "0x1234"。
print_hex:
    pusha
    mov cx, 0 ; 已经处理的十六进制位数

.loop:
    cmp cx, 4 ; 16 位数一共需要 4 个十六进制字符
    je .end

    mov ax,dx ; 取 dx 的当前值，后面只处理低 4 位

    and al, 0x0F ; 只保留低 4 位
    cmp al, 9
    jg .is_letter ; 10 到 15 需要转换成 A 到 F
    add al,0x30
    jmp .store_char

.is_letter:
    add al,0x37

.store_char:
    mov bx, HEX_OUT + 5 ; 指向 "0x0000" 的最后一位数字
    ; 每轮从右往左写入一位：
    ; cx=0 写 HEX_OUT+5，cx=1 写 HEX_OUT+4，直到 cx=3 写 HEX_OUT+2。
    sub bx, cx
    mov [bx], al ; 写入当前十六进制字符
    ror dx, 4 ; 把下一位十六进制数转到低 4 位
    add cx,1
    jmp .loop

.end:
    ; print_string 通过 bx 接收字符串地址。
    mov bx, HEX_OUT
    call print_string

    popa
    ret


HEX_OUT:
    db '0x0000',0 ; 可被覆盖的输出缓冲区，末尾以 0 结束。
