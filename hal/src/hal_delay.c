/*
 * hal_delay.c - 忙等待延时。第一版不依赖 Timer（未验证），仅消耗循环。
 * 注意：参数必须 volatile，否则 -O2 会把无副作用的计数循环整体删除。
 */
#include "hal_delay.h"

void hal_delay_busy(volatile uint32_t loops)
{
    while (loops--)
        ;
}
