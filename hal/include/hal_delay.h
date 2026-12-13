/*
 * hal_delay.h - HAL 层延时（裸机阶段为忙等待，依赖已验证时钟）
 */
#ifndef __HAL_DELAY_H
#define __HAL_DELAY_H

#include <stdint.h>

void hal_delay_busy(uint32_t loops);

#endif
