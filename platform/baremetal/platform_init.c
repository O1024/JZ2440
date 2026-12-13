/*
 * platform_init.c - 裸机平台初始化入口（由 start.S 调入）。
 * 当前无外设前置初始化；后续 Clock 阶段在此扩展。
 */
extern int main(void);

void platform_init(void)
{
    main();
    for (;;)
        ;
}
