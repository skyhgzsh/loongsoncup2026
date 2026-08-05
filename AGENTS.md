# 仓库工作指南

本仓库是 NSCSCC 2026 个人赛初赛 LoongArch/MIPS SoC 提交模板，目标器件为
Xilinx Artix-7 `xc7a200tfbg676-2`。当前活动设计是 `src/soc/` 中的
SystemVerilog/Verilog RTL；`bak/soc/` 只保存重构前版本，不能作为默认构建输入。

## 总体原则

- 顶层模块名固定为 `thinpad_top`，活动 RTL 必须从 `src/soc/filelist.f` 可达。
- 修改应集中在完成任务所需的目录。不要因格式化或试验修改无关文件。
- 保留工作区中已有的用户修改；不要使用 `git reset --hard`、`git checkout --`
  等方式覆盖它们。
- 手工编辑使用 `apply_patch`。默认使用 ASCII；本文件使用中文是因为它本身是
  中文仓库指南。
- 新模块一个文件，文件名与模块名一致；SystemVerilog 类型和接口尽量定义在
  `CFG.svh`、`BUS.svh`、`ISA.svh` 等现有包中，不另起重复定义。
- 提交信息使用祈使语气和一般现在时，例如 `Add ...`、`Fix ...`、`Permit ...`。

## 目录地图

```text
src/soc/                  活动 RTL 和板级顶层
src/soc/xilinx_ip/        Xilinx IP 的 .xci/.xcix，仅保留 IP 描述
src/vivado_cannot/        独立子模块实验和生成型 Vivado 脚本
bak/soc/                  重构前 RTL 完整备份，只读参考
run_vivado/constraints/   板级引脚、时钟和时序约束
run_vivado/flow/          创建工程、综合实现、比特流和 CI 检查脚本
run_vivado/simulation/    原始 Vivado 仿真平台和器件行为模型
sim/                      Verilator 仿真、commit 对照和 RTL Konata 观察器
emu/                      LA32R 指令步进仿真器和参考 Konata 输出
asm/                      汇编样例、supervisor 内核和 workload 生成器
doc/                      LA32R 指令集及 supervisor 文档
fpga/、*/build/           本地实现、编译和仿真生成物，禁止提交
```

## `src/soc/` 活动 RTL

### 公共包和文件清单

- `CFG.svh`：时钟、地址空间、RAM/UART 常量、压缩 PC 类型，以及 `SIMU` 下的
`Commit_t`、Konata 阶段和 19 个观察 lane 定义。
- `BUS.svh`：IFU、ISU、各功能单元、LSU 和 WBU 之间的结构化 valid/ready 数据接口。
- `ISA.svh`：LA32R 指令字段、分类、立即数和预译码函数。
- `filelist.f`：Vivado/Verilator 使用的 RTL 顺序。新增可综合模块要加入此文件。

### 主流水线

- `thinpad_top.v`：板级唯一顶层，连接 50 MHz 时钟、复位、BaseRAM、ExtRAM 和 UART。
  `SIMU` 下只增加 debug/commit/Konata 线网，不改变板级端口。
- `CPU.sv`：连接 IFU、ISU、ALU/MUL/LSU 三个执行通道、WBU 以及所有 SKD；`SIMU` 下输出
  BSE/EXT/URT/WBU commit 和每拍的 `konata_lanes`、redirect counter。
- `IFU.sv`：两行指令缓存和 refill 请求，按照预测 PC 发射指令；`Commit.cntr` 从
  0 开始递增，`Commit.NPC` 保存预测下一条 PC。收到 ISU 的 `FuBju` redirect 时，采用传入的
  下一条 PC 和 counter，并清除 IFU 到 ISU 的错误路径缓冲。
- `ISU.sv`：接收 IFU 已完成的译码、检查寄存器依赖/忙闲状态并分发；`FuBju`
  在这里解析并向 IFU 传递预测错误指令的下一条 PC 及 `Commit.cntr + 1`，其执行结果
  与 `JIRL` 的 `PC+4` 链接值统一走 ALU。
- `SKD.sv`：两项 elastic buffer。`reg` 项在观察中属于它连接的下游流水级，额外
  的 skid 项以 `*_SKD` 阶段记录；flush 同时丢弃两项。
- `RBQ.sv`：通用 valid/ready 寄存器直出队列（`out_data` 由寄存器预取队首，
  输出路径无组合索引 MUX，支持任意深度，指针显式回绕）。当前实例化为 3 槽，
  用于 ISU→LSU 访存请求流，按序排队、不可冲刷。
- `ALU.sv`：加减、比较、逻辑和移位；同时承接 `FuBju` 的执行结果与 `JIRL`
  链接值，结果携带原 Commit 进入 WBU。仓库不再含独立 BJU 执行模块。
- `MUL.sv`：乘法的 s0、s1 两个内部寄存器阶段以及 WBU 输出；Konata 分别记录
  `MUL0_X`、`MUL1_X`、`MUL2_X`。
- `WBU.sv`：LSU、MUL、ALU 的优先级汇合和写回 ISU；WBU 是寄存器结果的体系
  结构完成点。

### 存储器和外设

- `LSU.sv`：按地址域路由 BaseRAM、ExtRAM 和 UART，管理 response slot，并在
  `SIMU` 下暴露物理 RAM 写完成、UART 写接受和 UART 读响应观察信号。
- `BSE.sv`、`EXT.sv`：BaseRAM/ExtRAM 各自的异步 SRAM 控制器（内联实现，不再
  共享 RAM 模块）。写请求在 SRAM 工作周期结束时产生完成 commit；读数据在
  response 到达 WBU 时完成体系结构提交。两者的请求/响应状态机相互独立，
  不要把状态合并。
- `async.v`：UART 异步收发器和波特率 tick；`SIMU` 下 bit tick 会加速为一个仿真
  时钟，只能验证寄存器/协议路径，不能替代真实 115200 波特率硬件测试。
- `URT.sv`：16550 子集 UART 的寄存器与 LSU 握手封装，串行收发委托给
  `async.v` 的 `async_transmitter`/`async_receiver`；写 `+3=0x03` 后才允许
  发送，`+5` 提供 RX_READY/TX_READY/TX_EMPTY。
- `SEG7_LUT.v`：数码管译码逻辑。板级 UART debug LED/数码管约束位于
  `run_vivado/constraints/`，完整额外引脚文件由板级环境提供。

### `SIMU` commit/Konata 约定

`Commit_t` 由 `cntr`、`PC`、原始 32 位 `inst`、预测或解析后的 `NPC`、访存字段
`addr/len/wen/sign`、结果 `data` 和目的寄存器 `rd` 组成。所有流水寄存器都应携带
同一 Commit，结果产生单元只更新 `data`，LSU 只更新访存字段。

`sim/KonataTrace.sv` 在每个有效仿真时钟采样 CPU 暴露的 27 个 lane，生成 Kanata v4
日志。普通单拍单元采用 `U + 模块字`：IFU=`F`、ISU=`S`、
ALU=`A`、MUL=`M`、LSU=`L`、BSE=`B`、EXT=`E`、URT=`U`、WBU=`W`，
对应 `UF/US/UA/UL/UB/UE/UU`，多拍乘法使用 `UM0/UM1/UM2`。skid 阶段采用
`S + 源模块字 + 目的模块字`，当前为 `SFS/SSA/SSM/SWS`；ISU→LSU 的
`RBQ` 每个槽以 `QSL` 记录等待中的请求（至多 8 个槽 lane，阶段名统一）；
功能单元到 WBU
之间不再插入 skid buffer，直接记录 `RAW/RMW/RLW` register 阶段。
FU 到 WBU 的普通 register 采用 `R + 源模块字 + W`，即 `RAW/RMW/RLW`；
WBU 到 ISU 的完成点使用 `UW`。如果同一拍同时观察到 `UW` 和对应的 `R*W`，
汇总器按阶段优先级保留 `UW`，因此日志中的 `UW` 覆盖该拍的 register 阶段：

- `I`/`L type=0` 使用 IFU 的 PC、原始指令和预测 NPC 建立操作；
- IFU、ISU、ALU、MUL、LSU、BSE/EXT/URT、WBU 及所有额外 skid 项均可形成上述阶段；
- 物理完成输出 `R ... 0`，分支 redirect 会对 `flush_cntr` 及之后的活动操作输出
  `R ... 1`；
- 每 `KONATA_PERIOD` 个 CPU 周期采集开头 `KONATA_SAMPLE` 个周期，默认每 200000
  周期采集 200 周期；样本末尾仍在途的操作会标记 `sample=truncated` 后关闭，下个
  样本从当前 Commit lane 重建；
- `L type=0` 先输出 `asm=...`，随后输出 `PC`、原始 `inst=xxxxxxxx` 和预测
  `pred_NPC`；译码仅覆盖当前 RTL 支持的 LA32R 子集，未知编码保留为
  `.word 0x...`；空闲和未采样周期折叠为 `C` 增量；
- 输出默认位于 `sim/build/konata/`，该目录被忽略，不应提交 gzip 日志或 Verilator
  中间文件。

## `bak/soc/` 参考版本

这里是重构前完整 RTL。需要核对接口、Commit 传播、时序语义时可以阅读；除非进行
明确的回归比较，不要把 `bak/soc/` 加入 Vivado 工程、`filelist.f` 或仿真命令。

## `src/vivado_cannot/` 独立实验

- `implement_fpga.tcl MODULE FREQ_MHZ`：以指定模块为 top，给 `clk` 施加约束，执行
  综合、布局、绕线并输出报告。
- `implement_wrapper.tcl MODULE FREQ_MHZ`：生成 `<MODULE>_Wrapper`，对 DUT 输入和
  输出各打一拍，适合测试 IFU、ISU、MUL、CPU 等模块边界。
- `generate_clk_boost.tcl`、`build_vivado.sh`：生成/调用实验工程的辅助脚本。

环境默认使用 Vivado 2019.2，假定 `vivado` 已在 `PATH`，脚本不加载版本化
`settings64.sh`。报告写入小写 `fpga/` 的时间戳目录；目录、工程、DCP 和网表均不提交。
Vivado 2019.2 没有 `report_delay_calculation` 时，wrapper 脚本使用输出端口
`report_timing` 作为替代报告。

## `run_vivado/` 标准流程

不要未经维护者确认修改 `run_vivado/flow/**` 或 `.gitlab-ci.yml`。

在 `run_vivado/` 中执行：

```bash
vivado -mode batch -source flow/create_vivado_project.tcl
vivado -mode batch -source flow/implement_design.tcl
vivado -mode batch -source flow/generate_bitstream.tcl
python3 flow/lint_hdl.py project/thinpad_top.xpr
python3 flow/check_timing.py <timing-summary.rpt>
```

`create_vivado_project.tcl` 从 `src/soc/` 扫描 RTL、从 `src/soc/xilinx_ip/` 加载
`.xci/.xcix`、从 `constraints/` 加载 `.xdc`，并把 top 固定为 `thinpad_top`。
`lint_hdl.py` 会转码、生成 IP black-box stub、运行 Verilator 并检查不可达模块和
占位实现；stub 只在临时 lint 目录生成。`check_timing.py` 提取 WNS，WNS 非正时
发出警告。

`run_vivado/simulation/new/` 保存原始 Vivado 平台的 SRAM、CPLD、Flash、时钟和
测试平台；它与 `sim/` 的 Verilator 测试不是同一套输入。

## `sim/` Verilator 仿真子项目

默认 `SIMU=1`、`FREQ=200000000`，SRAM 控制目标为 67 MHz。常用命令：

```bash
make -C sim lint
make -C sim isa-decode-audit
make -C sim fib FREQ=200000000
make -C sim run ARGS="+BSE_HEX=build/fib.mem +CYCLES=10000 +CHECK_FIB"
make -C sim supervisor-stream
make -C sim supervisor-mixed
make -C sim supervisor-matrix
make -C sim supervisor-crypto
```

`tb_cpu.sv` 适合 Fibonacci、stream/matrix/mixed/crypto 的直接 RAM 仿真；
`tb_supervisor.sv` 注入 supervisor UART 脚本并检查四项 workload；`sram_model.sv`
提供板级同步 SRAM 行为模型。`tb_lsu_direct.sv`、`tb_urt.sv` 和相关 smoke 汇编
用于 LSU/UART 快速回归。

commit 对照：

- `+COMMIT_TRACE=PATH` 在两个 testbench 中写出十字段 commit 流；
- `emu --commit-trace PATH` 写出同格式参考流；
- `python3 sim/compare_commit.py <rtl> <emu> --window 32` 按 `cntr` 在 32 项环形
  窗口内比较，窗口外或乱序提交会报错。

生成四项 RTL Konata 日志（默认 230 MHz 仿真配置）：

```bash
make -C sim konata-all FREQ=200000000
```

这会执行 `konata-stream`、`konata-mixed`、`konata-matrix`、`konata-crypto`，并生成
`sim/build/konata/{stream,mixed,matrix,crypto}.rtl.konata.gz`。日志是本地分析产物，
由 `.gitignore` 排除；可用 `/nfs/home/hugezhi/toolchain/Konata` 的 OnikiriParser
或 Konata GUI 打开。RTL 默认每 200000 周期采集 200 周期，可用
`KONATA_PERIOD`/`KONATA_SAMPLE` 覆盖；emu 仍按独立的
`KONATA_START`/`KONATA_COUNT` 指令窗口工作。

## `emu/` LA32R 参考仿真器

`emu/src/cpu.c` 执行指令步进、产生 Commit 和性能类别；`mem.c` 处理内存镜像，
`test.c` 解析 `emu/tests/*.test`。`emu/inc/` 保存公共结构。构建和运行：

```bash
make -C emu
(cd emu && ./build/la32r-emu tests/fib.test)
make -C emu konata-all
```

模拟器的 `--konata-trace/--konata-start/--konata-count` 输出是功能参考轨迹，包含
寄存器 `W` 依赖，但不等同于 RTL 的真实周期和 SKD 占用；RTL Konata 以
`sim/KonataTrace.sv` 为准。每条 emulator 操作会带有
`model=functional-step` 详细标签，防止被误认为 CPU 流水日志。`emu/build/` 及其
gzip 输出不提交。

## `asm/` 汇编和 workload

- `asm/Makefile`：统一入口，调用 `sample/` 和 `supervisor/kernel/`。
- `asm/sample/`：用户样例及其 LoongArch ELF/BIN 构建。
- `asm/supervisor/kernel/`：supervisor 内核、异常入口、shell、链接脚本和测试入口；
  `CACHE_MODE=auto` 是当前仿真默认配置。`build/` 中的 ELF、BIN、MIF、反汇编为生成物。
- `asm/supervisor/kernel/test/`：Fibonacci、stream、matrix、mixed、crypto 的输入、
  期望结果、UART 脚本和说明。
- `asm/supervisor/utility/`：二进制转 MIF、矩阵/混合数据生成和 CryptoNight 参考数据
  生成器。
- `asm/supervisor/sim/`：supervisor case JSON 和测试套件描述；`term/` 是串口终端工具。

工具链默认是 `loongarch32r-linux-gnusf-`，可通过 `GCCPREFIX` 覆盖。单独构建：

```bash
make -C asm
make -C asm/supervisor/kernel CACHE_MODE=auto all
```

MIPS/LoongArch 决赛阶段的架构 Makefile 以仓库实际提供的入口为准，不要把构建产物
加入提交。

## `doc/` 文档

- `doc/la32r.md`：LA32R 概述、指令格式、46 条基础整数指令和 CPUCFG，以及编码附录。
- `doc/supervisor.md`：supervisor 启动、UART 协议、测试和镜像说明。

修改译码或 Commit 字段前先对照 `doc/la32r.md`，不要凭记忆改变指令位域。

## 测试和 CI 要求

- 每次 RTL 改动至少运行 `make -C sim lint` 和一个相关仿真；改动 Commit/流水线时
  运行 Fibonacci 以及至少一个 supervisor workload，并检查 Konata 可解析。
- Verilator 使用 `-Wall -Wno-fatal`，只对既有的 `DECLFILENAME`、`UNUSED`、
  `PINCONNECTEMPTY` 等噪声告警抑制；新增 lint error 必须修复，不能扩大抑制范围。
- GitLab CI 由 `.gitlab-ci.yml` 和远程模板驱动，检查 HDL lint 和时序报告。不要绕过
  CI，也不要提交本地 Vivado 工程。
- 真实板卡测试必须使用真实时钟和 UART 波特率；`SIMU` 的加速 UART 仅用于仿真。

## 提交限制

禁止提交以下内容：

- `run_vivado/project/`、`.Xil/`、`*.runs/`、`*.cache/`、`ip_user_files/`；
- `fpga/` 报告工程、DCP、网表、bitstream、IP 用户文件和自动生成 stub；
- `sim/build/`、`emu/build/`、`asm/**/build/`、MIF/ELF/BIN/反汇编等构建产物；
- 未经维护者确认修改的 `.gitlab-ci.yml` 和 `run_vivado/flow/**`。

提交前使用 `git status --short` 和 `git diff --check` 检查范围与空白；只提交源码、
约束、测试源和必要文档。
