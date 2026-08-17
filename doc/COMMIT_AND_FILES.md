# 提交历史与文件用途整理

> 仓库：NSCSCC 2026 个人赛初赛 LoongArch SoC 模板（Artix-7 xc7a200tfbg676-2）
> 当前分支：mid，HEAD = 5019e4f（87 个提交，含 4 个 autoresearch 提交及其回退）
> 当前工作区未提交改动：EXT_CACHE 32KB/10-bit skew、sim/tb_supervisor、doc/GOAL_ITERATIONS、clk_boost IP 等。

## 一、提交历史与对应结果

### 阶段 1：模板与初版 RTL（提交 1–34）

|    # | 提交    | 内容                               | 结果/说明         |
| ---: | ------- | ---------------------------------- | ----------------- |
|    1 | 58c7eec | 初始化生产 LA 提交模板             | 模板骨架          |
|    2 | 0391e60 | 跳过 tag 流水线                    | 初步模板          |
|    3 | 6af4cfa | 允许验证 tag 流水线                | 模板完善          |
|    4 | 920b188 | 加入 LA32R ISA 文档                | doc/la32r.md      |
|    5 | 64028a7 | 加入汇编源码与编译                 | asm/              |
|    6 | 9199561 | 加入参考 emulator                  | emu/              |
|    7 | b6d1dd7 | 加入 simulator 与备份 RTL          | sim/ 与 bak       |
|    8 | af9304a | makefile 补 fib phony              | 构建修复          |
|    9 | de1f686 | 216MHz 测试                        | 早期频率实验      |
|   10 | e0c2ffb | 更新 LSU                           | LSU 演进          |
|   11 | f1da69b | 更新 RAM 头                        | RAM 演进          |
|   12 | 8206894 | 修复 thinpad_top rst               | 复位修复          |
|   13 | 3b0fbf5 | 233MHz 测试                        | 早期频率实验      |
|   14 | e53208c | 232MHz 测试                        | 早期频率实验      |
|   15 | 2b34396 | 230MHz 测试                        | 早期频率实验      |
|   16 | c9fcfa5 | 加 Konata，降到 225MHz 并改进 LSU  | Konata 观察       |
|   17 | 3e96de6 | 220MHz 测试                        | 早期频率实验      |
|   18 | 185d768 | 回 230MHz（部分回退）              | 频率回退          |
|   19 | a36bedb | 回 190MHz，3-beat RAM + WBU bypass | 早期折中          |
|   20 | e2a6fc2 | 195MHz，BSE/EXT 加 tmp_state       | 频率/状态机实验   |
|   21 | 9a5dcfe | 用 tmp_state 缩短写周期            | SRAM 时序改进     |
|   22 | 83ca068 | UART 可用                          | 串口打通          |
|   23 | d0fa9dd | 提升到 200MHz                      | 早期 200MHz       |
|   24 | c2296e3 | 设计文档，移除 backup              | doc/design        |
|   25 | 6d2d9ae | slang 配置                         | 工具链            |
|   26 | c27ec46 | RAM 加回                           | 结构整理          |
|   27 | db77770 | URT 简化                           | UART 简化         |
|   28 | 34ceb5a | LSU 减读周期                       | tag: 299ms@200MHz |
|   29 | 9abf0ae | slang flags 更新                   | 工具链            |
|   30 | 853fdeb | 格式整理                           | 代码格式          |
|   31 | 1140e9e | 尝试重写 CPU                       | 重构起点          |
|   32 | fc142b7 | IFU 完成                           | 取指单元          |
|   33 | 724866a | RRU：RAU+RFU 完成                  | 寄存器重命名/读   |
|   34 | c5fdb83 | 其余模块完成                       | 初版完整 RTL      |

### 阶段 2：频率/性能里程碑（提交 35–53）

|    # | 提交    | 内容                                                  | 结果/说明                    |
| ---: | ------- | ----------------------------------------------------- | ---------------------------- |
|   35 | dd391be | 199.25MHz 测试                                        | tag: 285ms@199.25MHz         |
|   36 | 3c992cb | 全旁路 179MHz 测试                                    | tag: 283ms@179MHz            |
|   37 | 9297055 | 188.5MHz 测试                                         | tag: 268ms@188.5MHz          |
|   38 | d7ea979 | RAM 允许早期读响应                                    | tag: 262ms@182MHz            |
|   39 | 6ad6b0a | LSU 单槽等待队列                                      | tag: 259ms@181.1MHz          |
|   40 | 7e15c0b | 双项 SRAM 请求缓冲                                    | tag: 257ms@179.6MHz          |
|   41 | 24f6c60 | 改进 SRAM 请求队列时序                                | tag: 253ms@182.4MHz          |
|   42 | b204b92 | 两拍 DSP48E1 乘法                                     | 乘法器初版                   |
|   43 | c8b5e02 | 推断式 DSP 乘法                                       | tag: 252ms@179.5MHz          |
|   44 | a812aa0 | 缩短 issue/execute/writeback，寄存器化 LSU fast store | 时序改进                     |
|   45 | e4e5ff5 | 182.4MHz + 同步复位复制                               | tag: 182.4MHz                |
|   46 | 9b70334 | 手写 DSP 乘法改行为 18x14 拆分                        | 乘法器重写                   |
|   47 | 0038fa1 | 184.7MHz + SRAM accept 复制                           | tag: 235ms@184.7MHz          |
|   48 | 9484c85 | 组合 store 捕获 + 响应移位 FIFO                       | tag: 225ms@190MHz            |
|   49 | e6f1e71 | SRAM 控制寄存器留在 IOB，预计算 req_be_n              | IOB 时序                     |
|   50 | dbcfe87 | store-ready 捕获折叠                                  | tag: 221ms@193MHz            |
|   51 | 79a3ca0 | ExtRAM cache + SRAM/UART 重定时                       | tag: 218ms@191MHz            |
|   52 | 7e4d156 | 修复 RRU one-hot 状态，简化 cache 握手                | 稳定性                       |
|   53 | 324b359 | IOB 寄存器访存修复 + 响应重定时                       | tag: !233ms@192.3MHz（基线） |

### 阶段 3：文档化实验与双发射/存储队列（提交 54–79）

|    # | 提交    | 内容                                              | 结果/说明                        |
| ---: | ------- | ------------------------------------------------- | -------------------------------- |
|   54 | 6df954d | LSU 写回响应相位寄存器化                          | 缩短 BSE->EXT ready 路径，已提交 |
|   55 | 2507695 | phase 仲裁扫描与回退 store 实验                   | 记录负结果                       |
|   56 | 10a8784 | 记录 fast-slot / drop_pop 正确性 bug 与回退       | 文档                             |
|   57 | f865e7c | 提前终止投机读：净负，回退                        | 文档                             |
|   58 | c72f31c | RFU 写使能重构与单发射天花板                      | 文档                             |
|   59 | 1dac0d1 | 双发射 v2 rename（checkpoint 回滚）               | dual/RAU2                        |
|   60 | e79ffc8 | 双发射 RFU2 草稿                                  | dual/RFU2                        |
|   61 | 92636af | 双发射 BPU2 两槽旁路队列                          | dual/BPU2                        |
|   62 | b8e164b | 双发射 IFU2 双字取指                              | dual/IFU2                        |
|   63 | b534325 | CPU2 顶层与 fib harness（WIP）                    | dual/CPU2                        |
|   64 | f508311 | 修复前端填充与后端回滚，CPU2 fib 通过             | 双发射可用                       |
|   65 | 2217e60 | 每槽填充 + store 提前发射，四项全过               | 双发射全过                       |
|   66 | 13e8b95 | 双发射 parity 记录，回退到两槽队列                | 双发射持平/略差                  |
|   67 | dc8f336 | 双发射瓶颈与四槽回滚记录                          | 文档                             |
|   68 | 0c27706 | store 缓冲/双 MUL/slot1-LSU 净负记录              | 文档                             |
|   69 | 81d7362 | 196MHz 扫描 WNS=-0.179                            | 频率侧边界                       |
|   70 | 3f9455a | 提前 LSU 响应旁路：-1.27M 拍但 -3.545ns，回退     | 负结果                           |
|   71 | 2d0da1c | matrix SRAM 吞吐饱和证据                          | 文档                             |
|   72 | d6f1114 | 双项 pending-store 队列，stream IPC=1.0           | 性能改进                         |
|   73 | 2867e1b | pending-store park 判定推迟一拍                   | 时序修复                         |
|   74 | 0ba8106 | 191.70MHz 板卡实测 229ms                          | tag: 229ms@191.7MHz              |
|   75 | 4071e87 | matrix 行为重审计，负实验记录                     | 文档                             |
|   76 | 690860b | hold 深度深挖：FIFO 压缩 bug，净负                | 文档                             |
|   77 | 9157624 | 双发射 v2 集成 store-queue LSU，量化 issue 利用率 | 双发射仍不占优                   |
|   78 | 01e6a7b | 最终审计：锁定约束下杠杆耗尽                      | 文档                             |
|   79 | 01a6a75 | 修正 load-to-use bypass 收益为实测 -1.27M         | 文档修正                         |

### 阶段 4：autoresearch 尝试与回退（提交 80–87）

|    # | 提交    | 内容                                          | 结果/说明         |
| ---: | ------- | --------------------------------------------- | ----------------- |
|   80 | 7da3646 | 双发射 slot1 issue 后同拍 refill              | 尝试              |
|   81 | 8321324 | 回退 7da3646                                  | 未保留            |
|   82 | 1d0186a | 四槽双队列选就绪年轻 ALU/MUL                  | 尝试              |
|   83 | 34b832a | 回退 1d0186a                                  | 未保留            |
|   84 | 053931a | 1MiB write-allocate cache（flow-through hit） | 尝试              |
|   85 | 86d1f5b | 回退 053931a                                  | 未保留            |
|   86 | e05d50f | 16KiB 响应 FIFO 中流式 cache 命中             | 尝试              |
|   87 | 5019e4f | 回退 e05d50f（HEAD）                          | 未保留，当前 HEAD |

## 二、当前文件用途

### src/soc（活动 RTL）

| 文件                 | 用途                                                                                                                       |
| -------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| CFG.svh              | 常量/参数包：数据位宽、地址空间、RAM/UART 常量、SIMU Commit_t 与 Konata lane 定义                                          |
| ISA.svh              | LA32R 指令字段、分类、立即数、预译码函数                                                                                   |
| BUS.svh              | IFU/ISU/功能单元/LSU/WBU 之间的结构化 valid/ready 接口                                                                     |
| thinpad_top.v        | 板级唯一顶层：50MHz 输入、clk_boost、复位、BaseRAM/ExtRAM/UART 引脚                                                        |
| CPU.sv               | CPU 顶层：IFU→RRU→XIU→(ALU/WBU                                                                                             | MUL | LSU) 连线与 Konata 观察输出 |
| IFU.sv               | 两行指令缓存与 refill，预测 PC 发射，接收 redirect                                                                         |
| RRU.sv               | 寄存器重命名/读（RAU/RFU/BPU/WBU 弹性缓冲），写回与旁路                                                                    |
| XIU.sv               | 发射/执行单元：ALU 运算、地址计算、BJU flush、ALU 结果 WBU 缓冲                                                            |
| MUL.sv               | 两拍乘法：3 个 DSP48E1 18x14 拆分 + fabric CARRY4 合并                                                                     |
| LSU.sv               | 访存路由：BaseRAM/ExtRAM/UART 请求仲裁、pending-store 队列、响应合并                                                       |
| RAM.sv               | 共享异步 SRAM 控制器：请求缓冲、三拍时序、响应 FIFO                                                                        |
| BSE.sv               | BaseRAM 控制器封装                                                                                                         |
| EXT.sv               | ExtRAM 封装：cache + SRAM 控制器本地握手                                                                                   |
| EXT_CACHE.sv         | ExtRAM 写直通 cache：L0 寄存器行 + L1 BRAM、命中响应/取消、pend 跟踪                                                       |
| URT.sv               | 16550 子集 UART 寄存器映射与 LSU 握手                                                                                      |
| async.v              | UART 收发器与波特率 tick（SIMU 下加速）                                                                                    |
| filelist.f           | Vivado/Verilator 的 RTL 文件清单                                                                                           |
| xilinx_ip/clk_boost/ | clk_wiz 时钟 IP：`clk_boost.xci/.xcix` 是唯一源描述；`.v/.xdc/.xml/.vh/.dcp/stub` 等为 Vivado 生成物（多数未跟踪，不提交） |

### src/soc/dual（实验性双发射，不在 filelist）

| 文件    | 用途                            |
| ------- | ------------------------------- |
| CPU2.sv | 双发射 CPU 顶层                 |
| IFU2.sv | 双字取指/refill                 |
| RAU2.sv | 双发射 rename + checkpoint 回滚 |
| RFU2.sv | 双发射寄存器读                  |
| BPU2.sv | 双发射两槽旁路队列              |
| XIU1.sv | 双发射执行口                    |

### sim（Verilator 仿真）

| 文件                                                       | 用途                                     |
| ---------------------------------------------------------- | ---------------------------------------- |
| Makefile                                                   | lint/fib/supervisor/konata 等目标        |
| tb_cpu.sv / tb_supervisor.sv                               | CPU 与 supervisor 四项 workload 测试平台 |
| tb_cpu2.sv / tb_supervisor2.sv                             | 双发射测试平台                           |
| tb_lsu_direct.sv / tb_urt.sv / tb_soc_smoke.sv             | 子模块 smoke                             |
| sram_model.sv                                              | 板级 SRAM 行为模型                       |
| KonataTrace.sv                                             | 19 lane Konata v4 日志生成               |
| compare_commit.py                                          | RTL 与 emu commit trace 对照             |
| stream.S / mixed.S / matrix.S / crypto.S / cpu_lsu_smoke.S | 汇编测试                                 |
| isa_decode_audit.sv                                        | ISA 译码审计                             |
| README.md                                                  | sim 子项目说明                           |
| tb_autotest.sv / tb_rau2.sv                                | 自动测试与双发射 RAU2 测试平台           |

### emu（参考仿真器）

| 文件                       | 用途                                    |
| -------------------------- | --------------------------------------- |
| src/cpu.c                  | 指令步进、Commit 与性能类别             |
| src/mem.c                  | 内存镜像/UART 脚本                      |
| src/test.c                 | .test 配置解析                          |
| tests/*.test               | fib/stream/mixed/matrix/crypto 参考用例 |
| inc/cpu.h / mem.h / test.h | 公共结构定义                            |
| compile_commands.json      | 构建数据库（生成物）                    |

### asm（汇编与 supervisor）

| 路径                | 用途                                                        |
| ------------------- | ----------------------------------------------------------- |
| sample/             | 用户样例                                                    |
| supervisor/kernel/  | supervisor 内核、异常入口、shell、链接脚本                  |
| supervisor/utility/ | 二进制转 MIF、matrix/混合数据生成、CryptoNight 参考数据生成 |
| supervisor/sim/     | case JSON、测试套件描述、串口终端工具（term/）              |

### doc

| 文件                                 | 用途                    |
| ------------------------------------ | ----------------------- |
| GOAL_ITERATIONS.md                   | 目标/约束与全部迭代记录 |
| OPTIMIZATION.md / BYPASS_ANALYSIS.md | 优化与旁路分析          |
| DUALISSUE2.md                        | 双发射 v2 设计          |
| design.md / la32r.md / supervisor.md | 设计/ISA/协议文档       |
| *.png / cpu.drawio.svg               | 性能画像与结构图        |

### run_vivado 与 src/vivado_cannot

| 文件                                                           | 用途                                     |
| -------------------------------------------------------------- | ---------------------------------------- |
| run_vivado/flow/create_vivado_project.tcl                      | 创建工程                                 |
| run_vivado/flow/implement_design.tcl                           | 实现+报告                                |
| run_vivado/flow/generate_bitstream.tcl                         | 生成比特流                               |
| run_vivado/flow/check_timing.py / lint_hdl.py                  | 时序/HDL 检查                            |
| run_vivado/constraints/thinpad_top.xdc                         | 引脚/时钟/MAX_FANOUT 约束                |
| run_vivado/project/、*.log/*.jou                               | 本地 Vivado 工程与日志（生成物，不提交） |
| src/vivado_cannot/implement_fpga.tcl / implement_wrapper.tcl   | 子模块综合实验                           |
| src/vivado_cannot/generate_clk_boost.tcl / set_freq_define.tcl | clk_boost IP 与 FREQ 定义                |
| src/vivado_cannot/build_vivado.sh / build_thinpad_fpga.sh      | 频率构建入口                             |

## 三、完整跟踪文件清单（用途）

| 路径                                                   | 用途                                                                  |
| ------------------------------------------------------ | --------------------------------------------------------------------- |
| .gitignore                                             | 仓库根：AGENTS.md 工作指南、CI 配置、.gitignore、slang 配置、设计 PDF |
| .gitlab-ci.yml                                         | GitLab CI（HDL lint 与时序检查）                                      |
| .slang/server.json                                     | 仓库根：AGENTS.md 工作指南、CI 配置、.gitignore、slang 配置、设计 PDF |
| .slang/slang_flags.f                                   | 仓库根：AGENTS.md 工作指南、CI 配置、.gitignore、slang 配置、设计 PDF |
| AGENTS.md                                              | 仓库工作指南                                                          |
| Makefile                                               | 仓库根：AGENTS.md 工作指南、CI 配置、.gitignore、slang 配置、设计 PDF |
| README.md                                              | 仓库根：AGENTS.md 工作指南、CI 配置、.gitignore、slang 配置、设计 PDF |
| asm/Makefile                                           | 汇编与 supervisor 构建入口                                            |
| asm/sample/Makefile                                    | 用户样例汇编                                                          |
| asm/sample/user-sample.s                               | 用户样例汇编                                                          |
| asm/supervisor/.auto_test/test.py                      | supervisor 内核、测试、utility、sim/term 工具                         |
| asm/supervisor/.gitignore                              | supervisor 内核、测试、utility、sim/term 工具                         |
| asm/supervisor/build_all.sh                            | supervisor 内核、测试、utility、sim/term 工具                         |
| asm/supervisor/kernel/Makefile                         | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/include/exception.h              | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/include/regdef.h                 | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/include/shell.h                  | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/kern/evec.S                      | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/kern/init.S                      | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/kern/kernel.ld                   | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/kern/shell.S                     | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/kern/test.S                      | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/kern/utils.S                     | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/merge_test.py                    | 内核源码、链接脚本、异常/启动/测试汇编                                |
| asm/supervisor/kernel/test/.gitignore                  | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/crypto/README.md            | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/crypto/expected.bin         | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/crypto/uart_in.bin          | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/fib/README.md               | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/fib/expected.bin            | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/fib/fib.S                   | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/matrix/A.bin                | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/matrix/B.bin                | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/matrix/C_expected.bin       | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/matrix/README.md            | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/matrix/uart_in.bin          | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/mixed/README.md             | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/mixed/expected.bin          | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/mixed/expected.sig          | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/mixed/uart_in.bin           | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/stream/README.md            | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/stream/expected.bin         | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/stream/input.bin            | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/kernel/test/stream/uart_in.bin          | 四项 workload 的输入/期望/UART 脚本                                   |
| asm/supervisor/sim/README.md                           | supervisor case JSON 与测试套件                                       |
| asm/supervisor/sim/cases/cryptonight.json              | supervisor case JSON 与测试套件                                       |
| asm/supervisor/sim/cases/fibonacci.json                | supervisor case JSON 与测试套件                                       |
| asm/supervisor/sim/cases/matrix.json                   | supervisor case JSON 与测试套件                                       |
| asm/supervisor/sim/cases/mixed.json                    | supervisor case JSON 与测试套件                                       |
| asm/supervisor/sim/cases/simple.json                   | supervisor case JSON 与测试套件                                       |
| asm/supervisor/sim/cases/stream.json                   | supervisor case JSON 与测试套件                                       |
| asm/supervisor/sim/suite.json                          | supervisor case JSON 与测试套件                                       |
| asm/supervisor/term/README                             | 串口终端工具                                                          |
| asm/supervisor/term/term.py                            | 串口终端工具                                                          |
| asm/supervisor/term/term_win.py                        | 串口终端工具                                                          |
| asm/supervisor/utility/bin_to_mem.py                   | 二进制/MIF/矩阵/混合/流/CryptoNight 数据生成                          |
| asm/supervisor/utility/crypto/gen_cryptonight.c        | 二进制/MIF/矩阵/混合/流/CryptoNight 数据生成                          |
| asm/supervisor/utility/fibonacci/fibonacci.S           | 二进制/MIF/矩阵/混合/流/CryptoNight 数据生成                          |
| asm/supervisor/utility/matrix/gen_matrix.py            | 二进制/MIF/矩阵/混合/流/CryptoNight 数据生成                          |
| asm/supervisor/utility/mixed/gen_mixed.py              | 二进制/MIF/矩阵/混合/流/CryptoNight 数据生成                          |
| asm/supervisor/utility/stream/gen_stream.py            | 二进制/MIF/矩阵/混合/流/CryptoNight 数据生成                          |
| bak/ALU.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/BSE.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/BUS.svh                                            | 重构前 RTL 备份（只读参考）                                           |
| bak/CFG.svh                                            | 重构前 RTL 备份（只读参考）                                           |
| bak/CPU.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/EXT.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/IFU.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/ISA.svh                                            | 重构前 RTL 备份（只读参考）                                           |
| bak/ISU.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/LSU.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/MUL.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/RAM.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/SEG7_LUT.v                                         | 重构前 RTL 备份（只读参考）                                           |
| bak/SKD.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/URT.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/WBU.sv                                             | 重构前 RTL 备份（只读参考）                                           |
| bak/async.v                                            | 重构前 RTL 备份（只读参考）                                           |
| bak/filelist.f                                         | 重构前 RTL 备份（只读参考）                                           |
| bak/thinpad_top.v                                      | 重构前 RTL 备份（只读参考）                                           |
| bak/xilinx_ip/.gitignore                               | 重构前 RTL 备份（只读参考）                                           |
| bak/xilinx_ip/clk_boost/clk_boost.xci                  | 重构前 RTL 备份（只读参考）                                           |
| design.pdf                                             | 设计文档 PDF                                                          |
| doc/BYPASS_ANALYSIS.md                                 | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/Crypto1.png                                        | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/Crypto2.png                                        | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/DUALISSUE2.md                                      | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/GOAL_ITERATIONS.md                                 | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/Matrix1.png                                        | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/OPTIMIZATION.md                                    | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/Stream1.png                                        | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/cpu.drawio.svg                                     | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/design.md                                          | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/la32r.md                                           | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| doc/supervisor.md                                      | 设计/优化/迭代/ISA/supervisor 文档与图片                              |
| emu/Makefile                                           | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/compile_commands.json                              | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/inc/cpu.h                                          | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/inc/mem.h                                          | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/inc/test.h                                         | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/src/cpu.c                                          | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/src/main.c                                         | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/src/mem.c                                          | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/src/test.c                                         | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/tests/crypto.test                                  | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/tests/fib.test                                     | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/tests/matrix.test                                  | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/tests/mixed.test                                   | 参考指令仿真器（src/inc/tests/build）                                 |
| emu/tests/stream.test                                  | 参考指令仿真器（src/inc/tests/build）                                 |
| run_vivado/constraints/thinpad_top.xdc                 | 板级约束                                                              |
| run_vivado/flow/check_timing.py                        | 工程创建/实现/bitstream/检查脚本                                      |
| run_vivado/flow/create_vivado_project.tcl              | 工程创建/实现/bitstream/检查脚本                                      |
| run_vivado/flow/generate_bitstream.tcl                 | 工程创建/实现/bitstream/检查脚本                                      |
| run_vivado/flow/implement_design.tcl                   | 工程创建/实现/bitstream/检查脚本                                      |
| run_vivado/flow/lint_hdl.py                            | 工程创建/实现/bitstream/检查脚本                                      |
| run_vivado/simulation/imports/CFImemory64Mb_bottom.mem | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/imports/CFImemory64Mb_top.mem    | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/28F640P30.v                  | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/clock.v                      | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/cpld_model.v                 | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/flag_sync_cpld.v             | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/include/BankLib.h            | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/include/CUIcommandData.h     | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/include/TimingData.h         | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/include/UserData.h           | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/include/data.h               | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/include/def.h                | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/sram_model.v                 | 原始 Vivado 仿真平台与器件行为模型                                    |
| run_vivado/simulation/new/tb.sv                        | 原始 Vivado 平台测试平台                                              |
| sim/.gitignore                                         | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/KonataTrace.sv                                     | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/Makefile                                           | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/README.md                                          | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/compare_commit.py                                  | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/cpu_lsu_smoke.S                                    | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/crypto.S                                           | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/isa_decode_audit.sv                                | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/matrix.S                                           | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/mixed.S                                            | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/sram_model.sv                                      | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/stream.S                                           | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_autotest.sv                                     | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_cpu.sv                                          | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_cpu2.sv                                         | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_lsu_direct.sv                                   | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_rau2.sv                                         | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_soc_smoke.sv                                    | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_supervisor.sv                                   | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_supervisor2.sv                                  | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| sim/tb_urt.sv                                          | Verilator 仿真子项目（testbench/模型/Konata/汇编测试）                |
| src/soc/BSE.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/BUS.svh                                        | 活动 RTL（详见上文）                                                  |
| src/soc/CFG.svh                                        | 活动 RTL（详见上文）                                                  |
| src/soc/CPU.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/EXT.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/EXT_CACHE.sv                                   | 活动 RTL（详见上文）                                                  |
| src/soc/IFU.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/ISA.svh                                        | 活动 RTL（详见上文）                                                  |
| src/soc/LSU.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/MUL.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/RAM.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/RRU.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/URT.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/XIU.sv                                         | 活动 RTL（详见上文）                                                  |
| src/soc/async.v                                        | 活动 RTL（详见上文）                                                  |
| src/soc/dual/BPU2.sv                                   | 实验性双发射 RTL（不在 filelist）                                     |
| src/soc/dual/CPU2.sv                                   | 双发射 CPU 顶层（实验）                                               |
| src/soc/dual/IFU2.sv                                   | 实验性双发射 RTL（不在 filelist）                                     |
| src/soc/dual/RAU2.sv                                   | 实验性双发射 RTL（不在 filelist）                                     |
| src/soc/dual/RFU2.sv                                   | 实验性双发射 RTL（不在 filelist）                                     |
| src/soc/dual/XIU1.sv                                   | 实验性双发射 RTL（不在 filelist）                                     |
| src/soc/filelist.f                                     | 活动 RTL（详见上文）                                                  |
| src/soc/thinpad_top.v                                  | 活动 RTL（详见上文）                                                  |
| src/soc/xilinx_ip/clk_boost/clk_boost.xci              | clk_boost 时钟 IP 生成物                                              |
| src/vivado_cannot/build_thinpad_fpga.sh                | 独立子模块综合/频率实验脚本                                           |
| src/vivado_cannot/build_vivado.sh                      | 独立子模块综合/频率实验脚本                                           |
| src/vivado_cannot/generate_clk_boost.tcl               | 独立子模块综合/频率实验脚本                                           |
| src/vivado_cannot/implement_fpga.tcl                   | 独立子模块综合/频率实验脚本                                           |
| src/vivado_cannot/implement_wrapper.tcl                | 独立子模块综合/频率实验脚本                                           |
| src/vivado_cannot/set_freq_define.tcl                  | 独立子模块综合/频率实验脚本                                           |
