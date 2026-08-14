# evolve → apply 移植分析

本文档在 `apply` 分支（HEAD `dbcfe87`）上分析原 `evolve` 分支（HEAD
`4ac0ca6`）的哪些修改可以移植过来，进一步优化当前分支的逻辑、时序与 IPC。
两分支的共同祖先是 `7e15c0b`（双槽 SRAM 请求缓冲，179.6MHz）。

## 1. apply 分支现状解读

apply 走的是与 evolve 完全不同的攻坚路线，并且**已经达成 230ms**：
193.000MHz 下真板实测 221ms，四个 supervisor workload + fib 全过。其核心
机制是：

| 机制 | 内容 | 作用 |
|---|---|---|
| 2 拍行为级 DSP 乘 | `pp0/pp1/pp2` 三个并行 DSP48E1（低18×低18、低14×高14、高14×低14），14 位求合用 `use_dsp=no` 强制走 fabric CARRY4，整体 `prod` 一拍寄存 | crypto 29,361,701 拍（evolve 三拍乘为 30,404,978） |
| 组合 store 捕获 | LSU 单槽严格按序：store 停在槽里时，"下一个组合响应"必是其 load 生产者，直接捕获 `wbu_in_*`，比响应缓冲早一拍 | stream 4,719,944→3,933,513（-16.7%） |
| 4 槽移位响应 FIFO | `req_end` 只依赖周期计数器；load 响应 push 进 FIFO、第 0 项寄存器直出（展示路径无 mux） | 把 `rsp_state`（fo~64）从 `req_be_n` 关键链上移除，打破控制器时序墙 |
| RFU store 快路径 | 重命名后的 store 直接进 LSU，在 LSU 内拼包，绕开 XIU 的地址加法与 payload mux | mixed 415,473（evolve 426,188） |
| store-ready 独立标志 | `reg_store_ready` 取代每拍从旁路字段重推导，收敛 LSU 请求路径扇出 | dbcfe87 在 190MHz 回收约 1.9ns |
| be_n 预计算 | `XIU_LSU_t` 带 4 位 `be_n`，控制器只做 3 选 1 而不再译码 op/addr | 控制寄存器保住 IOB 的同时缩短引脚链 |
| 其余时序件 | IFU refill 请求寄存化、byp 网 MAX_FANOUT=12 复制、复位复制、SRAM accept strobe 复制、域译码 `dont_touch` | 各消一条长扇出/跨片路径 |

apply 当前的四个 workload 周期（41,851,691 拍）：

```text
stream 3,933,513
matrix 8,141,004
mixed    415,473
crypto 29,361,701
```

实测：193MHz 板级 221ms（216.8ms 计算 + 5ms）。190.0MHz 曾闭合 WNS
+0.007，188.0MHz 为 +0.106。

## 2. 两个分支的关键差异

| 文件 | apply | evolve | 差异性质 |
|---|---|---|---|
| MUL.sv | 2 拍行为级 DSP | 3 拍行为级 DSP | apply 优 |
| RAM.sv | 4 槽移位 FIFO + 无条件 req_end + IFU refill 寄存器 | 2 槽响应 FIFO + 2 槽请求缓冲 | apply 优 |
| LSU.sv | RFU 快路径 + 组合 store 捕获 + store-ready 标志 | store-rs2 raw 旁路 + issue 链重构 | 各有千秋 |
| EXT.sv | 72 行薄封装（无缓存） | 746 行 4KB 字粒度 cache | **evolve 独有** |
| XIU.sv | be_n 预计算、CE-direct 捕获 | issue 链重构 + MUL-only raw 旁路 | **evolve 的 raw 旁路可移植** |
| ISA.svh | 旧 BJU 码（000/010/100） | BJU 码重排（011/101/111） | **evolve 独有** |
| IFU.sv | 保留 4 处 `!rst` | 摘除冗余 `!rst` | evolve 优 |
| XDC | 无 pblock，有 MAX_FANOUT 复制 | 有 core pblock | evolve 独有 |

## 3. 建议移植的 evolve 修改（按收益排序）

### 3.1 MUL-only raw 旁路（IPC，最大收益）—— 对应 evolve `8ba48ce`

- **内容**：把"响应寄存器头之前一拍"的 raw 响应总线接到 XIU，仅对 MUL 消费者
  做 `is_mul && raw_valid && raw.prd == Rs.prs` 的匹配，数据直接落进 MUL
  输入寄存器，绕开 ALU 加法器。
- **移植方式**：apply 的 LSU 里 `wbu_in_valid/wbu_in_data` 总线已存在（组合
  store 捕获正在用），所以只需：LSU 输出这对信号 → CPU 布线 → XIU 加两个
  输入端口，在 `rs1_ready/rs2_ready` 与 `XIU_MUL_data.src1/src2` 上按
  `is_mul` 门控匹配。与 evolve 的 `8ba48ce` 完全同构。
- **预期收益**：crypto 的 load→mul 链再短一拍。evolve 上实测 -1.05M
  （31,453,553→30,404,978）。apply 的 2 拍乘已把 mul 链缩短，但 load→mul
  边仍存在，同样应得约 -1.05M：crypto 29,361,701 → 约 28.31M，总量
  41,851,691 → 约 40.80M。
- **时序风险**：evolve 上该比较把 issue 链顶成最差路径（192MHz -0.139 的
  六级握手链正是它）。apply 的控制器墙已被 4 槽 FIFO 打破、190MHz 有余量
  （+0.007）、193MHz 已上板，风险显著低于 evolve；但移植后必须重跑频点扫描
  确认 193 仍闭合。
- **备注**：不要移植 evolve 的 RRU 侧全量版（`49c6c01`，WNS -1.7/-2.3，
  已证否）；只移植 XIU 侧 MUL-only 版。也不要用"仅 EXT"或"head/live 并行"
  变体（evolve 上均已实测更差）。

**移植实测（已放弃）**：在 apply 上落地后，185.0-186.5MHz 扫描全为
-0.61~-1.16ns（step-1 单独在 193MHz 仅 -0.163）。185.0 的最差路径为
`BSE f_shift_reg[0][1] -> MUL pp0/A[12]`：raw 响应数据从 RAM 4 槽 FIFO 头、
字节移位 mux、LSU 三选一优先 mux、XIU 数据 mux 一路组合串到 MUL 的 DSP
输入寄存器，5-6 级加跨模块长走线。这与 apply 自身历史上"LSU 响应缓冲移除
（组合响应直通 RRU）"被回退的记录一致（185+ 时序系统性恶化 ~0.3ns）。
结论：apply 的 2 拍乘已经把 mul 链压缩，load->mul 边再省一拍的组合旁路
在此 netlist 上得不偿失，step-3 回退；crypto 保持 29,360,373。

### 3.2 4KB 字粒度 ExtRAM cache（IPC，matrix）—— 对应 evolve `97cbc64` 系

- **内容**：1024 行 × 35 位（32 data + 2 tag + 1 valid）直映写通 cache；
  hit 2 拍、miss 3 拍；`ldw` 命中即答，`stw` 写穿并刷新本行，`ldb/stb`
  失效本行；fill 上下文从 SRAM 响应侧寄存字段捕获（`ae4db5c`）。
- **移植方式**：用 evolve 的 746 行 EXT.sv 替换 apply 的 72 行薄封装。需要
  同步检查：与 apply 的 `XIU_LSU_t.be_n` 字段兼容（cache 不碰 be_n，应无
  冲突）；与 apply 的 LSU 组合 store 捕获共存（cache 命中响应同样走
  `ext_xiu_rsp_* → wbu_in_*`，store 等待的 load 生产者若是 cache 命中，
  组合捕获仍成立——命中答案在 BRAM 读后一拍进 `wbu_in`，正好快一拍）。
- **预期收益**：evolve 上 matrix 8,784,894→8,019,954（-8.7%）。apply 的
  matrix 已是 8,141,004（RFU store 快路径的收益），B 行 87.5% 命中的收益
  仍可叠加，预计 8,141,004 → 约 7.38M（-760K）。
- **时序风险**：evolve 上 cache 的 BRAM 扰动 placement 约 -0.3ns（-0.279
  vs 无 cache 的 -0.045 同一档）。apply 的 netlist 与 pblock 不同，需实测；
  若 193MHz 被顶破，可退 188MHz（+0.106 有余量）。
- **备注**：不要移植 16KiB sector 版（更差）与 1MiB/256KiB 版（时序已证
  死）。comb-abort（1 拍命中）方向已证伪，不移植。

**移植状态（已完成，待时序确认）**：EXT.sv 已整体替换为 evolve 的 746 行
字粒度 cache，并把 `req_be_n` 的捕获改为消费请求槽里预计算的
`XIU_LSU_t.be_n`（保留 apply 的 be_n 预计算时序优化，避免把 op/addr 译码
带回 IOB 路径）。仿真：matrix 8,139,778→7,374,838（-765K），crypto
29,360,373→29,356,405（-4K），stream 不变，mixed -437；fib + 四 workload
全过，总 41,077,440 拍。

**时序适配（与 cache 一并落地）**：cache 的 `rsp_src`/`req_src` 在 IFU
tie-off 后恒为 1，整条 src mux 从响应展示与 channel_ok/CE 链上删除
（`ram_xiu_rsp_valid = RAM_out_valid`）；同时把 XIU skd 的数据锁存改为
"slot 空闲即锁存、issue 只门控 valid 位"（evolve `8f9490f` 的残余），
并把 LSU 的域译码/存储标志随请求一起寄存（去掉 addr[24]/op[2] 到控制器
引脚的门控比较）。

复测（当前移植态）：190.0/-0.087、196.0/-0.108、193.0/-0.366、
200.0/-0.428。最差路径为 EXT 控制器 req_cyc->hold_pop->ing_RAM_shake->
req_wdata CE（190）与 LSU op[2]/valid -> BSE req_be_n（196/200）。
周期 41,077,440 拍：190MHz≈221ms、196MHz≈214.6ms、200.4MHz≈210ms。

**XDC 扇出复制（保留）**：对 EXT 的 req_cyc/hold_pop/req_old_wd(CE) 与
LSU 的 reg_xiu_req_valid/reg_wbu_valid 加 MAX_FANOUT 复制后，200.0MHz
从 -0.428 改善到 -0.141。随后 196.0-205.0MHz 0.1MHz 全扫描：全负，最优
199.9/-0.127、200.0/-0.141、196.3/-0.146。200 的最差路径是 XIU WBU 头
-> RRU 旁路 -> 移位器 -> skd（背靠背 ALU 链）。

**其余时序尝试（已回退）**：XIU WBU 数据 32 位的 MAX_FANOUT 复制
（199.9/-0.476，复制缓冲加级）、XIU 本地 ALU 旁路（199.9/-1.058，
prd 比较与 mux 加在 ALU 数据路径上）、evolve core pblock（200/-0.478，
控制器被挤出）。结论与 evolve 一致：任何加在 BPU 操作数/ALU 数据路径上的
组合逻辑都亏，pblock 扰动控制器。当前距 210ms 还差 200MHz 下 ~0.14ns。

**补充实验（08-15）**：EXT 引脚寄存器 CE 网复制（200.0 中性 -0.141，
保留）；200.4MHz 六次并行重掷全部 -0.471——同一频点的布局完全确定，重掷
无效；仅 RRU+XIU 的收紧 pblock（200.0/-0.676，仍扰动 SRAM 路径，回退）。
结论：199.9MHz（-0.127）与 200.0MHz（-0.141）是该设计的确定性局部最优，
210ms 目标（需 200.4MHz 闭合）结构性差 ~0.13-0.33ns；板上实测 200.0MHz
的位流是当前最现实的验证路径。

**src_byp 本地头选择（已回退）**：把"ALU 结果头数据"的选择从 RRU 的 cap
mux 移到 XIU（RRU 只回传 1 位 src_byp 作为选择）。功能正确（四 workload +
fib 全过、周期不变），但 200.0MHz WNS -0.841：选择信号本身要过
XIU->RRU->XIU 的匹配往返，2 拍 LUT 后才到数据 mux，晚于原来的"数据直穿"
路由。至此同拍旁路的三种结构（RRU 数据直穿 / XIU 本地比较 / RRU 回传
src_byp）全部实测更差——选择与数据二者必有一个晚到，200MHz 下 ~0.13ns
是这条链的结构性地板。

### 3.3 BJU OpSub 码重排（逻辑，零风险）—— 对应 evolve `7ab90e5`

- **内容**：`BjuBeq/BjuLnk/BjuJrl = 3'b011/101/111`，避开 ALU 的
  add/sub/slt 码（000/001/010），使加法器三类 op 的 select 从 16 选 1 降为
  8 选 1，不再受 BJU 域污染。
- **移植方式**：改 `ISA.svh` 的 `OpBju_t` 编码（apply 当前是旧编码）。
- **收益**：ALU 加法路径少一级 mux；周期中性。
- **风险**：无（纯编码重排，`inst_op_decode` 用的是符号常量）。
- **注意**：`9eec76d` 的"opdom 通配符"变体实测无净收益，不要一起移植。

### 3.4 issue-valid 链重构残余（时序）—— 对应 evolve `8f9490f`

- **内容**：数据寄存器按"slot 空闲"（早期寄存器条件）无条件锁存，晚到的
  issue 信号只门控 1 位 valid。evolve 上 189.5MHz WNS -0.279→-0.246。
- **移植方式**：apply 的 `a812aa0` 已做 XIU/RRU WBU skid 的 CE-direct，但
  MUL.sv 的 `reg_s0` 仍是 `if (MUL_XIU_valid)` 门控捕获；XIU 的 skd 仍有
  nxt 选择。把剩余两处改成无条件数据锁存 + valid 门控。
- **收益**：MUL/issue 数据路径少一个 issue 门控 mux。
- **风险**：低（纯结构等价重写，周期不变）。

### 3.5 冗余 `!rst` 门摘除（时序）—— 对应 evolve `8f9490f` 的部分

- **内容**：IFU 的 `IFU_RAM_valid/IFU_RAM_ready`（状态机复位后本就为 0）、
  RAM/EXT 入口的 `RAM_ing_ready/hold_push/RAM_XIU_ready`（LSU 请求寄存器
  复位安全）里的 `!rst` 都可删。
- **移植方式**：apply 的 IFU.sv 仍有 4 处 `!rst`，RAM.sv 的入口 ready 也有
  `!rst`（apply 没有 evolve 的 `rst_done`，但有 e4e5ff5 的复位复制）。
- **收益**：复位从 SRAM 引脚寄存器的 CE 锥里退出（evolve 曾把最差路径从
  复位链移走）。
- **风险**：低，但需与 apply 的复位复制共存验证。

### 3.6 core pblock（时序）—— 对应 evolve `0623287`

- **内容**：`SLICE_X0Y55:SLICE_X45Y150` 固定 RRU/XIU/LSU 簇，evolve 上三个
  频点一致 +0.03~+0.10ns。
- **移植方式**：把该 pblock 加入 apply 的 XDC。apply 的 netlist 不同
  （RFU 快路径、4 槽 FIFO），坐标可能需要重调。
- **收益**：收紧 LSU→BPU→ALU→WBU 与 LSU→SRAM issue 的走线。
- **风险**：中。若拥堵（evolve 上收紧到 Y115 变 -0.560 的先例），保留原
  坐标即可；移植后必须重扫频点。

## 4. 不应移植的 evolve 修改（均已证否）

| evolve 修改 | 证否原因 |
|---|---|
| 1 槽 store buffer（6b77cc5 系） | WNS +0.073→-0.599；apply 的组合 store 捕获已拿到同等的 stream 收益 |
| 每域请求槽（ca8414c） | WNS -0.591/-0.865；apply 的 RFU 快路径 + 4 槽 FIFO 已覆盖其收益 |
| carry-select 加法器（2997e9a） | 面积扰动 placement，WNS +0.073→-0.234 |
| BJU 域通配符（9eec76d） | 无净收益 |
| BJU link 并入 ALU 结果（6e8bb66） | 无净收益 |
| 1MiB/256KiB cache（全部变体） | 280/74 BRAM 把基线 placement 挤乱，-1.0~-7.4ns |
| 16KiB sector cache（550139a） | 被 4KB 字 cache 取代 |
| comb-abort（fc90301 系） | -573K 是误读伪增益，修复后归零 |
| RRU 全量 raw 旁路（49c6c01） | WNS -1.7~-2.4 |
| younger-first issue | 周期 -0.01%，时序 -2.47ns |
| 受限双发射 | 周期零变化 |
| BPU/RAU/RRU 级移除 | 每级 -1.3ns 换 ≤0.1% 周期 |
| MUL s2 消除 | 求合进旁路路径，-1.4~-1.9ns |
| 零宽 link 覆盖 / 组合 store 数据转发 | 时序失败 |

## 5. 建议的移植顺序

1. **3.3 BJU OpSub 重排**：零风险，先落地。
2. **3.4 + 3.5 issue 链/复位门**：周期中性时序件，为后续 IPC 腾余量。
3. **3.1 MUL-only raw 旁路**：最大 IPC（crypto -1.05M），先做、先测 193 是否
   仍闭合。
4. **3.2 4KB 字 cache**：工作量最大（整段 EXT 移植 + 与组合 store 捕获的
   共存验证），放最后；若不闭 193 则评估 188MHz。
5. **3.6 pblock**：视每次移植后的布局报告再定坐标。

## 6. 全部落地后的预期

```text
crypto 29,361,701 - 1.05M ≈ 28.31M
matrix 8,141,004  - 0.76M ≈  7.38M
stream/mixed 基本不变
总量 41,851,691 → 约 40.06M
```

- 193MHz：40.06M/193M + 5ms ≈ 212.5ms
- 188MHz（若 cache 顶破 193）：40.06M/188M + 5ms ≈ 218.1ms
- 185MHz：40.06M/185M + 5ms ≈ 221.5ms

即：即使 cache 迫使退回 185-188MHz，raw 旁路 + cache 的周期收益仍能把板级
用时从当前 221ms 再压到 ~212-221ms。

## 7. 纯 step-1 对照扫描与剩余修改的时序归因（08-15）

### step-1 定义与 185-195 全扫描

step-1 = `dbcfe87` + 仅四文件：`ISA.svh` BJU OpSub 重排、`MUL.sv` s0
无条件锁存、`IFU.sv`/`RAM.sv` 摘 `!rst`。周期中性：41,851,691 拍。

185.0-195.0 MHz、0.1 MHz 步长 101 个实例（`nice2`、12 路并行）结果：
正 WNS 共 19/101 点，散布在 185.2-192.0 MHz，192.0 以上全负。最高闭合点
192.0（+0.001），裕量最大 185.8（+0.156）、186.2（+0.110）。固定频点布局
确定：193.0 复现 -0.163，与首轮 step-1 综合一致。折算（+5ms）：
192.0≈223.0ms、191.2≈223.9ms、190.9≈224.2ms、185.8≈230.3ms。

### 剩余修改的单变量探针（193.0/196.0 MHz）

| 变体 | 193.0 | 196.0 | 193 最差路径族 |
|---|---:|---:|---|
| step-1 | -0.163 | - | BPU prs→byp 自环 |
| +XIU skd 锁存 | -0.350 | -0.182 | SRAM 响应移位→LSU skd |
| +LSU 域寄存 | -0.184 | -0.295 | LSU valid→BSE req_be_n |
| +XDC 扇出复制 | -0.109 | -0.193 | LSU addr→BPU byp |
| +EXT cache | -0.312 | -0.196 | LSU addr→BSE req_be_n |
| 全部叠加（apply） | -0.204 | -0.243 | LSU valid/req_cyc→BSE req_be_n |

单变量净效应被 ±0.15ns 级的布局重播种噪声覆盖，但与同 RTL、同频点对照
一致：只有 XDC 复制单独优于 step-1；cache 单独明确更差。四项都没有在逻辑
上缩短 step-1 的 RRU byp 自环（`RRU.sv` 在 dbcfe87 与 apply 之间未变），
它们修的是 SRAM 控制器族与 ALU 链尾部，并靠重播种抬升整体包络。

可信的量化项：

- XDC MAX_FANOUT 复制：200.0MHz 同 RTL 从 -0.428 → -0.141（+0.287ns）；
  193.0 对照 -0.366 → -0.204（+0.162ns）。
- EXT `rsp_src/req_src` 冗余 mux 删除：193.0MHz 从 -0.425 → -0.259
  （+0.166ns）。
- LSU 域译码寄存 + XIU skd 锁存：190.0MHz 从 -0.363 → -0.087（合并
  +0.276ns，含 rsp_src 修复，无法单列拆分）。
- cache 本体：193.0 约 -0.1ns（mux 删除后），换 matrix -765K 拍；周期收益
  与频率损失大致对冲，须靠上面三项修复兜住频率底。

结论：XDC 复制、rsp_src 删除、LSU 域寄存、XIU skd 锁存都保留；step-1 的
真正墙是 byp 自环，剩余修改不解决它，唯一在途的结构性尝试是
`exe-in-rru` 合并执行级。

## 8. exe-in-rru 合并执行级的修复与实测（08-15）

### 卡死根因

合并时 `BPU_IXU_out` 极性写反：`!rst` 项使 issue 槽恒为可推进，任何一拍
发不出去的 LSU 指令（如 LSU 满时的 load）被静默丢弃，其 prd 的 scoreboard
永远停在 in-flight，后续依赖该操作数的 ALU 永远等不到 rs1。修正为
`BPU_IXU_out = !reg_BPU_IXU_valid || issue`，恢复"发出后才推进、发不出就
停在槽里每拍重试"的 elastic 语义。

验证：fib + stream/matrix/mixed/crypto 全过，周期与 apply 基线完全一致
（41,077,440 拍：3,932,289 / 7,374,838 / 413,908 / 29,356,405）。

### 时序实测（200.0 MHz，nice2）

| 变体 | WNS | 最差路径 |
|---|---:|---|
| 合并基线 | -0.325 | RRU `reg_WBU_data[4] → reg_WBU_data[15]`（ALU 自环 7 LUT） |
| 去掉 cap 数据网复制 | -0.443 | LSU `reg_wbu_data → RRU skd_WBU` |
| RRU 单独 pblock | -0.485 | MUL `s1_prod → RRU reg_WBU` |

结论：执行级合并没有兑现时序预期，ALU 结果自环仍被旁路 mux + 长走线
支配；三种布局尝试均更差。方向保留为功能完整的 WIP 分支，不并入 apply。
apply 继续以 200.0MHz WNS -0.141（已生成 bit）、201.1MHz WNS -0.282 为
待上板候选：41,077,440 拍折算 200.0≈210.4ms、201.1≈209.2ms。

## 9. issue 停顿归因（08-15）

在 SIMU 中按原因统计 issue 槽停顿（同一周期数在两个分支一致）：

| workload | 总周期 | block | rs1 | rs2 | fu |
|---|---:|---:|---:|---:|---:|
| stream | 3,932,289 | 0 | 0 | 0 | 0 |
| matrix | 7,374,838 | 1,880,052 | 221,183 | 0 | 1,658,869 |
| crypto | 29,356,405 | 7,336,065 | 3,143,753 | 4,192,310 | 2 |

结论：

- stream 已 IPC=1.0，issue 零停顿，无周期杠杆。
- matrix 的 88% 停顿是 LSU/SRAM 忙；实测约 1 次访存/3 拍，恰好贴住单通道
  SRAM 吞吐极限，加深缓冲或纯流水改造都不再有效。
- crypto 的停顿几乎全部是 rs1/rs2 依赖延迟（load→use、mul→use 链），
  LSU 只有 2.62M 次请求、并不忙；历史上唯一的对应杠杆（MUL-only raw
  旁路，-1.05M 拍）在 apply 上以 -0.5~-1.16ns 时序代价证否。

因此周期侧的可挖掘项均已闭环。频率侧 apply 的确定性最优仍是
199.9/-0.127、200.0/-0.141；200.4 的 6 次重掷均 -0.471（种子确定），
对 200.4 最差路径的 set_max_delay 实验反而把其他路径顶出来（-0.746），
已放弃。210ms 不再作为硬性目标；下一步以外场板测 200.0/201.1/201.4
候选位流为主，按板测结果再决定是否继续攻频率或周期。
