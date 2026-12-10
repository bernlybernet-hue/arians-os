SECTIONS {
    . = 0x8000;
    .text : { *(.text.start) *(.text*) }
    .rodata : { *(.rodata*) }
    .data : { *(.data*) *(.bss*) *(COMMON) }
    /DISCARD/ : { *(.note*) *(.eh_frame) *(.comment) }
}
