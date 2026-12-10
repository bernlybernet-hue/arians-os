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
    call paint
    mov si, welcome
    call print

prompt:
    call orange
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

    mov si, buffer
    mov di, cmd_help
    call same
    je do_help

    mov si, buffer
    mov di, cmd_reboot
    call same
    je do_reboot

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

do_help:
    mov si, helptext
    call print
    jmp prompt

do_reboot:
    jmp 0xFFFF:0x0000   ; jump to the BIOS restart point

do_cls:
    call paint
    jmp prompt

paint:
    mov si, palette         ; load our own colours
.next:
    lodsb
    cmp al, 0xFF
    je .clear
    mov bl, al
    mov bh, 0
    lodsb
    mov dh, al              ; red
    lodsb
    mov ch, al              ; green
    lodsb
    mov cl, al              ; blue
    mov ax, 0x1010
    int 0x10
    jmp .next
.clear:
    mov ax, 0x0600          ; background and text
    mov bh, 0x07
    mov cx, 0
    mov dx, 0x184F
    int 0x10
    mov ax, 0x0600          ; top bar
    mov bh, 0x1A
    mov cx, 0
    mov dx, 0x004F
    int 0x10
    mov ah, 0x02
    mov bh, 0
    mov dx, 0
    int 0x10
    mov si, title
    call print
    mov ah, 0x02            ; divider line
    mov bh, 0
    mov dx, 0x0100
    int 0x10
    mov ax, 0x09C4
    mov bx, 0x0002
    mov cx, 80
    int 0x10
    mov ah, 0x02
    mov bh, 0
    mov dx, 0x0200
    int 0x10
    ret

orange:                     ; colour the > sign
    mov ax, 0x093E
    mov bx, 0x000C
    mov cx, 1
    int 0x10
    ret

; slot, red, green, blue (0-63)
palette:
    db 0,   4,  4,  4       ; carbon black
    db 1,   7,  7,  6       ; dark moss gray
    db 2,  11, 12, 10       ; graphite olive
    db 7,  61, 61, 60       ; off-white
    db 58, 51, 63,  0       ; acid lime
    db 60, 63, 23, 14       ; signal orange
    db 0xFF

title db "  ARIANS OS", 0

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

cmd_help   db "help", 0
cmd_reboot db "reboot", 0
helptext   db "Commands: hi name car about cls help reboot", 13, 10, 0

times 2560-($-$$) db 0

buffer equ 0x9000
