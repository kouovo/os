; BIOS 会把 boot sector 加载到物理地址 0x7c00。
; 加上 org 后，汇编器会按这个加载地址计算后续标签和寻址。
[org 0x7c00]

    ; 把栈放到 0x8000 附近，避开当前 boot sector 所在的 0x7c00。
    mov bp, 0x8000
    mov sp, bp

    ; disk_load 会把磁盘内容读到 es:bx。
    ; 这里没有显式设置 es，默认使用 0x0000，所以目标物理地址是 0x0000:0x9000。
    mov bx, 0x9000

    ; 从第 2 个扇区开始读 2 个扇区。
    ; 第 1 个扇区是当前 boot sector，后面两个扇区是本文件末尾构造的测试数据。
    mov dh, 2

    ; BIOS 启动时会把启动盘号放到 dl，disk_load 会继续使用这个值。
    ; 如果用 qemu 测试时读盘失败，可以尝试用 `qemu -fda file.bin` 指定软盘镜像。
    call disk_load

    ; 第 2 个扇区读到了 0x9000，开头应该是测试字 0xdada。
    mov dx, [0x9000]
    call print_hex

    call print_nl

    ; 第 3 个扇区紧跟在第 2 个扇区后面，所以地址是 0x9000 + 512。
    ; 它的开头应该是测试字 0xface。
    mov dx, [0x9000 + 512]
    call print_hex

    ; 打印完成后停在这里。
    jmp $



; 引入打印函数和磁盘读取函数。NASM 会把 include 的代码直接拼到这里。
%include "print_string.asm"
%include "print_hex.asm"
%include "disk.asm"



; boot sector 必须正好 512 字节，并以 0xaa55 结尾，BIOS 才会把它当作可启动扇区。
times 510-($-$$) db 0
dw 0xaa55

; 第 1 个扇区是上面的 boot sector。
; 从这里开始的数据会落在镜像的第 2 个扇区，供 disk_load 读取验证。
times 256 dw 0xdada ; 第 2 个扇区：512 字节
times 256 dw 0xface ; 第 3 个扇区：512 字节

