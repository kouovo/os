; 从启动盘读取若干扇区到 ES:BX 指向的内存地址。
; 调用前约定：
;   dh = 要读取的扇区数量
;   dl = BIOS 传入的启动盘号
;   es:bx = 读入后的目标地址
disk_load:
    pusha

    ; 后面要把 dh 改成磁头号，所以先保存原始的 dx。
    ; 原始 dh 是请求读取的扇区数，原始 dl 是启动盘号。
    push dx

    ; BIOS int 0x13 / ah=0x02：从磁盘读取扇区。
    mov ah, 0x02
    ; al = 读取的扇区数量。这里使用调用者传入的 dh。
    mov al, dh
    ; ch = 柱面号，这里从第 0 柱面开始。
    mov ch, 0x00
    ; dh = 磁头号。注意这会覆盖原来的“扇区数量”，所以前面先 push dx。
    mov dh, 0x00
    ; cl = 起始扇区号。扇区编号从 1 开始，1 是 boot sector，所以从 2 开始读。
    mov cl, 0x02

    int 0x13
    ; CF=1 表示 BIOS 读盘失败。
    jc disk_error

    ; 恢复原始 dx，用原来的 dh 和 BIOS 返回的 al 做数量校验。
    pop dx
    cmp dh, al
    ; 如果实际读取数量不等于请求数量，也按读盘失败处理。
    jne sectors_error

    popa
    ret

disk_error:
    ; 打印错误信息后停机，避免继续执行未正确加载的代码。
    mov bx, DISK_ERROR
    call print_string
    call print_nl
    mov dh, ah ; ah = error code, dl = disk drive that dropped the error
    call print_hex ; check out the code at http://stanislavs.org/helppc/int_13-1.html
    jmp $

sectors_error:
    mov bx, SECTORS_ERROR
    call print_string

DISK_ERROR: db "Disk read error", 0
SECTORS_ERROR: db "Incorrect number of sectors read", 0

