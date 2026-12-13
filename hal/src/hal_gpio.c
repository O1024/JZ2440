/*
 * hal_gpio.c - HAL GPIO 实现。当前仅支持 port F（本板 LED 所在）。
 * 只允许本文件所在 HAL 层向下引用 SoC 寄存器定义。
 */
#include "hal_gpio.h"
#include "s3c2440_gpio.h"

#define PORT_F            5u

int hal_gpio_set_output(uint8_t pin)
{
    if ((pin >> 4) != PORT_F)
        return -1;  /* 仅 port F 寄存器已定义 */

    uint8_t n = pin & 0xf;
    S3C2440_GPFCON = (S3C2440_GPFCON & ~(3u << (n * 2))) | (1u << (n * 2));
    return 0;
}

int hal_gpio_set_value(uint8_t pin, int value)
{
    if ((pin >> 4) != PORT_F)
        return -1;

    uint8_t n = pin & 0xf;
    if (value)
        S3C2440_GPFDAT |= (1u << n);
    else
        S3C2440_GPFDAT &= ~(1u << n);
    return 0;
}

int hal_gpio_get_value(uint8_t pin)
{
    if ((pin >> 4) != PORT_F)
        return -1;
    return (S3C2440_GPFDAT >> (pin & 0xf)) & 1u;
}
