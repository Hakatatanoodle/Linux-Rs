/*Heres what this linker script is doing according to my understanding 
    Give me a signal named startup_32 , put it at address 0 and make it the ELF entry point 
*/

OUTPUT_FORMAT(elf32-i386)
OUTPUT_ARCH(i386)
ENTRY(startup_32)

SECTIONS
{
    . = 0x00000000;
    __kernel_start = .;

    .text : {
        KEEP(*(.text.startup_32)) /*this preserves the entry section*/
        *(.text .text.*)
    }
    .rodata ALIGN(16) : { *(.rodata .rodata.*) }
    .data ALIGN(16) : { *(.data .data.*) }
    .bss ALIGN(16) (NOLOAD) : {
        __bss_start = .;
        *(.bss .bss.*)
        *(COMMON)
        __bss_end = .;
    }
    __kernel_end = .;

    /DISCARD/ : { *(.eh_frame*) *(.comment*) }
}

ASSERT(startup_32 == 0, "startup_32 must be at address 0")