# GOAL.md 迭代记录

> 目标：`T = Cycle / Freq + 5ms < 200ms`（迭代直到 199ms 为止）。
> 约束摘要：不得修改测试程序/专用加速/DMA 旁路；SRAM 只经 `req_*/rsp_rdata`
> 且等效 67MHz、三拍；不得利用测试指令特征做窄化；必须走
> `run_vivado/flow`；不得用 false_path/multicycle/max_delay 等伪约束。

基线（提交 324b359）：43,892,461 拍，192.3MHz 实测 233ms。

## 迭代 1：LSU WBU look-through 干净版

- 意图：GOAL.md 建议 3.1/1.1 + 裁决文档 B.2。省掉 LSU WBU 寄存一拍，
  crypto 的 load-to-use 每条少 1 拍。
- 分析：在 `wbu_in_valid && !reg_wbu_valid && !skd_wbu_valid &&
  WBU_LSU_ready` 时把当前组合响应直接作为 `LSU_WBU` 输出，当拍跳过 reg
  捕获，避免重复写回；BSE/EXT_MEM 优先级仍由既有 ready 仲裁处理。
- 实践：修改 `src/soc/LSU.sv` 的 `wbu_comb`/`wbu_rsp_ff`。
- 功能：fib 通过；四项 supervisor 通过。
- 性能（相对基线 43,892,461）：

  | workload | 基线 | look-through | delta |
  |---|---|---:|---:|
  | stream | 4,719,960 | 4,719,952 | -8 |
  | mixed | 427,585 | 415,290 | -12,295 |
  | matrix | 7,286,045 | 7,064,853 | -221,192 |
  | crypto | 31,458,871 | 29,361,711 | -2,097,160 |
  | 合计 | 43,892,461 | 41,561,806 | -2,330,655 |

- 时序：190/192/194 三点 WNS 分别为 -3.254 / -3.320 / -3.217ns，违例
  端点 2000+。组合响应直通 RRU 操作数链把 RAM 响应腿拉进关键路径，
  与裁决文档 B.2 一致，**已回退**（本轮尝试失败，计数 look-through
  方向的第 3 次）。

## 基线频率粗扫（150~201MHz / 1MHz）

- WNS≥0 的整数频率最高到 190.0（+0.049）；191.0=-0.017、192.0=-0.080
  均在 -0.15 以内。
- 结合此前 187.5~192.5 / 0.05MHz 细扫：WNS≥0 的最高点为 192.30
  （+0.032），预估 43,892,461/192.3e6 + 5ms ≈ 233.3ms（实测 233ms）。
- 距离目标：200ms 需要 ≤39.0M 拍 @201MHz，当前还差 ~4.9M 拍；
  look-through 可回 2.33M 但时序爆炸，已被第 3 次验证。

## 迭代 2：cache 命中率与字级 store 更新（部分回退）

- 意图：GOAL 建议 2.2/3.2。profile 显示 matrix 每轮 9.1 次 SRAM 访问
  （4 store + 4 C miss + ~1 杂项），C 行（96×128 词）在 16KB cache 里
  无法驻留；字级 store 命中后若更新 cache 行，下一轮 k 的 C 读可命中。
- 分析：写直通 + 字级 store 原地更新 dmem/tmem 并保持 valid；字节 store
  保持失效。为让 A/B/C 互不别名，把 cache 扩到 64KB 并做三段式索引：
  C→addr[15:2]、B 行→12256+addr[8:2]、其余→12384+addr[15:2]，tag 覆盖
  其余地址位。
- 实践：
  1. 字级 store 更新（16KB 保持）：stream 4,719,939（-21）、
     mixed 397,316（-30,269，-7.1%）、crypto 不变。但 matrix 与 mixed
     出现**确定性流水线死锁**（WBU 响应丢失、BPU 中指令永久停在
     BypLsu）。
  2. 64KB 三段式索引：crypto 31,394,769（-64K，无负收益，验证了
     tag-free 转发下扩大 cache 不伤 crypto），matrix 同样死锁。
- 根因排查（Verilator 逐拍追踪）：consumer 的 RFU 捕获时
  `RFU_state[prs]==WBU_state[prs]` 出现不一致（[CAP]/[TOG] 打点证实
  同一物理寄存器在一个迭代内被二次 rename/reallocate 触发状态翻转），
  且 WBU_RRU/LSU_WBU 均无对应结果可旁路，consumer 以 BypLsu 永久等待。
  增加 BPU 旁路观察 reg_WBU_RRU、修正三段式边界（C 行 95 跨到 12256）
  均不能消除死锁。该竞态与 RRU rename/flush/prd 复用相关，任何提高
  命中率（改变响应时序）的改动都会暴露它。
- 性能：字级 store 更新本身对 matrix 无收益（C 仍无法驻留），mixed
  -7% 但触发死锁风险，**全部回退**；保留基线 43,892,461。
- 结论：cache 命中方向的收益被该潜在竞态锁死；未修好前不要再改命中
  模式。crypto 的 load→use=6 拍受 SRAM 三拍+IOB 约束锁定（提前采样
  违反 67MHz 等效；look-through 组合直通 = -3.2ns 时序）。当前最
  可行的是时序路径修复。

## 迭代 3：关键路径扇出复制（进行中）

- 意图：192.30MHz 下最差路径为 route 主导：
  1. `reg_state[1]`（fo≈109）→ RFU_state WE / RAU_RFU CE（4.61ns）
  2. EXT `rsp_src_q` → LSU `reg_wbu[wdata]`（4.76ns，81% 路由）
  3. BSE `rsp_src_q` → EXT_CACHE `pend[2][alloc]`（5.02ns，71% 路由）
  4. XIU `reg_WBU[prd][4]` → BPU `Rs2.byp[1]`（5.00ns）
- 分析：前三者都是跨模块高扇出/长路由。用 MAX_FANOUT 复制
  reg_state[1]、BSE/EXT rsp_src_q 和 ext_mem_rsp_valid 驱动。
- 实践：XDC 增加 4 条 MAX_FANOUT 12/16（无 false_path/multicycle，
  合法）。
- 频率扫描：192.3/195.0/196.0 三点验证中。

## 迭代 4：MUL 改为 1 拍（已生效，-1.05M）

- 意图：GOAL 建议 3.1。crypto 循环携带链为 ld1→…→mul→add→a1，mul
  2 拍在其中占 1 拍可省空间；1M 迭代 × 1 拍 = -1.05M 拍。此前的
  OPTIMIZATION.md 把 MUL 拆成 3 个独立 DSP + fabric CARRY4，且 MUL 不
  在当前最差路径前十，具备去掉 P 寄存器的余量。
- 分析：删除 s1 乘积寄存器，乘积组合地从 s0 寄存器呈现（reg_s0 →
  DSP P → CARRY4 → WBU），保持 XIU_MUL_ready/WBU 握手的 1 槽语义。
  风险点在 DSP P→CARRY4→WBU 的组合路径时序。
- 实践：重写 `src/soc/MUL.sv`（保持端口与 Konata 接口）。
- 功能：fib 通过；mulselftest（16 组乘法 + 完成标记）通过；四项
  supervisor 通过。
- 性能：

  | workload | 基线 | 1-cycle MUL | delta |
  |---|---|---:|---:|
  | stream | 4,719,960 | 4,719,960 | 0 |
  | mixed | 427,585 | 427,585 | 0 |
  | matrix | 7,286,045 | 7,286,045 | 0 |
  | crypto | 31,458,871 | 30,410,295 | -1,048,576 |
  | 合计 | 43,892,461 | 42,843,885 | -1,048,576 |

  crypto 精确 -1 拍/迭代 ✓。预估 42,843,885/192.3e6 + 5ms ≈ 227.8ms。
- 频率扫描：192.3/195.0 验证中（重点看 DSP P→CARRY4→WBU 组合路径）。

  - 结果：192.3 WNS **-2.798**（1198 违例端点），最差路径
    `MUL/reg_s0[src2][17] → XIU/skd_WBU[wdata]` ≈ 8ns；DSP P→CARRY4→
    bypass→ALU 无法在一个 5.2ns 周期内完成，**已回退**。2 拍 MUL 在该
    器件上接近物理最优，-1.05M 拍不可实现。

## 迭代 5：LSU 写回响应相仲裁（在途）

- 意图：192.3 最差路径第 2 条是 `BSE rsp_src_q → EXT_CACHE
  pend[2][alloc]`（5.017ns，71% 路由）：BSE 响应优先位组合地门控 EXT
  响应 ready（`ext_xiu_rsp_ready = wbu_in_ready && !bse_xiu_rsp_valid`），
  把 BaseRAM 侧的 rsp_src_q 一路拉到 ExtRAM cache 的 pend 分配。
- 分析：把优先位做成寄存器（phase），且 phase 向正在呈现的一侧翻转、
  空闲时保持；捕获 valid 与数据 mux 使用同一 phase，响应不会被误丢。
  单一来源呈现时立即捕获（stream 无额外延迟），只有 BSE/EXT 真正并发
  时额外等 1 拍。
- 实践：修改 `src/soc/LSU.sv` 的 `wbu_comb` + 新增 `reg_bse_prio_q`。
  中途两个错误版本（ext_mem 自依赖导致流测试死锁；无保持的相位使
  stream +16.7%）均已修正。
- 功能：fib、四项 supervisor 全部通过。
- 性能（周期，与基线一致）：

  | workload | 基线 | phase 仲裁 |
  |---|---|---:|
  | stream | 4,719,960 | 4,719,966 |
  | mixed | 427,585 | 427,590 |
  | matrix | 7,286,045 | 7,286,050 |
  | crypto | 31,458,871 | 31,458,876 |

- 频率扫描：192.3/196.0 验证中。

  - 结果：192.3 -0.208、193.0 **+0.042**、193.05 -0.220、193.10 -0.086、
    193.20 -0.335、193.35 -0.374、194.0 -0.145、196.0 -0.179。WNS≥0 的
    最高点为 193.00（+0.042），相比基线最高点 192.30（+0.032）上移
    0.7MHz，且与已提交的 clk_boost XCI（193.0）一致。
    预估 43,892,467/193.0e6 + 5ms ≈ 232.4ms（基线 233.3ms）。
    已提交 `6df954d`。

  - 后续尝试（已回退）：去掉 `alloc_pop` 的 `!store_shake` 项，改用
    tmem/dmem 的 store-first 优先级，想把 LSU store-ready 路线移出
    pend-alloc 时序路径。193.0 变为 -0.164、194.0 -0.319，净负，回退。
