/*
 * start.S - ARM920T 启动（iram）
 * 关中断 → 设栈 → 清 BSS → 跳 platform_init（不返回）
 */
    /* 专用段，链接脚本 KEEP 到镜像起始：入口必须位于 0x40000000 */
    .section .text.start, "ax"
    .global _start
_start:
    /* SVC 模式，IRQ/FIQ 全屏蔽 */
    mrs   r0, cpsr
    bic   r0, r0, #0x1f
    orr   r0, r0, #0xd3
    msr   cpsr_c, r0

    /* 栈顶由链接脚本提供，保留 512B 栈区 */
    ldr   sp, =__StackTop

    /* 清 BSS：全局/静态变量归零 */
    ldr   r0, =__bss_start
    ldr   r1, =__bss_end
    mov   r2, #0
1:  cmp   r0, r1
    strlo r2, [r0], #4
    blo   1b

    bl    platform_init

    /* platform_init 不应返回；兜底死循环 */
2:  b     2b
