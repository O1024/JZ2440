/*
 * jz2440_iram.ld - 内部 SRAM 链接脚本（JTAG 调试，4KB @ 0x40000000）
 * 栈保留 512B 于 IRAM 顶端，ASSERT 防止 .bss 踩栈。
 */
MEMORY
{
    IRAM (rwxa) : ORIGIN = 0x40000000, LENGTH = 4K
}

ENTRY(_start)

__StackTop   = ORIGIN(IRAM) + LENGTH(IRAM);
__StackLimit = __StackTop - 512;

SECTIONS
{
    . = ORIGIN(IRAM);

    .text : {
        KEEP(*(.text.start))
        *(.text*)
    } > IRAM

    .rodata : {
        *(.rodata*)
    } > IRAM

    .data : {
        *(.data*)
    } > IRAM

    .bss (NOLOAD) : {
        . = ALIGN(4);
        __bss_start = .;
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > IRAM

    ASSERT(__bss_end <= __StackLimit,
           "FATAL: .bss overflows into 512B stack region at top of IRAM")
}
