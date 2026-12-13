/*
 * hal_gpio.h - HAL 层 GPIO 接口（不暴露寄存器细节）
 */
#ifndef __HAL_GPIO_H
#define __HAL_GPIO_H

#include <stdint.h>

/* pin 编码：port A..J (0..9) * 16 + pin 号；HAL 当前仅实现 port F */
#define HAL_GPIO_PIN(port, num)  (((port) << 4) | (num))

int hal_gpio_set_output(uint8_t pin);
int hal_gpio_set_value(uint8_t pin, int value);
int hal_gpio_get_value(uint8_t pin);

#endif
