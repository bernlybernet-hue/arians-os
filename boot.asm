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
    mov si, welcome
    call print

prompt:
    mov si, arrow
    call print
    mov di, buffer          ; where the next letter goes

read:
    mov ah, 0
    int 0x16                ; wait for a key
    cmp al, 13              ; Enter?
    je run
    cmp al, 8               ; Backspace?
    je erase
    cmp al, 32              ; ignore other special keys
    jb read
    cmp di, buffer+30       ; line full?
    je read
    stosb                   ; remember the letter
    call putc               ; show it
    jmp read

erase:
    cmp di, buffer          ; nothing to erase?
    je read
    dec di
    mov si, back
    call print
    jmp read

run:
    mov al, 0
    stosb                   ; mark the end of the text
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

    cmp byte [buffer], 0    ; empty line?
    je prompt
    mov si, unknown
    call print
    jmp prompt

do_hi:
    mov si, hello
    call print
    jmp prompt

do_cls:
    mov ax, 0x0003          ; clear the screen
    int 0x10
    jmp prompt

same:                       ; compare two pieces of text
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

welcome db "Welcome to Arians OS!", 13, 10, 0
arrow   db "> ", 0
back    db 8, " ", 8, 0
newline db 13, 10, 0
cmd_hi  db "hi", 0
cmd_cls db "cls", 0
hello   db "Hello, I am Arians OS.", 13, 10, 0
unknown db "Unknown command", 13, 10, 0

times 510-($-$$) db 0
dw 0xAA55

buffer equ 0x7E00
