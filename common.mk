# JZ2440 统一构建片段（IRAM 调试）
# 用法：实验 Makefile 中 ROOT_DIR := ../../.. ; include $(ROOT_DIR)/common.mk
CROSS_COMPILE ?= arm-none-eabi-
CC       := $(CROSS_COMPILE)gcc
OBJCOPY  := $(CROSS_COMPILE)objcopy
OBJDUMP  := $(CROSS_COMPILE)objdump
SIZE     := $(CROSS_COMPILE)size
GDB      ?= gdb-multiarch
OPENOCD  ?= openocd

ROOT_DIR  ?= ../../..
BUILD_DIR := build

CFLAGS  := -march=armv4t -marm -O2 -Wall -Wextra -ffunction-sections -fdata-sections -g
CFLAGS  += -MMD -MP
CFLAGS  += -I$(ROOT_DIR)/arch/arm920t/include \
	   -I$(ROOT_DIR)/soc/s3c2440/include \
	   -I$(ROOT_DIR)/board/jz2440/include \
	   -I$(ROOT_DIR)/hal/include \
	   -I$(ROOT_DIR)/platform/baremetal/include

LDSCRIPT := $(ROOT_DIR)/platform/baremetal/linker/jz2440_iram.ld
LDFLAGS  := -T$(LDSCRIPT) -nostdlib -Wl,--gc-sections -Wl,-Map=$(BUILD_DIR)/main.map

FRAMEWORK_SRCS := \
	$(ROOT_DIR)/arch/arm920t/startup/start.S \
	$(ROOT_DIR)/platform/baremetal/platform_init.c \
	$(ROOT_DIR)/hal/src/hal_gpio.c \
	$(ROOT_DIR)/hal/src/hal_delay.c

VPATH := $(sort $(dir $(FRAMEWORK_SRCS)))

FRAMEWORK_OBJS := $(addprefix $(BUILD_DIR)/, $(notdir $(FRAMEWORK_SRCS:.c=.o)))
FRAMEWORK_OBJS := $(FRAMEWORK_OBJS:.S=.o)
MAIN_OBJ   := $(BUILD_DIR)/main.o
TARGET_ELF := $(BUILD_DIR)/main.elf
TARGET_BIN := $(BUILD_DIR)/main.bin
TARGET_DIS := $(BUILD_DIR)/main.dis

all: $(TARGET_BIN) size

$(BUILD_DIR):
	@mkdir -p $@

$(TARGET_ELF): $(MAIN_OBJ) $(FRAMEWORK_OBJS) $(LDSCRIPT) | $(BUILD_DIR)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(MAIN_OBJ) $(FRAMEWORK_OBJS) -lgcc

$(TARGET_BIN): $(TARGET_ELF)
	$(OBJCOPY) -O binary -S $< $@

$(TARGET_DIS): $(TARGET_ELF)
	$(OBJDUMP) -d -S $< > $@

$(BUILD_DIR)/%.o: %.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c -o $@ $<

$(BUILD_DIR)/%.o: %.S | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c -o $@ $<

# 4KB SRAM 预算紧张，每次构建都报告占用
size: $(TARGET_ELF)
	@$(SIZE) $<
	@echo "IRAM budget: 4096 B total, 512 B reserved for stack"

disasm: $(TARGET_DIS)
	@echo "→ $(TARGET_DIS)"

# ---- JTAG 载入 IRAM 并运行（软件复位，不依赖 nSRST）----
run: $(TARGET_BIN)
	$(OPENOCD) -f $(ROOT_DIR)/tools/openocd/jz2440.cfg \
	        -c "init; halt; mww 0x40000000 0 1024; load_image $(TARGET_BIN) 0x40000000; reg pc 0x40000000; resume; exit"

# ---- nSRST 复位并 halt：必须拆两条命令，"reset halt" 在目标关中断时超时 ----
resethalt:
	$(OPENOCD) -f $(ROOT_DIR)/tools/openocd/jz2440.cfg \
	        -c "init; reset; halt; reg pc; exit"

# ---- OpenOCD 常驻服务器（gdb :3333）----
openocd openocd-server:
	$(OPENOCD) -f $(ROOT_DIR)/tools/openocd/jz2440.cfg -c "init; halt"

# ---- 源码级调试（需另开分屏先 make openocd）----
gdb: $(TARGET_ELF)
	$(GDB) $(TARGET_ELF) -x $(ROOT_DIR)/tools/gdb/gdbinit

clean:
	rm -rf $(BUILD_DIR)

-include $(wildcard $(BUILD_DIR)/*.d)

.PHONY: all size disasm run resethalt openocd openocd-server gdb clean
