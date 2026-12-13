# 100ask_jz2440 项目规则

本地开发环境设置见 [AGENTS.local.md](AGENTS.local.md)。

## 架构与编码约定

- 分层依赖遵循 `arch → soc → board → drivers → hal → osal → platform → examples`，上层通过下层接口访问硬件，examples 不直接碰寄存器。
- 寄存器地址/位定义只在 `soc/s3c2440/include/` 权威定义一处，禁止在多处重复定义魔数。
- 未经 datasheet 确认的硬件地址禁止猜测实现；未验证的端口/外设显式返回错误（如 `hal_gpio` 目前仅实现 port F）。
- 注释只写约束与原因（如"参数必须 volatile 否则 -O2 删除循环"），不写验证过程、出处、会话记录类内容。
