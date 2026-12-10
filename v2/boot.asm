; The bootloader: load the C kernel, switch to 32-bit, jump to it
bits 16
org 0x7C00
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti
    mov ax, 0x0220          ; read 32 sectors
    mov cx, 0x0002          ; starting at sector 2
    mov dh, 0
    mov bx, 0x8000          ; put the kernel here
    int 0x13
    jc fail
    mov ax, 0x0003          ; clean text screen
    int 0x10
    cli
    in al, 0x92             ; unlock more memory (A20)
    or al, 2
    out 0x92, al
    lgdt [gdt_info]
    mov eax, cr0
    or eax, 1               ; turn on 32-bit mode
    mov cr0, eax
    jmp 0x08:start32

fail:
    mov ax, 0x0E45          ; E for error
    int 0x10
    hlt
    jmp fail

bits 32
start32:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x90000
    jmp 0x8000

gdt:                        ; the memory map the CPU needs
    dq 0
    dq 0x00CF9A000000FFFF   ; code
    dq 0x00CF92000000FFFF   ; data
gdt_info:
    dw 23
    dd gdt

times 510-($-$$) db 0
dw 0xAA55
