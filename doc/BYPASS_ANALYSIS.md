# RRU→XIU 旁路机制分析与重构方向

## 当前数据链

一条依赖链在一个周期内走完：

1. `RFU` 在重命名时给每个源打 `byp_t`（Rdy / Alu / Mul / Lsu）并读 PRF；
2. `BPU` 的 `reg_BPU_IXU` 持有当前发射条目；
3. `RRU_IXU_data = bpu_fu_bypass(reg_BPU_IXU)` 组合地吃 ALU/MUL/LSU 写回；
4. `XIU` 从 `RRU_IXU_data` 组合地算 ALU/BJU/AGU，并把结果存进
   `reg_WBU_data`。

背靠背 ALU 的最差路径因此是：

```text
RRU.reg_BPU_IXU[Rs1][byp]
  -> RRU 4:1 数据 mux
  -> RRU_IXU_data[Rs1][rdata]
  -> XIU ALU CARRY4 链
  -> XIU.reg_WBU_data[wdata]
```

179.5MHz 实测约 5.42ns，其中路由约 3.09ns、逻辑约 2.32ns，逻辑里含
3 个 LUT、8 个 CARRY4。

## 为什么“把四选一提前到执行级之前”不能直接做

写回结果在 producer 的同一拍才从执行级寄存器出来，consumer 在下一拍
发射。若把旁路四选一移到 consumer 的输入寄存器之前，选择器只能在
producer 写回的**下一拍之后**看到数据，背靠背 ALU 会多等一拍，crypto
的长 ALU 链 CPI 明显上升。这正是历史实验“BPU 影子寄存器”失败的原因。

因此单发射、1-IPC 的 ALU 链必须保留这一条“寄存器输出 -> 组合旁路 ->
组合 ALU -> 寄存器”路径，不能靠简单加寄存器解决。

## 已排除的低风险方向

- 全局/局部 `MAX_FANOUT` 复制 `rru_ixu_data` 或 `byp`：WNS 反而恶化。
- RRU/XIU/MUL 的粗粒度 Pblock：恶化，因为把访存/IO 相关单元挤远。
- 32 位 carry-select 加法器：额外 mux 面积/扇出超过 CARRY4 收益，已测
  为负。
- 把数据 mux 局部移到 XIU：会丢失“该源来自哪个 FU”的信息，需要
  sideband 标签；历史上 sideband 版本在阻塞条目恢复数据时失败。

## 候选重构：把 ALU 计算和结果寄存器都移进 RRU

这是唯一能在不改变背靠背延迟的情况下，把最差路径的两个寄存器都放进
同一模块、去掉 RRU→XIU 跨模块路由的方案。

目标结构：

```text
RRU.reg_BPU_IXU
  -> RRU 内部 bypass mux
  -> RRU 内部 ALU CARRY4
  -> RRU.reg_ALU_WBU          // 当拍完成，且源/目的寄存器同模块
  -> WBU/RFU 写回接口
```

需要同步解决的握手问题：

1. ALU 的 `issue` 目前由 XIU 组合计算：
   `operands_ready && fu_ready && !flush`。`fu_ready` 依赖 XIU 自己的
   `skd_WBU_valid`。把 ALU 移入 RRU 后，WBU 两级缓冲也要一起移入 RRU，
   或至少把 `skd_WBU_valid` 的等价状态提到 RRU 侧。
2. BJU 的 flush payload 必须继续一拍注册后广播，不能把 RRU 内部状态机
   与 XIU 的 flush_q 形成组合环。
3. MUL/LSU 的 issue/结果仍留在 XIU/LSU，只有 ALU/BJU 的“计算 + WBU
   缓冲”搬到 RRU。`bpu_fu_bypass` 的 ALU 源改为读 RRU 的
   `reg_ALU_WBU`，路径退化为 RRU 内部 reg→mux→reg。
4. Konata/commit trace 阶段要随 WBU 缓冲位置一起改，仿真侧必须同步
   验证。

建议分三步做，每步都先跑 lint/fib + 四项 supervisor：

- Step A：在 RRU 里加一份组合 `alu_result` 影子逻辑（功能不接），先测
  路由变化，确认组合重复不伤时序；
- Step B：把 XIU 的 ALU WBU 两级缓冲移到 RRU，XIU 只负责 issue/握手；
- Step C：删除 XIU 侧的 ALU 数据路径，统一 trace/commit 语义。

若 Step A/B 的周期与 WNS 不是同时变好，立刻回退到 `c8b5e02` 基线，
不要保留半成品。

## Step A 实测（2026-08-13）

在 RRU 内放了同构 shadow ALU + shadow 结果寄存器（dont_touch），179.5MHz
测得：

- RRU 本地 shadow 路径：5.852ns，logic 3.464 / route 2.388；
- 原 XIU 路径：5.832ns，logic 2.824 / route 3.008。

结论：单纯“搬到 RRU”省了约 0.62ns 路由，但复制出的 ALU 逻辑多了约
0.64ns，净效果中性。因此真正的收益必须来自“搬走而不是复制”，即删除
XIU 侧 ALU 数据路径，避免两份加法/比较逻辑互相挤占布局；否则本地化
没有意义。该 shadow 探针已移除。

## CE-direct 实验（2026-08-13）

对两个两槽 WBU 缓冲的 skd 项做过 CE 直通（数据只在空槽且需要捕获时
才写 `wbu_new_data`，不再每拍做 skd-vs-new mux）：

- XIU `skd_WBU_data`：179.5MHz 由基线 +0.005 变为 -0.071，回退。
- RRU `skd_WBU_RRU`：179.5MHz 变为 -0.114，180MHz -0.070，回退。

结论：CE 直通没有把关键路径移出 skd 捕获 mux，反而增加了 CE 相关控制
路径；两级缓冲的数据 mux 并不是当前旁路墙的主要部分，路由才是。以后
不要继续在这两个 buffer 上做 CE 微调。

## Step B 实测（2026-08-13）

在 `/tmp` 独立副本里完成了“RRU 吸收 XIU 的 issue/ALU/BJU/WBU”原型：
删除了 XIU 模块，RRU 输出 MUL/LSU 请求和 flush；修了 issue 必须由
`RRU_IXU_valid`（含 `WORKING && !flush`）门控的 bug 后，lint/fib、
四项 supervisor、MUL 自测全部通过，周期与基线完全一致。

但时序没有双赢：179.5MHz WNS 从基线 +0.005 掉到 -0.279，最差路径变成
`MUL.s1_prod -> RRU 旁路/ALU -> RRU.reg_ALU_WBU`，路由约 3.8ns。搬走
ALU 后，MUL 写回旁路成为新的墙；局部寄存器并没有消除跨模块 MUL 源。

按预案回退，未合入 `mid`。下一步应停止对旁路链做模块搬家，转向：

1. CPI：修复/扩展 LSU 请求队列，或分析 crypto 的 MUL/load 依赖；
2. 双发射/乱序：把内存与 ALU 延迟重叠，而不是继续压单发射频率。

## 打桩时序（2026-08-13）

在 RRU/XIU 内临时加了四个 dont_touch 探针寄存器（RRU 旁路后、RRU 复制
ALU、RRU 复制 MUL 写回、XIU 输入后）。179.5MHz 下最差的探针是
`RRU.probe_alu_q`（本地复制旁路+ALU）：slack -0.273ns，整机 WNS
-0.311ns。再次证明即使所有寄存器都在 RRU 内，组合 ALU 本身仍然约
5.6ns，搬模块不能突破这条墙。探针已全部移除。

## 删除 WBU 寄存器实验（2026-08-13）

在 `/tmp` 副本中删掉了 RRU 的 `reg_WBU_RRU/skd_WBU_RRU`，改成执行单元
写回组合直连 PRF，并用 `!(|old_wd)` 例外避免 FLT 满时死锁。结果：

- 功能正确，四项周期与基线完全一致；
- 时序为负：179.5MHz -0.279、180MHz -0.301、182.4MHz -0.277；
- 最差路径变成 `MUL.s1_prod -> XIU.reg_WBU`。

结论：WBU 寄存器本身不是当前时序/CPI 瓶颈，删掉它只是把优先级 mux 和
PRF 写使能组合化，没有收益。已作废并回退。

## rename/flush 下 prd 复用的潜在竞态（2026-08-15）

提高 ExtRAM cache 命中率（字级 store 原地更新、64KB 三段式索引）后，
matrix/mixed 出现确定性死锁：BPU 中某条指令永久停在 `byp=BypLsu`，
而所有响应缓冲皆空。Verilator 逐拍打点（`[CAP]/[TOG]`，见
GOAL_ITERATIONS.md 迭代 2）显示 consumer 的 RFU 捕获时
`RFU_state[prs2] != WBU_state[prs2]` 且 WBU_RRU/LSU_WBU 都无结果：

- 同一物理寄存器在一个迭代内出现两次 `RFU_state` 翻转：一次是正常
  allocate，一次是 `state=WORKING` 下的 reallocate（说明该 prd 提前
  回到 FLT），随后还有 `state=RFU_REG` 的 flush walk restore；
- 关键序列与 24 次 j 迭代一次的 `beq` taken flush（squash 掉整个
  loop3 body，包括 mul r24）高度相关：被 squash 的 mul 的 RAT 恢复把
  `RAT[24]` 放回其 `old_wd`，而该 `old_wd` 可能已同时存在于 FLT 中，
  下一次 B 行 load 从 FLT 拿到同一 prd，造成 `old_wd == prd` 的自指
  分配，写回时再次释放该 prd，破坏 `RFU_state/WBU_state` 奇偶对。

这解释了为什么“只改命中模式、不改 RRU”也能触发：命中模式改变响应
到达时刻，把 rename/capture 与 squash 事件推进竞态窗口。修复需要让
prd 复用与 flush walk 的 RAT/RFU/FLT 恢复严格一致（例如恢复时检查
`old_wd` 是否已在 FLT，或为 prd 增加代数 tag），属于 RRU 结构级改动，
修好前不要再通过提高命中率来优化 matrix/mixed。
