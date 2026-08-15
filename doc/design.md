# LA32R SoC 设计报告（79a3ca0，ExtRAM cache + SRAM/UART 重定时版）

中国科学院大学 胡格致 2026144300010292

> 本报告描述提交 `79a3ca0977f7369a34ffbe8e564c4597a6db033a`
> （“Add ExtRAM cache and retime SRAM/UART control paths”）的 RTL。
> 该提交在 `dbcfe87` 的基础上新增 ExtRAM cache 并把 SRAM/UART 控制链
> 寄存器化。板级实测：**218 ms @ 191.0 MHz，WNS 0.000 ns**。

## 1. 总览与数据流

处理器为 LA32R 单发射、物理寄存器重命名、乱序度受限（in-order issue、
各执行通道弹性缓冲）的流水线，取指/重命名/发射/执行/写回的主要路径是：

```text
            flush(XIU_OUT)
         ┌───────────▼────────────────┐
 clk ──► IFU ──► RRU(RAU/RFU/BPU) ──► XIU ──► MUL ──┐
 rst      │▲          │ RFU_LSU         │ LSU req   │  写回
          ▼│          │                 └── LSU ────┤
      (refill)        └── bypass: ALU/MUL/LSU WBU ◄─┘
```

模块划分：

| 模块 | 职责 |
|---|---|
| `thinpad_top` | 板级顶层：MMCM 时钟/复位、SRAM 引脚、UART 引脚、SIMU 观测口 |
| `CPU` | 全部内核模块的例化与连线 |
| `IFU` | 取指、2×32 字直接映射 I-cache、refill、分支预测、redirect |
| `RRU` | 重命名（RAT/FLT）、物理寄存器文件/记分牌、操作数旁路、发射与退休合并 |
| `XIU` | 发射仲裁、ALU/移位/BJU 链接、BJU flush、MUL/LSU 请求、ALU WBU 缓冲 |
| `MUL` | 两拍 DSP 乘法（3 个 DSP48E1 + CARRY4 求和） |
| `LSU` | 按地址域路由 BSE/EXT/URT，请求槽、store 数据旁路、两路响应合并 |
| `BSE` | BaseRAM 控制器封装（RAM + cancel 关断） |
| `EXT` | ExtRAM 控制器封装（RAM + cancel 透传） |
| `EXT_CACHE` | 4096 字写通直映 cache、投机读与取消协议 |
| `RAM` | 通用 SRAM 控制器：IOB 寄存器、2 项 hold 队列、4 项响应 FIFO、取消 |
| `URT` | 16550 风格 UART 寄存器子集 + 异步收发 |
| `async` | `async_transmitter`/`async_receiver`/`BaudTickGen` |
| `CFG/BUS/ISA` | 常量、类型、译码与接口包 |

## 2. 公共包

### 2.1 `CFG.svh`

- `INST_W=29`：压缩指令 29 位；`PHY_GPR_CNT=48`、`ARCH_GPR_CNT=32`；
  `FLT_CNT=16`。
- `PC_t`：21 位压缩 PC，`pc_ext()` 固定补成 `0x1C0xxxxx` 区（BaseRAM/
  ExtRAM 共用，最高域位区分 BSE/EXT）。
- `ADDR_DOM`：`addr[24:22]` 域译码；`BSE_DOM`/`EXT_DOM`/`URT_DOM`。
- `CLK_FREQ`：`FREQ` 宏覆盖，默认 193 MHz；`RAM_FREQ=67 MHz`，控制器
  据此取 `RAM_CYC=ceil(CLK_FREQ/RAM_FREQ)`。
- `SIMU` 下定义 `Commit_t`、`KonataStage_t`、`KonataLane_t` 与 32 lane 观测。

### 2.2 `BUS.svh`

统一 valid/ready 结构体，全部按“生产者 valid、消费者 ready”握手：

- `XIU_OUT_t`：`flush_valid/flush_PC`（+SIMU `Commit`）。
- `IFU_RAM_t`：refill 请求（`addr`，+Commit）。
- `RAM_IFU_t`：refill 响应（`data`，+Commit）。
- `IFU_RFU_t`：IFU→RRU 译码包（PC/rs1/rs2/rd/inst，+Commit）。
- `WBU_t`：写回包（prd/old_wd/wdata，+Commit）。
- `Rsrc_t`：操作数（prs/rdata/byp）。
- `RAU_RFU_t`：重命名结果（prs1/src1_type/prs2/src2_type/ard/prd/old_wd/
  Fu/OpSub/imm/PC/imm_zero，+Commit）。
- `RFU_XIU_t`：操作数捕获包（Rs1/Rs2/ard/prd/old_wd/old_Fu/Fu/OpSub/imm/PC，
  +Commit）。
- `XIU_MUL_t`：MUL 请求（src1/src2/prd/old_wd，+Commit）。
- `XIU_LSU_t`：LSU 请求（op/be_n/addr/data/Rs2/prd/old_wd，+Commit）。

### 2.3 `ISA.svh`

- 指令位型（`IPT_*`）、类别 `Cate_t`、功能码 `OpAlu/OpLsu/OpBju/Fu/byp`。
- `inst_compress()`：原始 32 位指令压成 29 位内部编码。
- `inst_pre_decode()`：IFU 预译码，给出 rs/rd 与 NPC 预测
  （B/BL→`CPC`，BNE→`BPC`，其余→`APC`）。
- `inst_op_decode()`：完整译码为 `Fu/OpSub/src_type/imm`。

## 3. 顶层与 CPU 连线

### 3.1 `thinpad_top`

- `SIMU/SIMULATION`：`clk=clk_50M`、`rst=reset_btn` 直通。
- 板级：`clk_boost` MMCM 由 50 MHz 生成 193 MHz `clk`，`locked` 经
  `rst_reg` 同步产生 `rst`。
- SRAM 三态总线与 `txd/rxd` 直连 `CPU`；SIMU 下输出 commit/Konata。

### 3.2 `CPU` 内连线清单

| 生产者 → 消费者 | 信号 | 含义 |
|---|---|---|
| IFU → RRU | `IFU_RRU_valid/data` | 译码包发射 |
| RRU → IFU | `RRU_IFU_ready` | 可接收新指令 |
| IFU → LSU | `IFU_LSU_valid/data` | refill 请求 |
| LSU → IFU | `LSU_IFU_ready` | refill 请求 ready |
| LSU → IFU | `LSU_IFU_valid/data` | refill 响应 |
| IFU → LSU | `IFU_LSU_ready` | refill 响应 ready |
| RRU → XIU | `RRU_IXU_valid/data` | 待发射操作数包 |
| XIU → RRU | `IXU_RRU_ready` | 发射成功 |
| XIU → RRU | `XIU_WBU_valid/data` | ALU/BJU 写回头 |
| RRU → XIU | `WBU_XIU_ready` | ALU WBU 可被退休合并 |
| XIU → MUL | `XIU_MUL_valid/data` | 乘法请求 |
| MUL → XIU | `XIU_MUL_ready` | MUL s0 可捕获 |
| XIU → LSU | `XIU_LSU_valid/data` | 访存请求 |
| LSU → XIU | `LSU_XIU_ready` | 访存请求可接受 |
| RRU → LSU | `RFU_LSU_valid/data` | store 快路径 |
| LSU → RRU | `LSU_RFU_ready` | 快路径可接受 |
| MUL → RRU | `MUL_WBU_valid/data` | MUL 写回头 |
| RRU → MUL | `WBU_MUL_ready` | MUL 写回可退休 |
| LSU → RRU | `LSU_WBU_valid/data` | LSU 写回头 |
| RRU → LSU | `WBU_LSU_ready` | LSU 写回可退休 |
| XIU → IFU/RRU | `XIU_OUT_valid/data` | BJU flush 广播 |
| LSU → RRU | `ALU_WBU_valid/data`、`MUL_WBU_valid/data` | 给 RRU 旁路/退休用的写回快照 |
| RRU → 观测 | `wbu_done_valid/data` | 退休完成 |

其余 `*_reg_valid/data`、`*_skd_valid/data` 是 SIMU Konata 观测端口。

## 4. 前端 IFU

- I-cache：`2 行 × 32 字`直接映射。`ICU_inst[InstPerCash]` 存 29 位压缩
  指令，`ICU_rawinst` 存原始指令；`ICU_valid/ICU_idxtag` 是行元数据。
- `PCU_top/tag/idx/off` 为当前取指指针；命中=top/tag 相等且行 valid。
- 预译码 `inst_pre_decode` 生成 rs/rd 与预测 NPC：
  - B/BL：`NPC=CPC`（无条件跳转，恒正确）；
  - BNE：`NPC=BPC`（按 taken 预测）；
  - 其余（含 BEQ/JIRL）：`NPC=APC`。
- miss：进入 `FILLING`，通过 IFU→LSU 端口按 `req_off` 顺序取 32 字，
  收到响应写入 I-cache；`req_end/rsp_end` 控制收尾。
- redirect：`XIU_OUT_valid && flush_valid` 时把 PCU 切到 `flush_PC`，
  清除 `IFU→RRU` 的 reg/skd 缓冲（`ifu_rfu_skd_ff` 复位）。
- 输出经两级 reg/skd 弹性缓冲：reg 是“IFU 级”，skd 是 `IFU_SKD`；
  `res_RRU_IFU_ready = !skd_valid`，`IFU_RRU_valid = reg_valid`。
- `Commit.cntr/PC/inst/NPC` 在 SIMU 下随包传递，供 difftest/Konata。

## 5. 重命名/寄存器文件/发射 RRU

RRU 内部由 4 个可观测级（RAU/RFU/BPU/WBU）组成，另有一个 8 态
`reg_state`（`INITING/WORKING + 6 个 flush 回卷态`）。

### 5.1 RAU（重命名）

- `RAU_RAT[32]`：架构寄存器→物理寄存器；`RAU_FLT[16]`：空闲物理寄存器
  队列（head/tail + `may_full`）。
- 每周期读 `IFU_RRU_data`，`ars→prs`、`ard→old_wd`，从 FLT 取 `prd`；
  `rd==0` 时 `prd=0`。
- 写口：RAT 在 rename 握手时写 `ard←prd`；FLT 在 WBU 退休时回收
  `old_wd`；flush 回卷各态恢复 `old_wd` 并归还 `prd`。
- `RRU_IFU_ready = WORKING && !flush && !FLT_empty && res_RFU_RAU_ready`。
- `imm_zero` 供 store 快路径判定（见 5.4）。

### 5.2 RFU（物理寄存器文件与记分牌）

- `RFU_PRF[48]`：物理寄存器值；`RFU_owner[48]`：生产者功能单元标签
  （ALU/MUL/LSU）；`RFU_state/WBU_state[48]`：分配/提交各翻转一次的
  记分牌位，相等=已提交。
- `rs1_valid/rs2_valid`：`prs==0 || RFU_state==WBU_state`；
  `rd_ready`：新指令的 `prd` 已提交，防止过早回收。
- 操作数在 RAU 已读 `RFU_PRF[prs]`；若 `WBU_RRU` 头恰为该 prs
  （`rs1_bypass/rs2_bypass`），直接取 `WBU_RRU_data.wdata`。
- `rfu_bypass()`：对 reg/skd 内指令每拍刷新 `Rs*.byp/rdata`。
- `BPU_RFU_ready` 在 skd 空时允许 RFU→BPU 推进。

### 5.3 BPU（旁路与发射）

- `bpu_fu_bypass()`：按 `byp` 标签（`BypAlu/BypMul/BypLsu/BypRdy`）用
  对应 WBU 头匹配 `prd==prs`；命中则置 `BypRdy` 并锁存 `wdata`。
- `cap_rs1_rdata/cap_rs2_rdata` 带 `max_fanout=12`，把操作数数据复制到
  低扇出网，供 ALU/shifter/AGU/MUL 各消费端。
- `RRU_IXU_valid/data` 向 XIU 呈现“已旁路”的操作数包；
  `BPU_IXU_out = !valid || IXU_RRU_ready`，reg/skd 为两项弹性缓冲。

### 5.4 store 快路径

- 当 rename 得到的指令是 store、`imm_zero`、地址操作数已就绪、且前方
  reg/skd 中没有更老的 load/branch 时，直接把 `res_RFU_BPU` 作为
  `RFU_LSU_valid/data` 交给 LSU，不经过 BPU/XIU 的地址加法器。
- `LSU_RFU_ready` 只依赖 `!reg_fast_valid`，把 RFU→LSU 的组合尾部移出
  rename 读路径。

### 5.5 WBU 退休合并

- 三路写回优先级 **LSU > MUL > ALU**：`sel_lsu/sel_mul/sel_alu`。
- `wbu_in_ready = WORKING && !flush && !skd_WBU_RRU_valid`；
  `WBU_LSU_ready/WBU_MUL_ready/WBU_ALU_ready` 是不依赖自身 valid 的
  仲裁 ready（避免与生产者的 issue 形成组合环）。
- reg/skd 两项弹性；`wbu_out = !reg_valid || RRU_WBU_ready`，
  `RRU_WBU_ready = !FLT_full`（保证有 FLT 槽才退休）。
- 退休握手 `WBU_RRU_shake` 同时写 `RFU_PRF` 并翻转 `WBU_state`；
  `wbu_done_valid/data` 对外表示完成。

### 5.6 flush 回卷

- `XIU_OUT_valid && flush_valid` 时由 `WORKING` 依次走
  `RAU_SKD→RAU_REG→RFU_SKD→RFU_REG→BPU_SKD→BPU_REG`，每个态把对应
  reg/skd 内被冲刷指令的 `old_wd` 写回 RAT、`prd` 归还 FLT。

## 6. 发射与执行 XIU

- 输入 `RRU_IXU_valid/data`，输出 `IXU_RRU_ready`（=可发射）。
- 就绪判定：`rs1_ready/rs2_ready = byp==BypRdy`；
  **本提交把 `issue_operands_ready` 改为 `is_lsu ? rs1_ready :
  operands_ready`**：load 不需要 rs2，store 的 rs2 由 LSU 自己旁路捕获，
  从而把无用/回环的操作数比较从 issue→LSU 请求路径上移除。
- ALU：`add/sub/slt/and/or/xor/sll/srl`，同时承担 BJU 的链接值
  `pc_ext(PC)+4`；AGU `lsu_addr = rs1 + imm`。
- BJU：`BjuJrl` 无条件 flush，`BjuBeq` 比较相等即 flush，目标为
  `PC_t` 压缩地址；`flush_q/flush_data_q` 寄存一拍作为 `XIU_OUT`。
- 请求：`XIU_MUL_valid/data`（`issue && is_mul`，`MUL_XIU_ready` 门控），
  `XIU_LSU_valid/data`（`issue && is_lsu`，`LSU_XIU_ready` 门控；
  `be_n` 在 XIU 预计算）。
- ALU/BJU 结果进入两项 WBU 缓冲（reg 头 + skd）；skd 采用 CE-direct：
  槽空闲即锁存数据，晚到的 issue 只门控 1 位 valid。

## 7. 乘法器 MUL

- 两拍：s0 捕获请求，s1 输出积。
- 行为级分解，仿真与硬件一致：
  `pp0=src1[17:0]*src2[17:0]`、`pp1=src1[13:0]*src2[31:18]`、
  `pp2=src1[31:18]*src2[13:0]`，最后
  `prod={pp0[31:18]+pp1[13:0]+pp2[13:0], pp0[17:0]}`。
- 三个乘积标 `use_dsp=yes` 推断 DSP48E1；最后 14 位求合标 `use_dsp=no`
  强制走 fabric CARRY4，避免 DSP P→C→P 级联成为最差路径。
- `XIU_MUL_ready = !rst && s0_ready`；`s1_ready = !reg_s1_valid ||
  WBU_MUL_ready`；写回包 `prd/old_wd/wdata`。

## 8. 访存路由 LSU

### 8.1 请求侧

- 域译码：`ifu_dom` 只区分 BSE/EXT；`xiu_dom` 区分 BSE/EXT/URT。
- RFU store 快路径经 `reg_fast_valid/reg_fast_data` 停一拍后与
  `XIU_LSU_*` 合并成 `lsu_eff_valid/data`（快路径优先，保证不会越序）。
- 单一请求槽 `reg_xiu_req_valid/data`；域标志 `reg_xiu_is_base/ext/uart`
  与 `reg_xiu_store/reg_store_ready` 随请求寄存，避免每拍重做地址比较。
- store 的 rs2 未就绪时停在槽内：`lsu_rs2_bypass()` 每拍匹配
  ALU/MUL/LSU WBU 头；`BypLsu && wbu_in_valid` 时直接捕获下一组合响应
  （比响应缓冲早一拍，stream 的关键收益）。

### 8.2 路由到控制器

- BSE：`bse_ifu_req_*`、`bse_xiu_req_*`。
- EXT：XIU 请求先经 `EXT_CACHE`（`ext_xiu_req_*`），cache 再向
  `EXT`（RAM）发 `ext_cache_req_*`；IFU refill 仍直连 `EXT`
  （`ext_ifu_req_*`）。
- URT：`urt_xiu_req_*`。
- 请求槽只在目标控制器 ready 时 `reg_xiu_req_accept`；
  `LSU_XIU_ready = !reg_fast_valid && (!valid || accept)`。

### 8.3 响应侧

- IFU 响应合并：BSE 优先、EXT 次之，经 reg/skd 两项弹性缓冲给 IFU。
- WBU 响应合并：优先级 **BSE > EXT > URT**；本提交把 skid 回环选择并入
  三选一优先级 mux（少一级 LUT）。
- `LSU_WBU_valid/data` 给 RRU；同时把 ALU/MUL WBU 头透传给 LSU 的
  store 旁路。

## 9. SRAM 控制器 RAM

`RAM` 同时被 `BSE`/`EXT` 使用，只差 cancel 端口接线。

- 引脚寄存器全部 `iob=true`：`req_addr/req_wdata/rsp_rdata/req_ce_n/
  req_oe_n/req_we_n/req_be_n`；读数据经 `req_shift` 字节移位后按
  `req_oplsu` 做符号扩展（ldb）或整字（ldw）。
- **重定时的 `req_busy`**：调度时置 1，进入最后一个 SRAM beat 的边沿
  清 0，替代原先每个 IOB 控制寄存器 CE 上的 `req_cyc>=RAM_CYC-1`
  比较。
- **`rsp_valid_q`**：在响应到达前一拍把“读响应将有效”寄存起来，响应
  选择信号从寄存器出发，而不是从 `req_cyc` 组合算出。
- 输入仲裁：`reg_ifu_valid` 寄存 IFU refill 请求（切断 IFU→控制器的
  组合距离）；XIU 请求在 `hold/hold1` 两项队列排队，`hold_direct` 直发，
  `hold_drop/hold1_drop` 支持取消占位。
- 取消协议（仅 EXT 使用）：
  - `XIU_RAM_cancel/cancel_addr/cancel_same`：cache 要求撤回一条投机读；
  - 请求还在 hold 队列时按地址匹配标记 `hold_drop`；若正在 SRAM 上，
    响应经 `RAM_XIU_canceled` 标记被取消；被取消的条目按原位发占位
    响应，保证响应顺序。
- 响应 FIFO：4 项移位寄存器（`rsp_valid/f_shift/f_canceled/f_oplsu/
  f_rdata/f_prd/f_old_wd/f_src`），头固定第 0 项、展示路径无选择 mux；
  最坏在途=请求槽+2 hold+1 SRAM 拍，4 项不溢出。

## 10. BSE 与 EXT 封装

- `BSE`：例化 `RAM`，把 `XIU_RAM_cancel=0/cancel_addr=0/cancel_same=0`
  固定关断，`RAM_XIU_canceled` 悬空；BaseRAM 无 cache。
- `EXT`：例化 `RAM`，把三个 cancel 端口与 `RAM_XIU_canceled` 透传到
  `EXT_CACHE`。

## 11. ExtRAM cache：EXT_CACHE

### 11.1 结构与索引

- 4096 字（16 KiB）直接映射、写通、无写分配：
  `dmem[4096]`（32 位数据）、`tmem[4096]`（`{valid,tag}`，TAG_W=11）。
  `INDEX=addr[12:2]`，`TAG={addr[24:17],addr[15:13]}`（跳过 SRAM 地址
  域位 16）。
- BRAM `ram_style="block"`；SIMU 下 initial 清空。

### 11.2 读路径（投机 + 取消）

- 每个 `ldw/ldb` 请求**同拍无条件转发给 SRAM 控制器**（tag 无关），
  同时把 `rd_index/rd_tag` 送入下一拍 BRAM 查表。
- 若查表命中：
  - 等待型 load（`waited`）：同拍 `CACHE_RAM_cancel_same` 撤回 SRAM 请求；
  - 新 load（`fresh`）：`cancel_q` 一拍后按地址撤回；
  - 命中的数据进 `h_valid/h_w[0:3]` 命中 FIFO，`CACHE_LSU_data` 在 RAM
    响应未呈现时直接给出命中答案。
- 未命中：SRAM 响应原样经 `RAM_CACHE_valid/data` 呈现，并按 `pend`
  队列的 `alloc/index/tag` 写回 dmem/tmem。

### 11.3 写路径

- store 写通到 SRAM（请求已同拍转发），并且**按 index 无条件失效**
  `tmem` 该行（tag 不进 store 路径，保持 BRAM 地址 mux 不在关键链）。
- `store_pend_valid/index` 寄存一拍 store 标记，用来取消与之别名且还在
  refill 队列中的旧 load（阻止把旧值写回 cache）。

### 11.4 队列与反压

- `pend[0:3]`：在途 load 元数据 `{valid,alloc,suppress,index,tag}`；
  取消/命中时置 `suppress`，`alloc_pop` 门控真正写回。
- `h[0:3]`：命中响应 FIFO；`h_ok_q/p_ok_q` 是下一拍容量的**寄存器化
  预判**，`CACHE_LSU_ready = RAM_CACHE_ready && h_ok_q && p_ok_q`，
  使 ready 路径从本地寄存器出发。
- `CACHE_RAM_ready = LSU_CACHE_ready`（独立进程，等同原 LSU→RAM 响应
  ready 布线）。

## 12. UART：URT + async

### 12.1 寄存器子集（16550 风格）

- `+0 DATA`（读写），`+3 LCR/CTRL`（写，`0x03` 使能 TX），`+5 STATUS`
  （读，bit0 RX ready、bit5 TX 空、bit6 恒 1）。
- 请求一拍 `req_state`；读请求经 `rsp_pend` 一拍后呈现 `URT_XIU_valid/
  data`；写请求无 WBU 响应，`trace_store_done` 供 SIMU commit。

### 12.2 发送/接收

- TX：`tx_load` 把字节放入 `tx_pend`；`tx_busy` 空闲时装载
  `async_transmitter`，`txd_q` 寄存输出。
- RX：`async_receiver` 输出 `rx_dready/rx_byte`；上升沿捕获到
  `rx_data/rx_ready`，DATA 读清除 `rx_ready`。
- 本提交把发送器改成 **1 start + 8 data + 2 stop**（文档要求的双停止位）。

## 13. 每对连接详解（握手语义）

### 13.1 `IFU_RRU_valid/data ↔ RRU_IFU_ready`

生产者 IFU 每拍给出译码包；消费者 RRU 在 `WORKING && !flush &&
!FLT_empty && !skd_RAU_RFU_valid` 时 ready。同时为 1 的两拍握手表示该
指令完成 rename。flush 时双方同时清零/冲刷。

### 13.2 `IFU_LSU_valid/data ↔ LSU_IFU_ready`（refill 请求）

IFU 在 FILLING 且 `!req_end` 时发出；LSU 依域路由到 BSE 或 EXT 的
`IFU_RAM_valid`，其 ready 是控制器 ready 的域选择。IFU 每收到一个 ready
即 `req_off+1`。

### 13.3 `LSU_IFU_valid/data ↔ IFU_LSU_ready`（refill 响应）

控制器把读数据经 LSU 两路合并（BSE 优先）后以 reg/skd 弹性缓冲呈现；
IFU 在 FILLING 且 `!rsp_end` 时 ready 并写入 I-cache。

### 13.4 `RRU_IXU_valid/data ↔ IXU_RRU_ready`

RRU 呈现已完成 `bpu_fu_bypass` 的操作数包（含 replicated rdata）；XIU
在操作数 ready 且目标 FU ready 时置 `IXU_RRU_ready`，RRU 据此推进 BPU
reg/skd。

### 13.5 三条 WBU 流 ↔ RRU 退休合并

`XIU_WBU_*`（ALU/BJU）、`MUL_WBU_*`、`LSU_WBU_*` 三进一出。RRU 用
`WBU_LSU_ready > WBU_MUL_ready > WBU_ALU_ready` 的仲裁 ready 逐拍接受，
内部 reg/skd 缓冲后退休写 PRF；ready 不依赖本通道 valid，避免与 issue
的组合环。

### 13.6 `XIU_MUL_valid/data ↔ MUL_XIU_ready`

XIU 在 issue 且 `is_mul` 时给出 src1/src2/prd/old_wd；MUL 的 s0 空闲即
ready，捕获后进入两拍乘法。`mul_s0/s1/s2` 为 Konata 观测。

### 13.7 `XIU_LSU_valid/data ↔ LSU_XIU_ready`

普通访存请求（store/load 的 op/be_n/addr/data/Rs2/prd/old_wd）。XIU 只
要求地址操作数 ready；LSU 的 ready 由请求槽可接受决定。store 数据未就绪
时由 LSU 槽内旁路后续补数据。

### 13.8 `RFU_LSU_valid/data ↔ LSU_RFU_ready`

store 快路径：rename 即把组装好的请求直发 LSU；LSU 以 `!reg_fast_valid`
接收，把 RFU→LSU 组合尾移出 rename 关键路径。

### 13.9 `XIU_OUT_valid/data → IFU 与 RRU`

BJU 预测失败广播：`flush_valid` 与目标 `flush_PC`。IFU 切 PC 并清缓冲；
RRU 进入 6 态回卷，恢复 RAT/FLT/owner/state。

### 13.10 LSU ↔ BSE / EXT / EXT_CACHE / URT

每个目标一对独立请求/响应流：

```text
LSU ──XIU_RAM_valid/data──► BSE ──RAM_XIU_valid/data──► LSU
LSU ◄──RAM_XIU_ready────────      ◄──XIU_RAM_ready────────

LSU ──ext_xiu_req──► EXT_CACHE ──CACHE_RAM_*──► EXT(RAM) ──►
LSU ◄─ext_xiu_rsp──           ◄─RAM_CACHE_*──            ──► LSU
          ▲ 命中 FIFO / SRAM 响应二者选一
```

`EXT_CACHE ↔ EXT` 额外有 cancel 三件套：`CACHE_RAM_cancel/cancel_addr/
cancel_same` 撤回投机读，`RAM_CACHE_canceled` 回报已取消。

### 13.11 LSU 内部两路响应合并

- IFU 响应：`bse_ifu_rsp` 优先于 `ext_ifu_rsp`，reg/skd 两项弹性；
- WBU 响应：BSE > EXT > URT，同样 reg/skd 两项弹性，skid 回环并入
  三选一优先级 mux。

## 14. 本提交相对 `dbcfe87` 的改动

| 文件 | 改动 | 目的 |
|---|---|---|
| `EXT_CACHE.sv` | 新增 4096 字写通 cache | ExtRAM 命中 2 拍返回，投机读+取消 |
| `RAM.sv` | `req_busy`/`rsp_valid_q` 寄存、hold 取消、IFU 请求寄存 | SRAM 控制链重定时 |
| `EXT.sv`/`BSE.sv` | cancel 端口 | EXT 透传，BSE 关断 |
| `LSU.sv` | cache 例化/路由、wbu mux 合一 | 接 cache、少一级 LUT |
| `XIU.sv` | LSU issue 只要求 rs1 ready | 缩短 issue→LSU 请求链 |
| `async.v` | 发送器双停止位 | 符合 16550 协议 |
| `CFG.svh` | 无 FREQ 时回退 193 MHz | 与提交 XCI 同步 |

## 15. 结论

该版本在 BaseRAM/ExtRAM/UART 三域独立控制器之上，给 ExtRAM 增加了
16 KiB 写通直映 cache，并以“投机 SRAM 读 + 寄存器化取消”把缓存命中
开销控制在 2 拍；SRAM 控制链通过 `req_busy/rsp_valid_q` 重定时，UART
补齐双停止位。板级实测 191.0 MHz、WNS 0.000 ns、218 ms。

## 16. cache 剖析与优化实验（追加记录）

### 16.1 复现与最差路径

- 191.0 MHz 复现 WNS **0.000 ns**，最差路径：
  `u_EXT/u_RAM/hold1_valid_reg/C → req_be_n_reg[1]/D`（4 级 LUT；
  关键路由是 `hold1_valid → CACHE 握手 → RAM 控制器 → be_n IOB`，末段
  `req_be_n[1]_i_1_n_0` 走线 1.076 ns）。

### 16.2 命中率实测（SIMU 计数器）

| workload | ldw | hit | alloc | ram_shake |
|---|---:|---:|---:|---:|
| matrix | 1,778,688 | 656,640（36.9%） | 903,168 | 1,778,688 |
| crypto | 2,097,152 | 0（0%） | 2,097,152 | 2,097,152 |
| stream | 0（load 走 BSE） | - | - | 0（store 直通） |

- matrix：每个 ldw 都投机占一次 SRAM 读；命中靠取消协议节省响应等待，
  但 SRAM 带宽已满。
- crypto：`r5&0x7fffff` 派生地址在 2M 字伪随机域上无复用，任何 ≤64K 字
  直映 cache 都无法命中——cache 对该 workload 结构性无效。

### 16.3 已试改动（均中性或失败，已回退）

1. **扩容 4096→16384 字**（参数化 `INDEX/TAG` 拆分）：matrix/crypto 周期
   与命中数完全不变，说明 4K 容量未饱和、扩容无收益。
2. **stw 同 tag 才失效**（写通字粒度下 A 写不应冲掉 B/C 行）+ 4 项失效
   FIFO 避免 tmem 单写口冲突：功能通过，但 hit/周期不变（索引/标签分布
   下 store 并未与读行冲突）。
3. **排队 load 提前查 cache（held-burst）原型**：pend 非空时 ldw 先查表、
   命中不打 SRAM，miss 下一拍转发。原型中 SRAM 读从 1,778,688 降到
   1,340,928（-437,760），但接受节奏与响应顺序问题导致 matrix 结果错、
   周期几乎不变，已整体回退；方案要点与失败原因记录在此备后续重做。

### 16.4 结论

- matrix 的瓶颈是“每 ldw 都占用一次 3 拍 SRAM”的带宽税 + 单 LSU 响应
  汇合；纯命中率优化天花板有限，必须让命中不产生 SRAM 请求
  （held-burst 方向），且要严格保持 pend/响应顺序。
- crypto 无法用直映小 cache 改善；需要流式预取或不同数据布局，RTL
  内没有可移植的收益。
