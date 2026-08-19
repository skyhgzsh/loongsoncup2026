# 2026年龙芯杯个人赛设计报告

中国科学院大学 胡格致 2026144300010292

## 1. 简介

本项目是一套包含处理器核心及相关基础设施的完整项目。
其中，本设计的处理器是一颗基于 LA32R 指令集的单发射六级部分乱序处理器；并配套功能验证、性能评估和上板验证等基础设施用于快速迭代。

## 2. 处理器核

当前处理器设计位于 `src/soc/`，其内包含处理器核的头文件和模块文件。

该设计的最高稳定频率为 `191.7 MHz`。在该频率下，四项 supervisor workload 预计执行耗时为约 43.1M 周期，按 191.7 MHz 折合约 225 ms；在FPGA板上实测记录为 229 ms。

### 2.1 流水线总览

- 前端：`IFU`模块 负责取指、指令缓存和预译码；`RRU`文件内部依次为：
  - `RAU`模块 负责重命名
  - `RFU`模块 负责寄存器堆读写
  - `BPU`模块 负责旁路捕获和发准备；
- 后端：`XIU`模块 负责具体执行指令并继续分发给其他功能模块：
  - 其中，ALU算数指令和BJU分支跳转指令直接在 `XIU`模块内部执行完毕
  - MUL乘法指令另外分发到 `MUL` 乘法器
  - LSU访存指令会在 `XIU`模块 内计算访存地址，并将请求发送到 `LSU`访存模块
  - 上述指令执行完毕后，会送到 `RRU` 内的 `WBU`模块。该模块按 `LSU > MUL > ALU` 优先级汇合执行结果，将退休的指令完成写回，并维护空闲列表。

![处理器设计图](cpu.drawio.svg)

图的可编辑 drawio 版本为 [cpu.drawio](cpu.drawio)；SVG 与 drawio 均包含模块包含关系、流水线连接和每条连接上传送的数据内容。

所有流水级之间使用 `BUS.svh` 定义的结构化 valid/ready 接口。

在仿真调试中每个在途指令携带一份 `Commit_t`（仅 `SIMU` 下存在），
其由 `cntr`、`PC`、原始 32 位 `inst`、`NPC`、访存字段 `addr/len/wen/sign`、结果 `data` 和目的架构寄存器 `rd` 组成，
并在各个模块中更新对应字段的结果，并最终在WBU/LSU中完成提交。

### 2.2 公共头文件

#### 2.2.1 CFG.svh

定义全局常量与类型：

- 数据宽度 32 位，架构寄存器 32 个，物理寄存器 48 个（自由寄存器 16 个）；
- 初始 PC 为 `0x1C000000`；BaseRAM 基址 `0x1C000000`，ExtRAM 基址 `0x1C400000`，UART 基址 `0x1F000000`，每块 SRAM 4 MiB；
- 地址空间总宽 25 位，`PC_t` 为 21 位压缩 PC（`[22:2]`），`pc_ext()` 展开为 `0x1C000000 + {pc, 2'b0}`；
- `CLK_FREQ` 默认 191.7 MHz（可用 `` `FREQ `` 覆盖），`RAM_FREQ` 为 67 MHz；
- `SIMU` 下定义 `Commit_t`、`KonataStage_t`、`KonataLane_t` 和 32 个观察 lane。

#### 2.2.2 BUS.svh

定义各级握手数据结构：

- `IFU_RFU_t`：PC、rs1/rs2/rd、29 位压缩指令和 Commit；
- `RAU_RFU_t`：物理源寄存器、源类型、`ard/prd/old_wd`、功能单元、子操作、立即数、PC；
- `RFU_XIU_t`：`Rsrc_t`（物理寄存器号、数据、旁路类型）、目的重命名信息、功能单元字段；
- `XIU_MUL_t`、`XIU_LSU_t`：分别携带乘法两源和访存 `op/be_n/addr/data/Rs2`；
- `WBU_t`：`prd`、`old_wd`、`wdata`；
- `XIU_OUT_t`：分支 flush 有效位、目标 PC。

#### 2.2.3 ISA.svh

实现个人赛所需 LA32R 子集：`ADD.W/SUB.W/SLT/AND/OR/XOR/SLL.W/MUL.W`、`SLLI.W/SRLI.W`、`ADDI.W/ANDI/ORI`、`LD.B/LD.W/ST.B/ST.W`、`CPUCFG`、`LU12I.W/PCADDU12I`、`B/BL/JIRL/BEQ/BNE`。

- `inst_compress()`：把 32 位原始指令压缩为 29 位 `inst_t`；寄存器类指令保留 `Cate|Op|dc7|rs2|rs1|rd` 或立即数形式，跳转/分支使用打包目标字段；
- `inst_pre_decode()`：提取寄存器号并预测 `NPC`。默认顺序执行；`B/BL` 直接预测目标；`BNE` 预测跳转；`BEQ/JIRL` 预测顺序；
- `inst_op_decode()`：生成源类型、功能单元、子操作和立即数。`BNE` 以 `BjuBeq` 表达“预测跳转、相等时纠正到 `PC+4`”的语义，因此其立即数为顺序 PC 而非目标偏移。

### 2.3 前端

#### 2.3.1 IFU

接口：

| 方向   | 信号                                  | 说明                             |
| ------ | ------------------------------------- | -------------------------------- |
| in     | `clk/rst`                             | 时钟/复位                        |
| in     | `XIU_OUT_valid/data`                  | 分支 flush（目标 PC 与 counter） |
| out/in | `IFU_LSU_*` / `LSU_IFU_*`             | 指令缓存 refill 请求与响应       |
| out    | `IFU_RRU_valid/data`、`RRU_IFU_ready` | 预译码指令送入 RRU               |
| out    | `ifu_reg/skd_valid/data`              | Konata 观察                      |

逻辑：

- 两行指令缓存，每行 32 条指令；PC 被切分为 `top/tag/idx/off`，命中时输出 `inst_pre_decode()` 结果并推进 PCU；
- 未命中进入 `FILLING`，通过 LSU 逐字请求 32 条指令，压缩后写入缓存行；`rsp_off` 回绕时用 `rsp_end` 防止最后一拍用旧数据重写 word 0；
- 收到 flush 后 PCU 直接采用 `flush_PC`/`Commit.cntr`，并清空 IFU 到 RRU 的两项 elastic buffer；
- IFU 与 RRU 之间是 reg + skid 两项缓冲，`reg` 属于 IFU 阶段，`skid` 作为背压槽。

#### 2.3.2 RRU

接口：

| 方向 | 信号                                         | 说明                |
| ---- | -------------------------------------------- | ------------------- |
| in   | `clk/rst`                                    | 时钟/复位           |
| in   | `IFU_RRU_valid/data`，out `RRU_IFU_ready`    | 接收 IFU 预译码指令 |
| in   | `XIU_OUT_valid/data`                         | 分支 flush          |
| in   | `ALU/MUL/LSU_WBU_valid/data`，out 对应 ready | 三路写回输入        |
| out  | `RRU_IXU_valid/data`，in `IXU_RRU_ready`     | 发射槽到 XIU        |
| out  | `RFU_LSU_valid/data`，in `LSU_RFU_ready`     | store fast path     |
| out  | `rau/rfu/bpu/wbu_reg/skd_*`                  | Konata 观察         |
| out  | `wbu_done_valid/data`                        | SIMU 退休 commit    |

内部逻辑按 RAU、RFU、BPU、WBU 四部分：

**RAU（重命名）**

- `RAT[32]` 保存架构到物理寄存器映射；16 项自由寄存器 FIFO（`FLT`）；
- 每个非 `rd=0` 指令从 FIFO 头分配 `prd`，把 `old_wd` 随指令携带；退休时把 `old_wd` 归还 FIFO 尾；
- 初始化态把 `RAT[i]=i`，并把物理 32..47 装入自由表。

**RFU（寄存器读）**

- `PRF[48]` 保存物理寄存器数据；`RFU_state`/`WBU_state` 双位状态机表示物理寄存器是否“忙”；
- 源寄存器就绪判定为 `prs==0` 或 `RFU_state==WBU_state`；WBU 退休头可直接旁路到当前源；
- 立即数按 `src1_type/src2_type` 生成（寄存器、PC、低位符号扩展立即数、高位立即数）；
- 非就绪源记录 `old_Fu` 旁路来源，交给 BPU 在后续周期从对应写回总线捕获。

**BPU（旁路捕获与发射槽）**

- `reg_BPU_IXU`/`skd_BPU_IXU` 构成发射槽；`RRU_IXU` 组合输出给 XIU，XIU 同拍消费；
- 每次缓冲搬移都对 `Rs1/Rs2` 施加 WBU 头旁路和 ALU/MUL/LSU 三条写回总线的 Fu 旁路，使操作数就绪后无需额外等待。

**WBU（写回缓冲与退休）**

- 三路写回按 `LSU > MUL > ALU` 优先级汇入 reg + skid 两项缓冲；
- 退休时写入 `PRF[prd]`、翻转 `WBU_state[prd]`，并把 `old_wd` 归还自由表；`wbu_done` 即退休握手。

**flush 回滚**

- 收到注册后的 flush 广播后，状态机依次经过 `RAU_SKD -> RAU_REG -> RFU_SKD -> RFU_REG -> BPU_SKD -> BPU_REG`，按从新到旧顺序撤销各缓冲项：`RAT[ard]` 恢复为 `old_wd`、`prd` 归还自由表、`RFU_state/owner` 恢复；
- IFU 缓冲已由 IFU 在 flush 拍清空；WBU 缓冲中的老结果不撤销，回到 WORKING 后继续退休。

**store fast path**

- 当 RAU 当前项是零偏移 store、地址已就绪，且 RFU/BPU 槽中没有更老的 load 或分支时，直接把指令从 RFU 送到 LSU，不占 BPU 发射槽；
- 这样 ALU/MUL 工作可以在 store 排队期间继续发射；store 写数据仍可能未就绪，由 LSU 自己的写回旁路捕获。

### 2.4 执行

#### 2.4.1 XIU

接口：

| 方向 | 信号                                      | 说明                 |
| ---- | ----------------------------------------- | -------------------- |
| in   | `RRU_IXU_valid/data`，out `IXU_RRU_ready` | BPU 发射槽输入       |
| out  | `XIU_WBU_valid/data`，in `WBU_XIU_ready`  | ALU/BJU 结果         |
| out  | `XIU_MUL_valid/data`，in `MUL_XIU_ready`  | 乘法请求             |
| out  | `XIU_LSU_valid/data`，in `LSU_XIU_ready`  | 访存请求             |
| out  | `XIU_OUT_valid/data`                      | 注册一拍的分支 flush |
| out  | `xiu_wbu_reg/skd_*`                       | Konata 观察          |

逻辑：

- 发射条件：操作数就绪（LSU 只要求地址源就绪，写数据允许随后旁路）、对应功能单元 ready、且没有注册中的 flush；
- ALU 实现加/减/有符号比较/与/或/异或/逻辑左移/逻辑右移；
- BJU 处理：`B/BL` 不产生 flush（IFU 已预测目标），`JIRL` 恒 flush 到 `rs1 + imm`，`BEQ` 相等时 flush 到目标，`BNE` 相等时 flush 到 `PC+4`（因为 `BNE` 被预测跳转）；
- ALU/BJU 结果进入 reg + skid 两项 WBU 输出缓冲；BJU 的链接值为 `PC+4`；
- flush payload（`flush_q` + `flush_data_q`）单独注册一拍，避免组合环路，同时保证只冲刷已经发射的 BJU 之后的指令。

#### 2.4.2 MUL

接口：

| 方向 | 信号                                      | 说明           |
| ---- | ----------------------------------------- | -------------- |
| in   | `MUL_XIU_valid/data`，out `XIU_MUL_ready` | 乘法请求       |
| out  | `MUL_WBU_valid/data`，in `WBU_MUL_ready`  | 结果到 RRU WBU |
| out  | `mul_s0/s1/s2_*`                          | Konata 观察    |

逻辑：

- 两级寄存器流水：`s0` 捕获请求，`s1` 捕获乘积低 32 位；
- 用 18/14 位分解：`pp0 = a[17:0]*b[17:0]`，`pp1 = a[13:0]*b[31:18]`，`pp2 = a[31:18]*b[13:0]`，`prod = {pp0[31:18]+pp1[13:0]+pp2[13:0], pp0[17:0]}`；
- `s1` 被下游阻塞时 `s0` 也停止接收，反压回 XIU。

#### 2.4.3 LSU

接口：

| 方向      | 信号                                      | 说明             |
| --------- | ----------------------------------------- | ---------------- |
| in        | `IFU_LSU_valid/data`，out `LSU_IFU_ready` | IFU refill 请求  |
| out       | `LSU_IFU_valid/data`，in `IFU_LSU_ready`  | IFU refill 响应  |
| in        | `XIU_LSU_valid/data`，out `LSU_XIU_ready` | 发射槽访存请求   |
| in        | `RFU_LSU_valid/data`，out `LSU_RFU_ready` | store fast path  |
| out       | `LSU_WBU_valid/data`，in `WBU_LSU_ready`  | 读响应           |
| in        | `ALU/MUL_WBU_valid/data`                  | store 写数据旁路 |
| inout/out | BaseRAM/ExtRAM 引脚、`txd/rxd`            | 物理接口         |
| out       | `lsu_req_valid/data`、trace/commit        | Konata/SIMU 观察 |

逻辑：

- 按 `addr[24:22]` 路由：BaseRAM=000、ExtRAM=001、UART=111；IFU 只用 bit22 区分 Base/Ext；
- 统一请求槽 `reg_xiu_req` 捕获 XIU 或 fast-path 请求；store 写数据未就绪时可进入两项目 pend 队列，把槽让给更年轻的 load；
- 对槽、pend 队列、fast 槽中的 store 持续用 ALU/MUL/LSU 写回总线重解析 `Rs2`，就绪后才向目标控制器转发；
- BaseRAM、ExtRAM、UART 各自拥有独立控制器状态机，可同时工作；
- 响应合并：IFU 响应经 BSE>EXT 优先级进入两项缓冲；WBU 响应用一拍 phase 寄存器在 BSE 与“EXT/UART 侧”之间轮换，缩短跨芯片组合路径；
- EXT 命中响应（`CACHE_LSU`）和 SRAM 响应（`CACHE_MEM`）分开呈现，避免在 LSU 内再组合 2:1 选择。

#### 2.4.4 RAM

共享异步 SRAM 控制器，BSE/EXT 各实例化一份：

- 工作周期 `RAM_CYC = ceil(CLK_FREQ/RAM_FREQ)`，当前配置为 3 拍；`req_busy` 提前一拍登记，使 SRAM 控制寄存器（CE/OE/WE/BE/地址/写数据）的使能不依赖周期比较；
- IFU refill 请求停靠在一项寄存器；XIU 请求在控制器忙/IFU 停靠期间进入两项目 hold 缓冲，空闲时直通；
- 读数据经 IOB 寄存器采样，字节移位与符号扩展在响应 FIFO 出口统一完成；读响应进入 4 项移位 FIFO，按请求顺序返回；
- 写完成在 SRAM 工作周期结束（`req_end`）报告 `trace_store_done`，读完成以 WBU 收到响应为准；
- 支持取消尚未开始的读请求：命中 EXT cache 时，hold 中的请求被标记 drop 并生成占位响应保持顺序；已在 SRAM 周期中的请求由 EXT cache 侧抑制响应。

#### 2.4.5 BSE / EXT / EXT_CACHE

**BSE**

`BSE` 是 `RAM` 的薄封装，固定连接 BaseRAM 引脚，向 LSU 暴露 IFU/XIU 两套请求与响应以及 SIMU trace。

**EXT**

`EXT` 由 `EXT_CACHE` 与另一个 `RAM` 组成；cache 到 RAM 的请求/响应/取消握手都在模块内部，LSU 只看到 cache 请求口和拆分的两条响应流。

**EXT_CACHE**

- 16 KiB、4096 词、直接映射、词粒度 cache；`index = {addr[16], addr[12:2]}`，`tag = {addr[24:17], addr[15:13]}`，index/tag 是 `addr[24:2]` 的置换；
- 数据与 tag/valid 使用 BRAM，查找为同步一拍读；
- 所有 load 都先无 tag 依赖地转发给 SRAM，一拍后由查找结果决定：miss 用 SRAM 响应，hit 用 cache 数据并把投机 SRAM 请求撤回/抑制；
- store 写穿且不写分配：所有 store 直接使对应 index 缓存行失效，不更新 cache 数据；延迟一拍的 store 别名检查会取消同 index 的在途 refill；
- hit 结果进入 4 项 FIFO，SRAM 响应与 hit 响应互斥呈现；`CACHE_LSU_ready` 由 `RAM_CACHE_ready`、hit 容量和 pend 容量共同门控。

#### 2.4.6 URT / async

接口：

| 方向 | 信号                                      | 说明      |
| ---- | ----------------------------------------- | --------- |
| in   | `XIU_URT_valid/data`，out `URT_XIU_ready` | 访存请求  |
| out  | `URT_XIU_valid/data`，in `XIU_URT_ready`  | 读响应    |
| out  | `txd`，in `rxd`                           | 串行引脚  |
| out  | `trace_*`                                 | SIMU 观察 |

逻辑：

- 16550 风格子集：`+0` DATA（DLL 写）、`+1` DLH（忽略）、`+2` FCR（忽略）、`+3` LCR、`+4` MCR（忽略）、`+5` STATUS；
- `dlab = lcr[7]`；写 `0x03` 到 LCR 后 `tx_en` 置位，DATA 写才开始发送；
- 发送端有单字节 `tx_pend`，在异步发送器空闲时加载并启动；`STATUS[5]` 表示 TX 空闲且无待发字节；
- 接收端在 `rx_dready` 上升沿捕获字节并置 `rx_ready`，读 DATA 返回符号扩展字节并清除 `rx_ready`；
- 一次只处理一个请求：读请求先锁存响应，再经一拍响应状态呈现给 LSU。

`async.v` 提供 `async_transmitter`（8 数据位、2 停止位）和 `async_receiver`（8 倍过采样、1 停止位）；`SIMU` 下每个 bit 一拍，只验证寄存器/协议路径。

### 2.5 顶层

#### 2.5.1 CPU

`CPU` 是板级 SoC 唯一核心实例，连接 `IFU/RRU/XIU/MUL/LSU`，并把 SRAM 引脚、UART 引脚透传到板级：

- BaseRAM/ExtRAM 数据总线为三态，地址/字节使能/CE/OE/WE 由内部控制器驱动；
- `SIMU` 下输出 `commit_valid_bse/ext/urt/nul/wbu`、`konata_lanes[32]`、`konata_flush_valid/cntr`；
- Konata lane 映射：IFU/RAU/RFU/BPU/XIU 的 reg+skid、ALU WBU、MUL s0/s1/s2、LSU 请求槽、BSE/EXT/URT 请求与响应、RRU WBU reg+skid。

#### 2.5.2 thinpad_top

板级唯一顶层：

- `SIMU`/`SIMULATION` 下直接使用 50 MHz 时钟和复位按键；
- 非仿真下实例化 `clk_boost` MMCM 生成高频时钟，`locked` 经一拍复位寄存器产生内核复位；
- 端口只包含时钟/复位、BaseRAM/ExtRAM 和 UART，`SIMU` 下只增加 debug/commit/Konata 线网。

## 3. 基础设施

### 3.1 asm

`asm/` 提供 supervisor 内核、四个 workload（stream/matrix/mixed/crypto）的汇编、数据生成脚本和 UART 脚本；`asm/supervisor/kernel` 是当前主要软件入口。

### 3.2 emu / sim

- `emu/` 是指令步进参考仿真器，按 commit 输出参考流；
- `sim/` 是 Verilator RTL 回归环境，支持裸机 smoke、supervisor workload、commit difftest 和 Konata 日志；
- `sim/compare_commit.py` 以 `cntr` 窗口比对 RTL 与 emu 的 commit 流。

### 3.3 Konata

`sim/KonataTrace.sv` 采样 CPU 暴露的 23 个有效 lane，输出 Kanata v4 日志；默认每 200000 周期采样 200 周期。

#### 3.3.1 `Stream`主循环

![`Stream`主循环](./streamFinal.png)

#### 3.3.2 `Matrix`主循环

![`Matrix`主循环](./matrixFinal.png)

#### 3.3.3 `Crypto`主循环

![`Crypto`主循环](./cryptoFinal.png)

### 3.4 vivado_cannot

`src/vivado_cannot/` 提供子模块综合/实现实验脚本；标准流程仍使用 `run_vivado/` 下的工程创建、实现、比特流、HDL lint 与时序检查。

## 4. 验证记录与

### 4.1 验证记录

本次逐模块核对使用以下回归：

```bash
make -C sim lint
make -C sim isa-decode-audit
make -C sim uart
make -C sim fib
make -C sim supervisor-stream
make -C sim supervisor-mixed
make -C sim supervisor-matrix
make -C sim supervisor-crypto
```

结果：

- `lint` 通过（仅保留既有 `ALWCOMBORDER`、`PROCASSINIT`、LSU/EXT ready 路径 `UNOPTFLAT` 告警）；
- `isa-decode-audit` 全 0 错误，穷举了立即数、移位量、JIRL/BEQ/BNE 编码与跨边界目标重建；
- `uart`（LSU BaseRAM/ExtRAM/UART smoke）通过；
- fib 与四项 supervisor workload 全部通过；
- fib 的 RTL/emu commit difftest 通过（51 条 commit，window=32）。

