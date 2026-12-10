bits 16
org 0x7C00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti
    cld
    mov ax, 0x0204      ; BIOS: read 4 sectors
    mov cx, 0x0002      ; start at sector 2
    mov dh, 0
    mov bx, 0x7E00      ; put them right after us
    int 0x13
    jc fail
    jmp kernel

fail:
    mov ax, 0x0E45      ; show E for error
    int 0x10
    hlt
    jmp fail

times 510-($-$$) db 0
dw 0xAA55

kernel:
    mov si, welcome
    call print

prompt:
    mov si, arrow
    call print
    mov di, buffer

read:
    mov ah, 0
    int 0x16
    cmp al, 13
    je run
    cmp al, 8
    je erase
    cmp al, 32
    jb read
    cmp di, buffer+30
    je read
    stosb
    call putc
    jmp read

erase:
    cmp di, buffer
    je read
    dec di
    mov si, back
    call print
    jmp read

run:
    mov al, 0
    stosb
    mov si, newline
    call print

    mov si, buffer
    mov di, cmd_hi
    call same
    je do_hi

    mov si, buffer
    mov di, cmd_cls
    call same
    je do_cls

    mov si, buffer
    mov di, cmd_name
    call same
    je do_name

    mov si, buffer
    mov di, cmd_car
    call same
    je do_car

    mov si, buffer
    mov di, cmd_about
    call same
    je do_about

    cmp byte [buffer], 0
    je prompt
    mov si, unknown
    call print
    jmp prompt

do_hi:
    mov si, hello
    call print
    jmp prompt

do_name:
    mov si, myname
    call print
    jmp prompt

do_car:
    mov si, mycar
    call print
    jmp prompt

do_about:
    mov si, about
    call print
    jmp prompt

do_cls:
    mov ax, 0x0003
    int 0x10
    jmp prompt

same:
    mov al, [si]
    cmp al, [di]
    jne .done
    inc si
    inc di
    test al, al
    jnz same
.done:
    ret

print:
    lodsb
    test al, al
    jz .done
    call putc
    jmp print
.done:
    ret

putc:
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    ret

welcome  db "Welcome to Arians OS!", 13, 10, 0
arrow    db "> ", 0
back     db 8, " ", 8, 0
newline  db 13, 10, 0
cmd_hi   db "hi", 0
cmd_cls  db "cls", 0
hello    db "Hello, I am Joseph", 13, 10, 0
unknown  db "Unknown command", 13, 10, 0
cmd_name db "name", 0
myname   db "My creator is Joseph", 13, 10, 0
cmd_car  db "car", 0
mycar    db "Otieno", 13, 10, 0

cmd_about db "about", 0
about    db "Arians OS was built from scratch by Joseph.", 13, 10
         db "It has outgrown its first 512 bytes!", 13, 10, 0

times 2560-($-$$) db 0

buffer equ 0x9000
