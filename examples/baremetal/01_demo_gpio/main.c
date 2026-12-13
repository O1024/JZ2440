/*
 * 01_demo_gpio - 实验入口。只使用 HAL/Board 定义，不出现寄存器地址。
 */
#include "jz2440.h"
#include "hal_gpio.h"
#include "hal_delay.h"

#define LED1  HAL_GPIO_PIN(5, JZ2440_LED1_PIN)   /* port F, pin 4 */

int main(void)
{
    hal_gpio_set_output(LED1);

    while (1) {
        hal_gpio_set_value(LED1, 0);   /* 低电平点亮 */
        hal_delay_busy(0x010000);      /* 约 0.5s 周期 @12MHz 无cache实测标定 */
        hal_gpio_set_value(LED1, 1);
        hal_delay_busy(0x010000);
    }
    return 0;
}
