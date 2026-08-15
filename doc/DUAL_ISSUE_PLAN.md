# 双发射结构改造计划（dual-issue）

## 0. 约束与目标

- 不改 `run_vivado/flow/**`、`generate_bitstream`/`implement_design` 流程。
- 不改板级 IOB 寄存器策略、不改 SRAM 引脚时序。
- 全部改动为可综合、可迁移的 SystemVerilog，不依赖工具私有的 hack。
- 优先保持单拍 ALU（否则 crypto 的串行依赖链每级 +1 拍，收益会被吞掉）。
- 第一阶段只做“双 ALU 发射”，MUL/LSU 保持单端口；第二阶段再评估
  1 ALU + 1 MUL/LSU 的混合双发射。

## 1. 现状的吞吐墙

- stream 已是 IPC 1.0，单发射无 issue 停顿；只能靠第二发射口再提速。
- matrix 的 4 个 add 和 3 个 addi 是天然并行的 ALU 流，双 ALU 可把
  “加法和地址更新”两两同拍发射。
- crypto 主循环依赖链串行，双 ALU 帮助有限，但其地址/移位/逻辑段仍有
  可并行对。
- 200MHz 静态时序墙（ALU 自环、跨 bank CE、BSE be_n）说明任何新结构
  都不能再往操作数旁路路径上加逻辑；因此 slot1 的旁路一律复用到
  slot0 已有的匹配结果，不做第二套 prd 比较树。

## 2. 目标发射模型

每拍可发射 {slot0, slot1}：

- slot0：任意指令（ALU/BJU/MUL/LSU）。
- slot1：仅 `FuAlu`（首版）。
- 允许 slot1 与 slot0 存在 RAW：slot1 的源若等于 slot0 的 rd，则直接取
  slot0 的组合作数/结果（组合转发），不额外算 prd 匹配。
- 禁止 WAW/WAR：rd 相同、或 slot1 的源寄存器等于 slot0 的 rd 且 slot0
  不是能转发的 ALU 时，降级为单发射（slot1 延迟一拍）。
- slot0 是分支且 flush 时，slot1 同拍作废，恢复其 RAT/FLT 映射。

## 3. 分级改动

### 3.1 IFU 双取指

- `ICU_inst` 从 32 位/项改为 64 位/项（偶对齐双字），一次读出一对
  `{inst[odd], inst[even]}`。
- `PCU_off` 为奇数时，本拍先发 pair 的低字，高字入 1 项对齐缓冲；下一
  拍与下一个 pair 组对。
- 输出 `IFU_RRU_valid[0:1]`、`IFU_RRU_data[0:1]`，ready 采用两拍
  “slot0 必收、slot1 可收可不收”的握手。
- Commit counter 双份递增；redirect 恢复时清掉对齐缓冲。

### 3.2 RAU/RFU 双改名

- RAT 读口 ×4（两对源）；写口 ×2；FLT 出队 ×2。
- 顺序分配 prd：slot0 先取，slot1 后取，保证退休顺序可恢复。
- `rd_ready` 检查两个 prd；WAW（ard 相同且非零）在 RAU 用旁路比较降级。
- 每项继续携带 `old_wd/old_Fu`，flush 回卷按 slot0、slot1 依次归还。

### 3.3 RRU/BPU 双操作数捕获

- reg/skd 缓冲升级为 `RFU_XIU_t [1:0]` 对；elastic 握手按 slot0 为
  主推进单位。
- slot1 的 byp 标签复用 slot0 的 owner 比较结果；slot0→slot1 的 RAW
  在 BPU 内组合转发，不再走 WBU 头。
- 双 ALU 结果同拍进两端口 WBU 缓冲（reg+skd 变 4 项或两套 2 项）。

### 3.4 XIU 双执行

- 两套 ALU/移位器；slot0 可发 MUL/LSU，slot1 仅 ALU。
- BJU 只能在 slot0；slot1 的 `wbu_new_data` 与 slot0 分别进 WBU。
- flush 广播保持单发（slot0），slot1 被 squash。

### 3.5 WBU 双写回

- ALU 双口写回与 MUL/LSU 单口汇合，优先级 LSU > MUL > ALU0 > ALU1。
- PRF 双写端口；WBU_state 对同拍两个 prd 各翻转一次。
- 双写回与 flush 的竞态：flush 拍内 ALU1 结果只写 PRF、不回改 RAT。

## 4. 分步落地与验证门槛

1. IFU 双取指（外接口兼容单发射）：lint + fib + 四 workload 周期不变。
2. RAU/RFU 双改名（仍只发 slot0）：周期不变，diff 通过。
3. 双 ALU 发射 + 组合转发：四 workload 通过；记录 stream/matrix/crypto
   周期变化；运行 193/200MHz 综合看 WNS 是否恶化。
4. 若 IPC 提升但频率受损，再做频率回修（优先挪 slot1 的转发到 slot0 已
   存在的路径上，禁止在操作数数据路径加比较级）。

## 5. 预估

- matrix：4 add + 3 addi 双发后，add/addi 段约 -3~4 拍/迭代（约 -0.6~0.9M
  拍）；受单 MUL/LSU 口限制，总量降幅有限。
- stream：每词 addi×2 可双发，ld/st 仍单口，预计 5.0 → ~4.0 拍/词
  （-0.8M 拍）。
- crypto：并行对较少，预估中性或小幅为正。
- 时序风险集中在双 WBU 写回与 BPU 对缓冲的握手；每步都回到
  `make -C sim lint` + fib + 四 workload 后再提交。

## 6. step-2 接口细化（RAU 双改名）

IFU 输出改为 `IFU_RRU_valid[1:0]` / `IFU_RRU_data[1:0]` /
`RRU_IFU_ready[1:0]`，发射规则：

- `pref_valid` 时：lane0=预取字，lane1=0；接受后 `PCU += 1`。
- 偶数 `PCU_off` 且预测顺序且 ready[1]：lane0/lane1 同拍发射，
  `PCU += 2`、`cntr += 2`；ready[1]=0 时 lane0 发射、lane1 进 `pref`。
- 奇数或分支：仅 lane0，`PCU += 1`。
- flush 清 `pref`；IFU 的 reg/skd 输出缓冲先退化为 lane0-only 直通，
  由 RRU 的 pair 缓冲承担反压，后续再恢复双宽 elastic。

RAU pair 改名：

- RAT 4 读口（lane0/lane1 各 rs1/rs2）；FLT 连续出队 2 个 prd。
- 降级条件：任一 lane 的 `ard` 非零且两 lane 相同（WAW），或 lane1 的
  源寄存器等于 lane0 的 `ard`（RAW，首版不做槽间转发）时，只改 lane0，
  `RRU_IFU_ready[1]=0`。
- 两个 `rd_ready` 都必须成立才接受 pair。
- pair 映射到现有 RFU 缓冲：lane0→`reg_RFU_BPU`、lane1→
  `skd_RFU_BPU`；RFU/BPU 先按单发射消费，顺序天然保持。
- flush 回卷时 RAU_SKD/RAU_REG 与 RFU_SKD/RFU_REG 按 lane0、lane1
  顺序依次归还 RAT/FLT（pair 的两个条目恰好落在相邻回卷状态）。

## 7. step-2 首轮实现教训（已回退）

首轮直接把 IFU 改成 2 宽组合直通、RAT 改双写寄存器阵、FLT 改计数器的
尝试触发了 `RRU_IFU_ready ↔ IFU pair 数据 ↔ PCU` 的组合环：ready[1]
若依赖当前 pair 的 WAW/RAW 检查，而检查依赖 PCU，PCU 又由
`out_shake[1]`（依赖 ready[1]）推进，Verilator 报 UNOPTFLAT 并把整条
valid 链锁死；随后 IFU 卡在 FILLING，fib 全部错。已整体回退到
`d2175ef`。下一轮实现要点：

- WAW/RAW 检查放在 IFU 侧，作为 `res_valid[1]` 的门控；`RRU_IFU_ready[1]`
  只依赖 RRU 自己的寄存器状态（`FLT_has2`、`rd_ready_1`、
  `RAU_pair_ready`），不得引用 `IFU_RRU_data/valid`。
- 恢复 IFU 输出侧的 reg/skd 弹性缓冲（pair 缓冲），承担 ready 与 PCU
  之间的一拍解耦；不要用组合直通替代它。
- RAT 双写与 FLT 计数器逻辑单独建分支验证：先用 lane1 固定为 0 的方式
  回归单发射周期不变，再逐步打开 pair 接受。

### 7.1 第二轮尝试（仍回退）

把 WAW/RAW 移到 IFU、`ready[1]` 只依赖寄存器状态后，Verilator 仍报
`rru_ifu_ready → res_IFU_RRU_valid → RRU.flush → ...` 的 UNOPTFLAT；即使
摘掉 ready 上的 `!flush` 也未消除，fib 依旧全错。判断为组合直通握手与
`RRU.flush`/PCU 之间的分析环。下一轮固定采用：

- IFU 输出恢复 2 项 pair 缓冲（reg/skd 弹性对），不再组合直通；
- `RRU_IFU_ready[1:0]` 用寄存器输出（一拍 ready 延迟由 pair 缓冲吸收），
  彻底切断 ready 与 PCU/valid 的组合依赖；
- 先只打开 lane0 验证周期不变，再逐步开放 lane1。

### 7.2 第三轮尝试（仍回退，目标回合审计 blocked）

把 fetch 与 shake、rename 与 ready 拆成独立 `always_comb` 块后，
`rru_ifu_ready` 的 UNOPTFLAT 消失，但同构组合环转移到
`res_RAU_RFU1_shake`（路径经 `rd_ready`/`RAU_RFU_out` 回自己）。说明
Verilator 对这套“组合直通 2 宽握手”进行信号级环分析时，跨块写法不能
规避；必须改成文档 7.1 的“pair 缓冲 + 寄存 ready”完整握手，或对相关
UNOPTFLAT 显式豁免，二者需要用户授权方向。已回退保绿。
