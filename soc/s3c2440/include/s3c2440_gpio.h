/*
 * s3c2440_gpio.h - S3C2440 GPIO 寄存器权威定义（SoC 层，唯一出处）
 */
#ifndef __S3C2440_GPIO_H
#define __S3C2440_GPIO_H

#include <stdint.h>

#define S3C2440_GPIO_BASE      0x56000000

#define S3C2440_GPFCON         (*(volatile uint32_t *)(S3C2440_GPIO_BASE + 0x50))
#define S3C2440_GPFDAT         (*(volatile uint32_t *)(S3C2440_GPIO_BASE + 0x54))
#define S3C2440_GPFUP          (*(volatile uint32_t *)(S3C2440_GPIO_BASE + 0x58))

#endif
