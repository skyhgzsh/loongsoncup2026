# 仓库指南

本仓库是 **NSCSCC 2026 个人赛初赛** LoongArch 或 MIPS SoC 设计提交模板，目标器件为 Xilinx Artix-7（xc7a200tfbg676-2）。

## 项目结构与模块组织

```
src/soc/                  RTL 重构中的活动源码（顶层模块：thinpad_top，当前待创建）
bak/soc/                  重构前 RTL 的完整备份，不作为当前构建输入
src/soc/xilinx_ip/        Xilinx IP 核（.xci / .xcix），每个 IP 一个子目录
src/vivado_cannot/        Vivado 无法直接综合的 HDL（生成型网表、封装或说明）
run_vivado/
  constraints/            板级引脚、时钟及时序约束（.xdc）
  flow/                   Vivado TCL 自动化脚本与 CI 辅助工具
  simulation/             仿真模型与测试平台（tb.sv）
asm/                      汇编 Makefile 与决赛阶段功能测试源文件
doc/                      项目文档
  la32r.md                LA32R 龙芯杯个人赛指令集架构手册（指令描述 + 编码表附录）
```

## 构建、测试与开发命令

当前 `src/soc/` 正处于重构准备阶段，原 RTL 已保存到 `bak/soc/`；以下标准构建命令需在新 RTL 恢复到 `src/soc/` 后执行。

**创建 Vivado 工程** — 在 `run_vivado/` 目录下执行：

```
vivado -mode batch -source flow/create_vivado_project.tcl
```

从 RTL、IP 和约束生成 `run_vivado/project/thinpad_top.xpr`。

**实现与生成比特流** — 工程创建后执行：

```
vivado -mode batch -source flow/implement_design.tcl
vivado -mode batch -source flow/generate_bitstream.tcl
```

**HDL 语法检查**（基于 Verilator，CI 中运行）：

```
python3 run_vivado/flow/lint_hdl.py run_vivado/project/thinpad_top.xpr
```

执行 Verilog 语法检查、编码转换及设计合理性检查（可达模块检测、占位代码检测）。

**时序检查**：

```
python3 run_vivado/flow/check_timing.py <时序总结报告>
```

提取最差负时序裕量（WNS），非正时给出警告。

**汇编构建** — 在 `asm/` 目录下执行：

```
make -f Makefile_la    # LoongArch
make -f Makefile_mips  # MIPS
```

从 `.s` 源文件生成 `.elf` 和 `.bin`。决赛阶段将目标架构的 Makefile 重命名为 `Makefile`。

## 独立 Vivado 子模块测试

环境默认假定 Vivado 2019.2 已经在 `PATH` 中，不在脚本中加载版本化的 `settings64.sh`。

`src/vivado_cannot/implement_fpga.tcl MODULE FREQ_MHZ` 直接将指定 RTL 子模块作为 top，使用输入端口 `clk` 的时钟约束完成综合、布局、绕线并生成报告。该流程不加载 `thinpad_top`、板级约束或 `clk_boost` IP：

```
vivado -mode batch -source src/vivado_cannot/implement_fpga.tcl \
  -tclargs MUL 125
```

`src/vivado_cannot/implement_wrapper.tcl MODULE FREQ_MHZ` 会生成 `<MODULE>_Wrapper`，除 `clk` 和 `rst` 外的输入先打一拍传给 DUT，DUT 输出再打一拍连接到 wrapper 输出：

```
vivado -mode batch -source src/vivado_cannot/implement_wrapper.tcl \
  -tclargs IFU 150
```

两种流程的报告均位于小写 `fpga/` 下，分别使用 `TIMESTAMP-MODULE-FREQ/` 和 `TIMESTAMP_MODULE_Wrapper_FREQ/` 目录。报告包含利用率、时序总结和输出端延迟报告。Vivado 2019.2 不提供 `report_delay_calculation`，脚本会尝试执行该命令，并在不可用时使用针对输出端口的 `report_timing` 生成替代报告。

## 当前开发状态

RTL 重构开始前，原有 `src/soc/` 已移动到 `bak/soc/` 保存。重构期间应在新的 `src/soc/` 中建立活动 RTL；除非明确需要回归旧版本，不要直接把 `bak/soc/` 加入 Vivado 工程。

当前已有的外围调试和验证改动包括：

- `URT` 通过 `leds[15:0]`、`dpy0[7:0]`、`dpy1[7:0]` 输出 UART 访问和最近写入字节；`leds[0:5]` 为字节偏移访问锁存，`leds[6:13]` 与数码管显示最近一次 UART 写数据，`leds[15]` 表示发送使能。
- `SIMU` 下 `CPU` 分别从 `BSE`、`EXT`、`URT`、`ISU_NUL`、`ISU_WBU` 引出 commit。RAM/UART 读响应在 WBU 完成时报告，写请求在相应握手完成时报告。
- `sim/tb_cpu.sv` 和 `sim/tb_supervisor.sv` 支持 `+COMMIT_TRACE=PATH`；`emu` 支持 `--commit-trace PATH`，使用 `sim/compare_commit.py` 以 32 项环形窗口按 `cntr` 对照提交。
- UART、Fibonacci、supervisor 及综合仿真仍通过 `sim/Makefile` 运行。默认 `SIMU=1` 会将串口 bit tick 加速为仿真时钟；这只能验证寄存器和协议路径，不能替代真实 115200 波特率的硬件测试。
- `run_vivado/constraints/thinpad_uart_debug.xdc` 只包含新增 LED/数码管端口约束；板级完整引脚定义仍由外部 `thinpad_top_extra.xdc` 提供。

`run_vivado/flow/` 属于既有标准流程，未经维护者确认不得修改。重构和独立子模块实验应优先使用 `src/vivado_cannot/` 下的脚本。

## 编码风格与命名规范

- **顶层模块**：必须命名为 `thinpad_top`。
- **Verilog/SystemVerilog**：每个模块放在独立文件中，文件名与模块名一致。
- **IP 核**：每个 Xilinx IP 放在 `src/soc/xilinx_ip/` 下的独立目录中，仅提交 `.xci` 或 `.xcix` 文件。
- **约束文件**：使用 `run_vivado/constraints/` 下的 `.xdc` 文件。
- **语法检查**：Verilator 以 `-Wall` 运行，并抑制若干警告（DECLFILENAME、PINCONNECTEMPTY、UNUSED）。CI 要求无 lint 错误。

## 测试规范

- 仿真使用 `run_vivado/simulation/new/tb.sv` 作为测试平台，配合提供的行为模型（SRAM、CPLD、Flash）。
- CI 自动运行 HDL 语法检查（`lint_hdl.py`）和时序报告检查，两项均须通过。
- 决赛阶段在 `asm/` 目录编写汇编功能测试程序。

## 指令集架构文档

项目文档位于 `doc/` 目录。`doc/la32r.md` 是 LA32R 精简指令集架构手册，包含：

- **第 1 章**：龙芯架构概述、指令编码格式、汇编助记格式、指令名缩写规则
- **第 2 章**：46 条基础整数指令（算术、移位、转移、访存）及 1 条系统指令 CPUCFG 的完整功能描述与伪代码
- **附录**：指令码一览 — 按操作码分类的完整编码表，每列按位域拆分 `[31:26] [25:22] [21:15] [14:10] [9:5] [4:0]`

## 提交与 Pull Request 规范

- 使用祈使语气、一般现在时的提交信息（如 `Add ...`、`Fix ...`、`Permit ...`），与现有历史保持一致。
- 每次提交保持聚焦，内容独立。

## CI 与工作流

- GitLab CI 通过 `.gitlab-ci.yml` 和远程模板（`nscscc2026_grs/template/ci-template`）配置。
- CI 在非 main 分支和 tag 上运行；main 分支的流水线被抑制。
- **请勿擅自修改** `.gitlab-ci.yml` 和 `run_vivado/flow/**` 下的文件，除非经维护者确认。

## 文件提交限制

**禁止提交**：Vivado 工程目录（`project/`、`.Xil/`、`*.runs/`、`*.cache/`）、IP 用户文件、DCP 文件、网表文件、stub 文件等。完整排除列表见 `.gitignore`。
