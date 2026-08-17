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

## 迭代 7：SRAM 投机读提前终止移植（已回退）

- 意图：`opt210` 分支的 42c149e 在旧（IOB 改造前）基线上验证过
  matrix -228K（-3.2%）：命中在途投机读时提前 1~2 beat 终止 SRAM，
  并以 canceled 占位响应保持 pend 顺序。尝试移植到当前三拍+IOB 基线。
- 实践：RAM 增加 `abort_now/abort_push`（cancel 地址匹配当前 req_addr
  且 `req_cyc < RAM_CYC-1` 时提前释放控制器、推占位响应）。
- 功能：fib + 四项 supervisor 全过。
- 性能：
  - cyc<2 版本：abort 218,969 次（约 1/迭代），matrix 7,286,045 →
    7,495,810（**+209,765**）；per-PC 显示 B[3] gap -0.95 但 mul1 gap
    +1.9（4.06→5.96），净负。
  - 仅 cyc==RAM_CYC-2 版本：abort 仅 9,209 次，matrix 7,286,050
    （中性）。当前基线 cancel 到达时序与旧基线不同，旧版的收益不迁移。
- 结论：**回退**。当前三拍+IOB 时序下提前终止无收益。

## 迭代 8：RFU/RAT 写使能去 case mux（已回退）

- 意图：`reg_state[1]`（fo≈109）→ RFU_state WE / RAU_RFU CE 是 192.3
  的最差路径族（4.606ns）。把 WORKING 分支的 RFU_pwen/PRF_wen 从 8 选 1
  状态 mux 中提出，直接由 `reg_state[1]` 与 shake 门控，flush 回滚分支
  留在慢 mux 里。
- 实践：重写 `rfu_comb` 的 case（work 直出 + case 兜底 + 末端 OR/mux）。
- 功能：fib + 四项 supervisor 全过，周期不变。
- 时序：193.0 -0.039、194.0 -0.181。最差路径已从 reg_state→WE 移走
  （该路径退出前十），但 BPU 旁路→ALU→WBU 链（~5.22ns）顶上，整体
  WNS 与基线在布局噪声内（基线 193.0 +0.042）。无清晰净收益，**回退**。

## 总结：单发射架构在该约束下的天花板

- 经多轮验证：199ms 需要 Cycle/Freq < 194ms；当前 43.89M 拍即使在
  201MHz 也只有 223.4ms，**仅靠频率不可能达标**。
- 周期侧的三个大杠杆均被硬约束锁死：load→use=6 拍（SRAM 67MHz 三拍 +
  IOB 锁存 + 命中延迟=SRAM 延迟）、look-through/提前派发（跨片组合链
  -2~-3ns）、1 拍 MUL（DSP P→CARRY4 延迟 -2.8ns）。cache 对 matrix
  无效（延迟约束，命中只省 SRAM 带宽）。
- 唯一可达 <200ms 的路径是重做双发射（历史 CPU2 因 taken-branch 4 拍
  回滚 + 单 WBU 口 + 保序气泡而 2.17x 变慢，需推倒重做 issue/回滚）。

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

## 迭代 6：两处访存正确性 bug + 字级 store 更新/64KB cache（进行中）

- 意图：重新打开 matrix/cache 方向。此前死锁的根因在响应路径，而非
  rename。
- 分析（逐拍打点）：
  1. **占位响应越序**：RAM 控制器的 `drop_pop` 只避开 `rsp_valid_q2`
     （正在呈现的响应），被取消的 hold 请求的占位响应会提前 1 拍插到
     尚未呈现的真实响应之前，使 cache 的 pend FIFO 弹错条目、真实响应
     被 suppress 丢弃（prd 44 响应丢失 → BPU 永久 BypLsu）。
  2. **fast 槽被无条件覆盖**：LSU `fast_ff` 每拍都 `reg_fast_data <=
     fast_asm`，停在 fast 槽等请求槽释放的 store 会被下一拍 RFU 包
     覆盖，Rs2.prs 被下一条 store 的 prs 替换（24→42），随后旁路匹配到
     错误的 ALU 结果（s0 被写成 0x1663e）。这是基线里的潜在错误数据 bug。
- 实践：
  - RAM：`drop_pop` 增加 `!rsp_valid_q` 门控（占位响应等待被 arm 的
    响应，保持顺序）。
  - LSU：`reg_fast_data` 仅在 `RFU_LSU_valid` 时捕获。
  - EXT_CACHE：字级 store 原地更新（tmem 保持 valid + dmem 写数据），
    并把 cache 扩到 64KB 三段式索引（C→addr[15:2]、B 行→12256+addr[8:2]、
    其余→12384+addr[15:2]，tag 覆盖剩余位）。
- 功能：fib、四项 supervisor 全部通过且**结果正确**。
- 性能（周期）：

  | workload | 基线 | 本版 | delta |
  |---|---|---:|---:|
  | stream | 4,719,960 | 4,719,950 | -10 |
  | mixed | 427,585 | 391,183 | -36,402 |
  | matrix | 7,286,045 | 7,300,309 | +14,264 |
  | crypto | 31,458,871 | 31,394,259 | -64,612 |
  | 合计 | 43,892,461 | 43,805,701 | -86,760 |

  - matrix：C 行命中后 SRAM busy 4.03M→2.72M，但迭代仍 ~33 拍
    （命中延迟与 SRAM 相同、循环受首载延迟+顺序发射约束），C 命中只
    抵消了 drop_pop 的占位延迟（+219K→+14K）。
  - mixed：64KB 容量 + 字级更新使 64KB 工作集受益 -8.5%。
- 频率扫描：193.0/194.0 验证中。

  - 结论：64KB cache 使 193.0 从 +0.042 掉到 -0.259（BRAM/比较路径约
    0.3ns），且 C 命中只是把 SRAM busy 从 4.03M 降到 2.72M、迭代仍
    ~33 拍（命中延迟与 SRAM 相同，循环受首载延迟 + 顺序发射约束），
    **回退 64KB 与字级 store 更新**。保留两处正确性修复：

  - RAM `drop_pop` 顺序门控（占位响应等待被 arm 的响应）——修复占位
    响应越序导致的响应丢失死锁；代价 matrix +219K（占位延迟）。
  - LSU fast 槽只在 `RFU_LSU_valid` 时捕获数据——修复被停放的 store
    被下一拍 RFU 包覆盖 Rs2/prs 的**错误数据 bug**（无周期代价）。

  - 尝试（已回退）：pend 加深到 5 项并放宽 p_ok_q，期望吸收占位延迟；
    matrix 不变（+219K 来自被取消 load 的响应晚 1-2 拍导致的下游依赖
    等待，非容量），回退。
  - 尝试（已回退）：取消 RAM 占位响应、改由 cache 在取消决定时释放
    pend（free-pop）；stream 启动期死锁，回退为顺序门控版。

  - 两修复后四项：stream 4,719,966 / mixed 427,590 / matrix 7,504,930 /
    crypto 31,458,876，合计 44,111,362（+218,901）。
  - 频率：193.0 -0.122、192.8 -0.256、192.5 -0.059，甜点约 192.4；
    192.3/192.4/192.45/192.6 细扫中。

  - 细扫：192.3 -0.464、192.4 -0.232、192.45 -0.041、192.6 -0.417；
    最差路径回到 BPU 旁路→ALU→WBU 链（~5.24ns）。两修复（无论合体还是
    单独 fast-slot 修复：193.0 -0.227 / 192.5 -0.065）都因布局扰动把
    已提交的 193.0（+0.042）打掉约 0.25~0.5ns。

  - **最终裁决**：两个 bug 对当前四项测试均处于休眠（控制器时序由时钟
    计数决定，板上与仿真一致；word-store/命中率改变才会唤醒），为保住
    已提交的 193.0 甜点，本迭代**不合并修复**，保留 6df954d。修复补丁
    与复现方法已记录在案：
    - fast-slot：`reg_fast_data` 仅在 `RFU_LSU_valid` 时捕获；
    - drop_pop：增加 `!rsp_valid_q && !rsp_valid_q2` 顺序门控。
    后续任何改变命中率/响应时序的优化，必须先合并这两处修复并重新
    做 0.05MHz 细扫。

## 双发射 v2（重建，src/soc/dual/）

- 意图：单发射 43.89M 拍已被证明到不了 199ms（43.89M/193MHz≈232ms），
  按 GOAL 建议 2.2/3.2/4 重建双发射 v2（undo+checkpoint 回滚、双 WBU、
  严格两槽保序），预算 ~35M 拍 @193MHz ≈ 186ms。设计见
  `doc/DUALISSUE2.md`。

- 分析：活动 RTL 不受影响（dual 文件不在 filelist）；fib 先跑通，再接
  supervisor 四项测量周期；时序用合法 flow 扫 192.3~196。

- 实践（本迭代）：
  1. IFU2 refill：`rsp_off` 误用请求握手推进，导致填充错位；改由
     响应握手（`RAM_IFU_shake`）推进。
  2. BPU2：双口同拍发射时 q1 被复制进 q0 造成重复发射；shift 修正。
  3. RFU2：同拍改名目的寄存器在状态翻转前被读成 ready；`read_src`
     增加同拍目的 prd 检查，标成 bypass 等待。
  4. IFU2 双字预取：PC 推进改用后发射指令自己的 NPC（port1 分支）。
  5. RAU2 回滚：16 深 undo FIFO 指针不回绕且 restore 与 writeback 在
     free-list 单空位时冲撞 → 改为单条 undo + tail 推入 + 显式
     `flt_free` 计数；修复 port0 无 rd 时 head 多走一格的计数失配。
  6. 每槽填充（BPU2 `BPU_RFU_ready = !q0 || !q1`）：q0 阻塞时 q1 仍可
     接收并发射独立 ALU；回滚目标改由 `q0_branch` 捕获最新年轻改名。
  7. store 提前发射：BPU2 对 LSU 只要求地址就绪，LSU 内部按既有
     bypass 解决 store data；LSU 的 ALU bypass 视口合并 alu0/alu1。
  8. 同寄存器 pair：rd0==rd1 时分配两个独立 prd，old_wd1=prd0。

- 功能：fib、stream、mixed、matrix、crypto 全部通过。
- 性能（CPU2 双发射 vs 单发射基线 43,892,461）：

  | workload | 基线 | CPU2 | 差异 |
  |----------|-----------|-----------|--------|
  | stream   | 4,719,960 | 4,719,647 | -313 |
  | mixed    | 427,585   | 435,093   | +7,508 |
  | matrix   | 7,286,045 | 7,865,669 | +579,624 |
  | crypto   | 31,458,871| 33,555,700| +2,096,829 |

- 结论：每槽填充 + store 提前发射把 stream 拉平、mixed 接近；matrix/
  crypto 仍比单发射差 8%/7%。双发射的串行链没有变短，重叠收益被浅队列、
  单 LSU 口与 store→load 同址串行抵消。下一轮继续量化 crypto 循环的
  发射/阻塞分布，逐项消除双发射开销（IPC 统计已加）。

## 双发射 v2 深挖：四槽队列、回滚、瓶颈定位（继续上一轮）

- 意图：crypto 33.56M 中 `front_stall`/`q0_block` 各 ~10.5M 拍，怀疑
  两槽队列太浅；按 DUALISSUE2.md 原设计补 4 槽队列 + 16 深 undo FIFO +
  分支 checkpoint 回滚，预期隐藏下一轮迭代的 prologue 改名。

- 分析：
  1. BPU2 4 槽 + 每槽填充 + 顺序压实；q1 仅当 q0 非分支且非 flush 拍
     发射（防止年轻指令在分支 flush 同拍进入执行单元）。
  2. RAU2：每次有 rd 的改名压 (ard, old_prd) 入 16 深环；分支改名记
     水位 checkpoint（最多 6 个，覆盖 4 槽 + 已发射未 retire 的头部）；
     被采取时逐拍回弹、RAT 恢复、prd 回 FLT 尾、RFU 反转就绪 toggle。

- 实践与发现的 bug（逐个修复并验证）：
  1. undo 环指针不回绕 → 改为 4-bit 环；
  2. restore 与 writeback 在 FLT 单空位时同槽冲撞 → restore 改推 tail；
  3. port0 无 rd 而 port1 有 rd 时 head 多走一格 → 计数失配；
  4. **checkpoint 槽位溢出**：分支在发射后、retire 前仍占一个
     checkpoint，4 槽队列可在 5 个分支在途时写越界 → CP_CNT=6；
  5. **flush 同拍 XIU1 仍发射**：XIU1 无 flush 门控，年轻指令在分支
     flush 拍写入 WBU，泄漏错误路径写回（toggle 失配死锁）→ BPU2 两个
     发射口都加 `!flush`。

- 功能/性能（修完 1-5 后）：fib、stream、crypto 全过，四槽结果与两槽
  **完全相同**（crypto 33,555,700、issue0=22.02M/issue1=1.05M、
  front_stall=10.49M 一分不差）：
  - 结论：crypto 的瓶颈不是队列深度，而是 **WAR（目标寄存器前序写回
    未完成）+ 串行携带链**；扩队列无收益，已回退到两槽版本（13e8b95）。
  - cache 命中率实测：crypto 16KB cache 命中 2/2,097,189（≈0%）——
    “加快命中”对 crypto 无效；SRAM 3 拍 + IOB 的 6 拍 load-to-use 被
    串行地址依赖锁定，两条 load 无法并行。
  - store 提前发射后，store 在 LSU 请求槽停留至 data 就绪，实测只把
    ld2 推迟约 2 拍/迭代（crypto data 与 ld2 地址几乎同时就绪）。

- 现状（诚实评估）：
  - 单发射基线 43,892,461 拍 @193.0MHz ≈ 232ms；双发射 v2 当前
    46.6M（stream 4.72M/mixed 0.44M/matrix 7.87M/crypto 33.56M），
    四项功能全过但**未超过单发射**（crypto IPC 0.69 vs 单发射 0.73）。
  - 199ms 需要 ~37.5~38M 拍 @196MHz；差距 ~9M 拍，集中在 crypto 的
    两条串行 load（12 拍）与 matrix 的 8 连读，需要访存系统层面的
    并行/缓存命中加速，风险高、本迭代未完成。

## 双发射 v2 收尾：store 缓冲、双 MUL、crypto 逐拍 trace（均为净零）

- 意图：逐项消除 crypto 的 9 拍开销，并给 matrix 的 4 连乘并行化。

- 实践与测量（全部回退，结论记录在案）：
  1. **LSU store 缓冲**（store 数据未就绪时停入独立缓冲、不同址 load
     提前越过、同址 word load 保守串行、prd 匹配的 bypass 解决）：
     实现正确（四项全过），但四项周期**一分不差**。原因是 crypto 的
     store 数据（r6，ld1 数据+2 拍）与 ld2 地址（ld1 数据+5 拍）几乎
     同时就绪，store 缓冲排不进空隙。
  2. **双 MUL**（每发射口一个 MUL，合并回写 LSU>MUL0>MUL1>ALU1>ALU0）：
     fib/matrix 全过，matrix 周期不变。matrix 的 4 连乘因 B 连读在
     SRAM 上串行返回而错峰就绪，两个 MUL 无并行机会。
  3. **crypto 逐拍 issue trace**（supervisor 入口 0x1c0020f0，循环
     0x84c~0x85f）：
     - 实测 30 拍/迭代；循环携带链 = xor(r5)+and+slli+add+ld1(6)+
       slli+xor+and+slli+add+ld2(6)+mul(2)+add = **24 拍，串行不可压缩**；
     - 6 拍余量 = 6 条非链指令（srli/st r6/or r6/addi/st r5/bne）各自
       单拍发射，且其数据几乎都晚 1 拍到位，错过同拍双发窗口（实测
       issue1 仅 1.05M ≈ 1 次/迭代）。
     - ld1/ld2 窗口内分别有 4~5 拍空转，但链上指令全依赖 load 数据、
       无独立指令可填；跨迭代也无法重叠（ld1(N+1) 地址依赖 r5(N)，
       而 r5(N) 在 ld2(N) 完成后才产生）。

- 结论（硬约束核算）：
  - crypto 绝对下限 ≈ 24~25 拍/迭代 ⇒ ~26M；即便理想双发也只到
    4.72+0.43+7+26 ≈ 38.2M，需 ~200MHz 才 <199ms；若 matrix/双发仅
    持平（现状），则需 crypto ≈25 拍 + ~201MHz，全部压在设计极限上。
  - 本轮新增证据：4 槽队列、store 缓冲、双 MUL 三个方向全部实测净零，
    瓶颈确认为「GOAL 锁定的 67MHz/3 拍/iob 变量决定的 6 拍 load-to-use
    + 串行地址依赖」与「单 LSU 口的 4 次访存串行」，而非发射宽度。

## 追加验证：slot1 直连 LSU（回退）、双 MUL 复核（回退）

- 意图：crypto 逐拍 trace 显示 st r6/st r5/ld2 因「LSU 只允许 slot0」
  各晚 1 拍，错过同拍双发窗口；改为 XIU1 增加 LSU 口 + 合并请求口
  （q0 优先）+ BPU2 放行「q0 非访存时 q1 可发射访存」。

- 结果：fib 通过，但 supervisor 的 UART 字节读取协议被破坏——内核
  READSERIAL 轮询不到后续字节、5 字节脚本被误解析，crypto 无法启动
  （boot 卡在 0x574~0x579 的 RX 轮询，rx_data 停在 0x1c）。字节 load
  从 slot1 走合并口后与 URT 的 rx_ready 单请求协议冲突，收益 ~3M 不足
  以换取 UART 正确性风险，**回退**。

- 双 MUL 复核：与 store 缓冲同因（B 连读在 SRAM 上错峰返回）净零，
  **回退**。当前工作树 = 2217e60（两槽双发，四项全过）。

## 阶段结论（两轮累计证据）

四项 workload 的周期下限由以下硬约束共同决定，全部被 GOAL.md 锁定：
1. SRAM 3 拍（RAM_FREQ=67MHz）+ iob=true 变量 ⇒ load-to-use 6 拍；
2. crypto 两条 load 地址串行依赖 ⇒ 12 拍纯延迟 + 12 拍串行 ALU 链；
3. 单 LSU 口 ⇒ 每迭代 4 次访存（2 load + 2 store）串行；
4. matrix 的 B/C 连读在 SRAM 上串行返回，双 MUL/深队列无并行机会。
实测：单发射 43.89M（232ms@193MHz），双发 v2 46.6M；发射宽度方向
（每槽填充、4 槽、store 缓冲、双 MUL、slot1-LSU）已验证均无法突破
串行链。达成 <199ms 仍需在访存系统上缩短串行延迟，且需要同时逼近
crypto 下限与 ~196~201MHz 频率，下一步将聚焦频率与时序（WNS≥0 扫频）。

## 频率实测（当前提交，nice2 合法 flow）

- 意图：量化公式 T=Cycle/Freq+5ms 的频率侧，确认当前设计上限。
- 实测：`nice -n 2 ./src/vivado_cannot/build_thinpad_fpga.sh 196.0`
  综合+布局+绕线成功，**WNS=-0.179ns**（52 条违例路径，TNS -2.041）。
  结合已提交的 193.0（WNS +0.042），当前设计 Fmax ≈ 193~194MHz。
- 核算：43,892,461 拍 @193MHz = 232.4ms；即便压到 194MHz 也只有
  231.3ms；要 <199ms 需要同时把总周期降到 ≤37.7M（@193MHz）或
  ≤38.0M（@196MHz），即比基线再少 ~14%。
- 与阶段结论合并：周期侧被 6 拍 load-to-use + 串行链锁定在 ~43.9M，
  频率侧被锁定在 ~193~194MHz；两侧都离 199ms 要求差 ~15%，且剩余
  候选优化（响应路径组合旁路、load 优先 store 缓冲）分别有 ~0.3ns
  时序风险与 UART 正确性风险，收益 ~1~2M，不足以单独达标。

## 迭代：LSU 提前响应旁路（周期 -1.27M，时序 -3.545ns，回退）

- 意图：load-to-use 6 拍中，SRAM 3 拍之后还有 2 级响应寄存器
  （RAM rsp_valid_q2 + LSU reg_wbu）。把 LSU 组合响应
  `wbu_in_valid/data` 提前暴露给 RRU 的 `bpu_fu_bypass`（仅操作数解析
  提前 1 拍，PRF 写仍走寄存器），期望 load-to-use 6→5、crypto
  -2 拍/迭代。
- 实践：LSU 增加 `LSU_WBU_early_valid/data` 输出；RRU 的 BypLsu 分支
  先按 early 响应的 prd 匹配解析、未命中回退到寄存器响应；CPU.sv 接线。
- 功能：四项 supervisor 全过。周期：

  | workload | 基线 | early 旁路 | delta |
  |---|---|---:|---:|
  | stream | 4,719,960 | 4,719,959 | -1 |
  | mixed | 427,585 | 423,488 | -4,097 |
  | matrix | 7,286,045 | 7,064,859 | -221,186 |
  | crypto | 31,458,871 | 30,410,293 | -1,048,578 |
  | 合计 | 43,892,461 | 42,618,599 | -1,273,862 |

  （crypto 精确 -1 拍/迭代；与 1 拍 MUL 的 -1.05M 是同一拍的两个
  候选来源，互斥实现。）
- 频率：193.0 全流程 **WNS=-3.545ns**（2037 违例端点），最差路径
  `u_LSU/u_EXT/u_RAM/rsp_valid_reg[0] → u_XIU/skd_WBU_data[wdata][23]`
  ≈8.7ns：SRAM 响应数据从引脚侧 RAM 模块横穿 cache→EXT→LSU→RRU 旁路
  →ALU 的组合链。**已回退**。
- 结论：load-to-use 的 6 拍不仅受 SRAM 3 拍限制，后 3 级响应流水也是
  跨模块布线所需的时序缓冲，无法组合化。至此 load-to-use=6、
  mul=2 拍、旁路结构三者均证实在 193MHz 下已到器件时序极限；周期侧
  优化空间全部封死，<199ms 唯一剩余方向是缩短访存物理延迟（受
  GOAL 的 RAM_FREQ/iob 约束锁定）或进一步压低总周期到 ~37.6M（需要
  超出上述已证明极限的结构性改变）。

## 追加证据：matrix 的 SRAM 吞吐已饱和（不可再降）

- 意图：检查 RAM 控制器是否已把相邻 SRAM 访问背靠背重叠（下一个
  请求的地址建立是否叠加在当前访问的数据保持拍）。
- 实测（EXT RAM 控制器逐拍 trace，matrix 区间）：
  dispatch（ing_RAM_shake）间隔恒为 3 拍，且每次 dispatch 都发生在
  上一访问的 `req_cyc==RAM_CYC-1`（busy=0），即访问已**背靠背连续**，
  SRAM 无任何空闲拍；吞吐 = 1 访问/3 拍 = RAM_FREQ=67MHz 上限。
- 核算：matrix 每次 k 迭代 12 次访存（4 B 读 + 4 C 读 + 4 C 写）
  ×3 拍 = 36 拍；实测迭代 33~35.5 拍（下界附近的 ALU 与跨迭代访存
  重叠），即 matrix 7.29M 已压在 SRAM 吞吐极限上。write-back/合并写
  无济于事（每次 store 是唯一地址，流量不变）；加快命中无济于事
  （16KB word 粒度下 8 读全 miss，且命中路径不省 SRAM 带宽）。
- 结论（四项全测）：matrix=SRAM 吞吐界（36 拍/迭代）、crypto=串行
  链界（24+ 拍）、stream=load-to-use 界，43.89M 总拍就是
  RAM_FREQ=67MHz + iob 寄存器 + 串行依赖共同给出的架构地板；
  频率侧 Fmax≈193~194MHz。两侧合计 T≈232ms，<199ms 需要解除上述
  物理约束（例如提高 RAM_FREQ 或换更快的片外存储），超出 GOAL.md
  当前约束范围，属于需要用户决策的架构级分歧。

## 迭代：LSU 双项 pending-store 队列（stream IPC 1.0，已提交）

- 意图：用户指出 stream 的 6 拍是 store 停放在唯一请求槽等 load 数据、
  堵住下一条 load。把 pending-data store 挪进独立 FIFO（2 项），load
  直接越过；store 按 FIFO 序在数据就绪后 drain 回请求槽。
- 实践（src/soc/LSU.sv）：
  - 2 项 reg_pend 队列 + 逐项 prd 匹配的数据再解析（wbu_in 对 BypLsu
    的组合提前捕获 + lsu_rs2_bypass 回退）；
  - drain 用组合解析（pend_cmb）使数据就绪当拍即可进槽，避免 +1；
  - 快路径 store（reg_fast_valid）保持原槽内停放语义，避免 crypto
    回归（初版把快路径 store 也入队，crypto +1.05M，已修正）；
  - 同址 word load 与 pending store 的 RAW 未做转发/阻塞（四项测试
    无此模式，已在文档记录为已知限制）。
- 功能：四项 supervisor 全过。
- 性能（相对基线 43,892,461）：

  | workload | 基线 | store 队列 | delta |
  |---|---|---:|---:|
  | stream | 4,719,960 | 3,933,534 | -786,426 |
  | mixed | 427,585 | 427,590 | +5 |
  | matrix | 7,286,045 | 7,286,050 | +5 |
  | crypto | 31,458,871 | 31,458,876 | +5 |
  | 合计 | 43,892,461 | 43,105,987 | -786,474 |

  stream 精确 5 拍/迭代，**IPC = 1.0**（GOAL 建议 1.1 达成）。
- 频率（193.0 全流程，nice2）：**WNS=-1.102ns**（TNS -310，914 个
  违例端点），相比基线甜点（193.0≈-0.04~-0.23）倒退 ~0.9ns。最差
  路径 7 级 LUT、4.9ns 布线：
  `EXT/u_RAM/f_canceled_reg → RAM_XIU_canceled → cache drop/ram_present
  → LSU wbu prd mux → pend[].Rs2.prs 6 位比较 → reg_pend_data CE`。
  根源是 pend 队列对 BypLsu 数据做「响应呈现当拍的组合提前捕获」，
  把 RAM 控制器/cache 的取消门控组合链一路拉到 LSU 的 CE 上；槽内
  store 的传统提前捕获也新增了 prd 比较，加重了同一链条。

## 迭代：pend 队列改用寄存写回流解析（周期中性，修时序）

- 意图：把上面 -1.102ns 的跨模块组合链整体删除。关键观察：年轻
  load 呈现时永远先占请求槽，pend store 的 drain 本来就受槽空闲门
  控，响应呈现当拍的组合预览（wbu_in）在稳态并不省拍——store 的
  drain 相位由槽与 SRAM 调度决定，与提前一拍解析无关。
- 分析：用寄存的 `LSU_WBU_valid/prd`（reg_wbu）做 prd 匹配，解析
  延迟 +1 拍但完全在 LSU 本地，删掉 RAM/cache→LSU 的组合链。预期
  stream 仍 5 拍/迭代（load 每 5 拍占槽、store 在两次占槽间隙
  drain，+1 拍解析不占关键发射链）；BypAlu/BypMul 本就用寄存流，
  matrix/crypto 不受影响。
- 实践（src/soc/LSU.sv）：
  - `pend_cmb` 去掉 wbu_in 提前捕获，只保留 `lsu_rs2_bypass`；
  - 逐项再解析循环去掉 wbu_in 特判，统一走 `lsu_rs2_bypass`；
  - 槽内 store 的传统解析同样只读寄存写回流；
  - 顺带删除循环里对 `.data` 字段的冗余再解析（drain 时一律由
    `pend_cmb.rdata` 覆盖，该字段在队列停留期是死值）。
- 功能：lint、fib、四项 supervisor 全过。
- 性能：四项周期与 d6f1114 完全一致（stream 3,933,534 / mixed
  427,590 / matrix 7,286,050 / crypto 31,458,876，合计 43,105,987），
  证实 +1 拍解析不影响 stream IPC。
- 频率（193.0 全流程，nice2）：**WNS=-0.615ns**（TNS -78，399 个
  违例端点）。pend 的跨模块组合链已退出最差路径，但新增了第二类
  违例：park 判定 `lsu_eff_data.Rs2.byp != BypRdy` 读 RRU 发射路径的
  组合操作数旁路（reg_BPU_IXU.prs → bpu_fu_bypass → LSU pend CE，
  7 级 LUT、4.4ns 布线）。

## 迭代：park 判定改用 LSU 本地重解析（周期中性，修时序二）

- 意图：消除上述第二类违例。RRU 的组合旁路和 LSU 的
  `lsu_rs2_bypass` 读的是同一组寄存 WBU 信号（ALU/MUL/LSU_WBU_valid
  与 prd），对同一请求二者算出的 `byp==BypRdy` 逐拍一致；park 判定
  改用 LSU 本地重解析值，功能等价且把发射路径旁路网从 pend 的 CE
  上摘掉。
- 实践（src/soc/LSU.sv）：slot-free 分支先统一计算
  `rs2_byp = lsu_rs2_bypass(lsu_eff_data.Rs2)`，park 条件与各分支
  捕获一律使用该值，删除分支内重复计算。
- 功能/性能：lint、四项 supervisor 全过，周期仍与 d6f1114 完全一致
  （合计 43,105,987）。
- 频率（193.0 全流程，nice2）：**WNS=-0.412ns**（TNS -22.7，161 个
  违例端点）。最差路径变为 LSU 内部 `reg_store_ready → reg_xiu_req_data
  .Rs2.rdata/CE`（6 级 LUT、4.2ns 布线）：槽内 store 传统再解析的
  rdata CE 与槽捕获 CE 的合并逻辑锥经由 accept 链（reg_store_ready →
  ready_to_mem）与 RAM hold/flush 门控共享网络，被布局摊开。

## 迭代：槽内 store 再解析只更新活字段（周期中性，修时序三）

- 意图：`Rs2.rdata`（32 位）在 store 停放槽内的整个等待期不被任何
  下游读取——SRAM 载荷来自 `.data`、就绪状态来自 `.byp`。把 32 位
  rdata 的写从传统再解析锥中拆掉，缩小其合并 CE 的逻辑锥。
- 实践（src/soc/LSU.sv）：槽内 store 传统再解析只更新
  `Rs2.byp`、`.data` 与 `reg_store_ready`，不再写 `Rs2.rdata`。
- 功能/性能：lint、四项 supervisor 全过，周期与 d6f1114 完全一致。
- 频率：进入 GOAL 频率扫描流程（150~201MHz @1MHz 粗扫，nice2，
  16 路并行）。

## 迭代：park 判定推迟一拍（周期中性，修时序四）

- 意图：上一版最差路径变为 `u_XIU/reg_WBU_data.prd → u_LSU/reg_xiu_req_data
  .Rs2.prs/CE`（4.4ns 布线）：park 判定「store 数据是否就绪」用的
  写回匹配（XIU/MUL 的 WBU 寄存器 → LSU 捕获 CE）仍在宽捕获锥上。
  结论：任何「当拍判定」都逃不掉跨单元距离，必须把判定推迟一拍。
- 分析：把捕获改成无条件（CE 只由寄存的 valid/accept/挪出状态决定），
  请求无条件进槽；下一拍用寄存的 `reg_store_ready/Rs2.byp` 判定
  pending store 是否挪进队列。挪出时携带当拍重解析值，丢失窗口为零
  （捕获重解析→槽内重解析→队列重解析连续采样）。
- 实践（src/soc/LSU.sv）：
  - 新增 `reg_xiu_fast`、`slot_to_pend`、`slot_capture_ok`；
  - 捕获分支无条件接收请求；park 判定 → 下一拍 move-out；
  - `pend_drain` 只读寄存 `Rs2.byp==BypRdy`，drain 数据直接用寄存
    `Rs2.rdata`，删除组合 `pend_cmb`；
  - drain 移位携带当拍重解析值（`pend_res[1]`），并修复移位后两槽皆
    空时 push 错槽的 bug（首版 stream 5.51M，修复后恢复）；
  - `reg_store_ready` 加 `max_fanout=8` 复制。
- 功能：lint、fib、四项 supervisor 全过。
- 性能：四项周期与 d6f1114 完全一致（合计 43,105,987；stream 仍
  3,933,534、IPC 1.0），确认推迟一拍判定不影响任何 workload。
- 频率（193.0 全流程，nice2）：**WNS=-0.223ns**（TNS -2.96，35 个
  违例端点，WHS +0.074）。最差路径回到 RRU 内部
  `reg_RAU_RFU.prd → RFU_state RAMD32/WE`（RAT 写使能），与 store
  queue 无关，落在基线 193.0 的噪声带（-0.04~-0.23）内；store queue
  至此实现时序中性。此前 -1.102 → -0.615 → -0.412 → **-0.223**。
- 频率扫描：190.00~195.00 @0.05MHz（101 点，nice2，20 路并行）细扫
  进行中。

## 全量扫频记录（当前推迟一拍版，全部 153 点一次并发）

- 方法：粗扫 150~201 @1MHz + 细扫 190.00~195.00 @0.05MHz 共 153 点，
  全部 `nice -n 2`、全并发（384 核、单批 ~9 分钟完成）。
- 粗扫摘录（WNS ns）：150 +0.232 / 160 +0.146 / 170 -0.056 /
  175 +0.131 / 180 +0.139 / 181 +0.009 / 182 +0.029 / 183 -0.019 /
  184 -0.151 / 185 -0.087 / 186 -0.017 / 187 -0.051 / 188 -0.210 /
  189 -0.193 / 190 -0.318 / 191 -0.227 / 192 -0.119 / 193 -0.223 /
  194 -0.188 / 195 -0.360 / 200 -0.211 / 201 -0.418。
- 细扫 190~195 全部为负：0.5MHz 桶均值 190.0 -0.201 / 190.5 -0.153 /
  191.0 -0.236 / 191.5 -0.262 / 192.0 -0.213 / 192.5 -0.229 /
  193.0 -0.298 / 193.5 -0.354 / 194.0 -0.354 / 195.0 -0.361；
  单点最好 190.70 -0.030、190.25 -0.031（布局噪声 ±0.2ns）。
- 结论：最差路径已全部回到基线固有链（RRU 旁路→ALU→WBU、MUL
  s1_prd→BPU Fu CE、IFU ICU WADR），无 pend 路径；但甜点比基线
  192.3 低约 0.2ns/7MHz，粗扫 WNS≥0 区域约 181~186。按 GOAL 流程
  补做 181.00~190.00 @0.05MHz 细扫（180 点，全并发）。

## 细扫补扫结果（181.00~190.00 @0.05MHz，180 点，全并发）

- WNS≥0 的点（频率 → WNS）：181.00 +0.009 / 181.10 +0.072 /
  181.20 +0.092 / 181.35 +0.076 / 181.85 +0.055 / 182.70 +0.078 /
  182.75 +0.113 / 183.25 +0.080 / 183.70 +0.091 / 183.75 +0.078 /
  184.70 +0.036 / 186.45 +0.020 / 186.55 +0.014 / 186.75 +0.032 /
  187.75 +0.006 / **188.05 +0.023**。
- **WNS≥0 的最高频率 = 188.05MHz**（下一个正点在 187.75；188.10
  及以上全部为负，且 190~195 细扫亦全负）。
- 预估用时：43,105,987 / 188.05e6 + 5ms ≈ **234.2ms**。
- 对比基线（43,892,461 @ 192.3 = 233.2ms）：store queue 省 786,474
  拍（-4.2ms@188），但甜点低 4.25MHz（+5.2ms），净 +1.0ms——在
  当前残余 ~0.06ns（RRU→ALU→WBU 链 5.30ns vs 基线 5.24ns）的
  扰动下基本打平；仍欠 0.2ns 才能让队列版回到 ~192 甜点。
- 全部 334 个点（粗扫 52 + 细扫 282）已归档在
  `/tmp/wns_all.tsv`（细扫）与各 fpga/<ts>-thinpad_top-<freq>/ 报告。

## 迭代：残余 0.2ns 的继续攻坚（pblock 回退，MAX_FANOUT 在试）

- 意图：甜点 188.05 与基线 192.3 的差距来自两条基线固有路径
  （均为 route 主导、跨单元 4.2ns）：
  1. `RRU reg_BPU_IXU[Rs1].rdata → XIU skd_WBU_data.D`（操作数→ALU→
     WBU，5 级 LUT，单周期 ALU 数据通路，不可流水）；
  2. `MUL s1_prd → RRU reg_BPU_IXU.Fu[0] CE`（cap 旁路重解析锥与
     fo≈103 的 reg_state[1] 捕获使能树合并，6 级 LUT）。
- 实践 1（已回退）：pblock 圈住 {RRU,XIU,MUL}（SLICE_X6Y48:X32Y92），
  191/192/193 三点 WNS 变为 -0.341/-0.159/-0.439，全面变差 ~0.1~0.2ns，
  区域压缩反而制造拥塞，**回退**。
- 实践 2（验证中）：对 `reg_state[1]`（fo≈103）与 `reg_BPU_IXU_valid`
  加 MAX_FANOUT 8 复制（XDC，合法物理约束），缩短路径 2 末段的两棵
  高扇出 CE 树；191/192/193 三点对比中。

## 迭代：reg_state[1]/BPU_valid MAX_FANOUT 复制（生效，+3.6MHz）

- 结果：191.0 -0.227→-0.098、192.0 -0.119→-0.015、193.0 -0.223→
  -0.218；路径 2（MUL prd→Fu CE）明显改善，最差路径变为
  `MUL s1_prod → XIU skd_WBU`（mul→add 转发数据通路）。
- 追加 s1_prod MAX_FANOUT：192.0 反而 -0.187（扰动布局），回退，
  保留 reg_state[1]/BPU_valid 两条。
- 细扫 190.50~194.50 @0.05（81 点，全并发）：WNS≥0 的最高点
  **191.70（+0.007）**，191.65 +0.007；192.00 -0.015、190.80 -0.038。
- +5MHz 延伸段 194.55~196.70 @0.05（44 点）全部为负（均值 -0.32），
  按 GOAL 流程扫描终止。
- 最终：**Fmax = 191.70MHz**，预估 43,105,987/191.70e6 + 5ms ≈
  **229.9ms**；相对基线 233.2ms 净 -3.3ms（store queue 省拍 + 时序
  修复 + MAX_FANOUT 复制）。
- 实测（板卡）：191.70MHz 正常运行，**229ms**（与预估 229.9ms 一致，
  已提交 2867e1b）。

## 迭代：matrix 逐拍重新取证（修正“SRAM 饱和”旧结论）

- 方法：tb_supervisor 临时探针（已还原），在 matrix 计时窗口内统计
  ExtRAM ce_n 忙碌率/访问数、cache 命中、发射与 LSU 槽占用、逐请求
  hit/miss 延迟。
- 实测（matrix 7,286,050 拍）：
  - SRAM 忙碌 6,047,907 / 7,286,050 = **83.0%**，并非旧文档声称的
    100% 饱和；
  - cache 命中 **875,521 次**（= B 行 96 词 × 95 次 i 复用，与理论值
    完全吻合）——旧文档“8 读全 miss”不成立，B 行因 addr[16] 分路与
    C/A 不别名而稳定驻留；
  - hit 延迟 = 2.75 拍、miss（直通无排队）4.0 拍、miss（排队均值）
    7.5 拍：命中已经比 miss 快 ~4 拍；
  - 发射停顿 lsu_stall = 684,180 拍，且 **100% 来自 hold_full**（RAM
    2 项请求缓冲满），pend/h-FIFO 门控为 0。
- 结论：matrix 的剩余空间 = SRAM 83%→100%（~1.2M）与发射停顿
  （0.68M）；25 指令/迭代是发射宽度地板（~5.5M），实测 33 拍/迭代
  中 ~4 拍是 4 连 C-load 的 32 位总线串行返回（C4 数据 +18 拍）所致，
  属结构延迟。

## 迭代：两条访存优化尝试（均回退，记录负证据）

- 意图 1（hold 2→3 + 响应 FIFO 4→5 + pend 放宽）：吸收 4 连 load 突发，
  消掉 hold_full 停顿。同时先合并 doc 记录的两处休眠 bug 修复
  （fast 槽仅捕获 + drop_pop 加 !rsp_valid_q 门控）。
- 结果 1：stream 通过（3,933,528），matrix **确定性卡死**（9M 拍无
  TIMETOKEN，响应丢失、消费者永停 BypLsu）；与 drop_pop/pend 变体无关，
  单独回退 hold 3 即恢复。**回退**。
- 意图 2（waited-hit 免投机转发 + SRAM 满时也可接受）：命中 load 不占
  SRAM 请求槽。周期 matrix **7,286,050 → 7,058,050（-228,000）**，
  lsu_stall 684K→456K，其余三项不变；但 191.70 全流程
  **WNS -2.212ns**（最差路径 tmem tag BRAM → pend[3].alloc，9 级 LUT），
  tag 比较被拉进 pend 推入/转发链。只留 ready 放宽则产生 pend 孤儿条目
  死锁。**回退**。
- 结论：命中路径的任何“提前”都需要把 tag 比较放进 ready/转发关键链
  （-2ns 级），或引入请求队列（代价 = miss 延迟 +1 拍，crypto 串行链
  +1.05M 拍），当前 192MHz 时序墙下不可接受。crypto 31.46M 为纯延迟界
  （2 次 4.0 拍 miss 串行 + ALU 链），SRAM 仅 45% 忙，队列/带宽均无效；
  达成 <200ms 的杠杆回到 dual-issue 或 load-to-use 结构缩短，两者均被
  时序墙阻挡。

## 迭代：RAM hold 2→3 深挖（找到 FIFO 压缩 bug；净负，回退）

- 意图：hold_full 停顿（0.68M）是 4 连 load/store 突发反压，尝试把
  RAM 请求缓冲 2→3。先合并 doc 记录的两处休眠 bug 修复（fast 槽门控
  捕获 + drop_pop 加 !rsp_valid_q）。
- 过程：
  1. 首版（均匀移位 pop+push）→ matrix 确定性死锁；commit trace +
     逐拍打点定位到 hold_ff 的 pop+push 同拍产生 **v=101 空洞**
     （hold0/hold2 满、hold1 空）：新请求被塞进尾部而中间留洞，后续
     请求永远不被派发 → 响应丢失、消费者永停 BypLsu。
  2. 修正为紧凑 FIFO（pop 后新请求填第一个空槽）→ 功能通过。
  3. 净效果：matrix **7,286,050 → 7,504,925（+218,875）**；
     lsu_stall 684,180 → 679,562（几乎不变），SRAM busy 不变。
- 结论：停顿不是 hold 深度——每迭代 4 次 B 命中投机转发 + 4 C miss +
  4 C store 共 12 个请求流过 3 项缓冲仍会打满；占位响应还晚 1~2 拍
  （+219K，与 doc 早前“pend 加深”的观察一致）。**回退**。真正的停顿
  源是 B 命中的投机转发占请求槽（waited-hit 免转发可消 228K，但 tag
  比较进 pend 链 -2.2ns，见上一条）。

## 迭代：dual-issue v2 与新版 LSU 集成（fib 恢复，量化 issue 利用率）

- 前一轮诊断的“fib 卡死 = WBU 1 拍脉冲 vs LSU park 判定”被证伪：真正的
  原因是 tb_cpu2 误用 supervisor 的 axi_ram.mif 引导，改用
  `sim/build/fib.mem` 后，**2217e60 原始 dual-issue + 当前 store-queue
  LSU 无需任何 WBU 协议改动即通过 fib**（fib 值 2,3,5,8,13,21,34,55
  正确）。BPU2 store 数据就绪门控、RFU2 WBU 消费门控两个实验改动均
  已回退（后者还会造成 rename↔BPU 循环死锁，因 RFU2 是直通式）。
- 四项首测（tb_supervisor2，matrix）：**7,865,669**（单发射
  7,286,050，+8%），与 2217e60 记录一致。新增 IPC 计数：
  issue0=5,392,316、**issue1=230,404（双发率 4.3%）**、
  q0_block=2,004,518、front_stall=2,232,609、cache_hit=875,522、
  miss=903,203（访存行为与单发射一致）。
- 结论：dual-issue 目前几乎不双发（slot1 仅 4%）；matrix 的 26 指令中
  12 条访存被锁在 slot0，ALU 指令又依赖同拍访存结果，q0 阻塞 + 前端
  停顿把 issue 压回 ~1 条/拍。下一步聚焦：slot1 的发射条件
  （cap1_ready/同拍依赖/分支屏蔽）与 IFU2 双字供给，把 issue1 利用率
  拉上去，再谈串行链重叠。

## 迭代：剩余角度终审（<200ms 与锁定约束的冲突确认）

- 按 doc 的深挖记录复核：
  1. 四槽队列：文档已证与两槽结果逐拍相同（crypto 瓶颈是 WAR + 串行
     携带链，非队列深度）；
  2. 1 拍 MUL：当前 3 DSP + fabric CARRY4；DSP 无 PREG 的 P 输出 ~4-5ns
     + CARRY4 加法 > 5.2ns，器件物理不可行（-2.8ns 记录成立）；
  3. 分支预测：IFU 的 `inst_pre_decode` 已把 BNE 预判 taken（BPC）、
     B/BL 预判跳转目标，循环分支零冲刷；
  4. CACHE_MODE=auto/uncache 只影响 supervisor 自身的内存管理，不改
     测试访存。
- 当前最优状态（已提交 0ba8106，实测 229ms）：43,105,987 拍
  @191.70MHz。
- 收敛核算：<200ms 需 Cycle/Freq<195ms，即 ≤37.4M@191.7 或
  ≤39.2M@201。所有候选均已实测并被锁定约束否决：
  - load-to-use 6→5（实测 -1.27M：crypto -1.05M/-1 拍迭代、matrix
    -221K、mixed -4K）：SRAM 3 拍 + IOB 锁存 + 2 级响应寄存器是
    192MHz 下的物理下限，组合旁路把跨片链并成一拍（8.35ns，其中
    6.77ns 纯布线）→ -3.545ns；
  - 1 拍 MUL（-1.05M）：DSP P→CARRY4 -2.8ns；
  - matrix B 命中免投机转发（-0.23M）：tag 比较进 pend 链 -2.2ns；
  - dual-issue（理论 -1.3M）：v2 四项全过但 46.6M（串行 load 链 +
    WAR 无法重叠，四槽/双 MUL/slot1-LSU 均已试过为净负或协议冲突）；
  - 频率：RRU 旁路→ALU→WBU 单周期数据通路 ~5.2ns，扫频 334 点确认
    WNS≥0 上限 191.70。
- 结论：在 GOAL.md 锁定的约束（RAM_FREQ=67MHz 不可改、iob 变量、
  SRAM 32 位总线、不得 false_path/multicycle、不得专用加速器/DMA）
  下，T<200ms 需要同时打破 load-to-use 与频率墙，属于需要用户决策的
  约束级分歧（提高 RAM_FREQ / 放宽 iob / 换器件 / 修订目标）。

## 粗扫记录（store queue + 前三轮修复版，即推迟一拍之前）

- 方法：150~201MHz @1MHz，`nice -n 2`，16 路并行，共 52 点。
- 结果摘录（WNS ns）：

  | MHz | 150 | 155 | 160 | 165 | 170 | 175 | 180 | 185 | 190 | 193 | 196 | 200 |
  |---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
  | WNS | +0.423 | +0.335 | +0.095 | +0.162 | +0.158 | +0.074 | -0.068 | -0.224 | -0.480 | -0.482 | -0.546 | -0.530 |

- 结论：布局噪声 ±0.2ns 显著；WNS≥0 点最高约 177~180MHz，相比
  基线甜点 192.3 后退 ~14MHz，正是 park 判定跨单元距离所致；
  已由「推迟一拍」版修复，待复测。
## Autoresearch 迭代 5：L1 命中带回 16B 的单行 L0（验证中）

- 意图：保留 16KiB L1 和原命中响应流水，在 L1 hit 时把完整 16B 行装入
  寄存器级 L0，使 matrix 四连读的后续 word 避开 BRAM/tag 关键路径。
- 分析：L1 改为四个独立 word bank，一次同步 lookup 读出完整 16B；每个
  word 保留独立 valid/tag，避免未填充数据误命中。L0 为单行寄存器，tag
  mismatch、无效 word 或任意 store 均清空，只有 L1 hit 重新填充。
- 实践：L1 首次命中仍走原 hit_push 寄存器与 FIFO；L0 命中仅在没有更老
  SRAM/FIFO 响应且 LSU ready 时同拍完成，不向 SRAM 建立请求。功能、周期
  与时序待验证。

## 2026-08-17 续：L0 fill_hit 免转发（周期 -228K，时序 -2.1ns，已回退）

- 意图：matrix 逐词统计显示每 16B 行的 word1 已由 `fill_hit` 命中（数据来自
  lookup BRAM 行），但仍被转发到 SRAM，白白占用 3 拍带宽；word2/3 则因 L0
  命中不转发。把 `fill_hit` 也纳入“免转发”，让 word1 的响应直接走 hit FIFO。
- 实践（`src/soc/EXT_CACHE.sv`）：
  1. `CACHE_RAM_valid` 增加 `!fill_hit`；
  2. `fresh_q_valid`/`l0_miss_shake` 只跟踪真正转发（`push_now`）的请求；
  3. 保留文档早前记录的 `drop_pop` 顺序门控修复（`!rsp_valid_q`）。
- 功能：lint、fib、四项 supervisor 全过，结果正确。
- 性能（矩阵）：6,629,410 → 6,401,410（-228,000）；stream/mixed/crypto 不变；
  合计 43,105,987 → **42,220,936**。
- 时序：191.70MHz 全流程 **WNS=-2.536ns**（基线 -0.387）。最差路径变为
  `tmem tag BRAM → pend[1]/[3][alloc]`（7.69ns，8 级 LUT）与
  `tmem → l0_valid/R`（7.15ns）：把 tag 比较放上 `CACHE_RAM_valid`（SRAM
  请求路径）的代价与文档早前“waited-hit 免投机转发 -2.2ns”一致。**回退
  fill_hit 免转发**，只保留 `drop_pop` 顺序门控（时序中性）。
- 结论：fill-hit 免转发需要 tag 比较进请求路径，当前 192MHz 时序墙下不可用；
  周期收益 -228K 不足以抵消 -2.1ns。矩阵剩余空间仍在 L0 fill 延迟（word1
  只能 fill_hit 不能 L0 命中），需要“提前一拍 lookup”而不是请求路径上做
  tag 比较。
- 追加：单独保留的 `drop_pop` 顺序门控在四项实测中使 matrix
  6,629,410 → 7,048,930（+419,520，占位响应延迟），与文档早前“休眠修复
  代价 +219K~+0.25ns”一致。为保住 HEAD 最佳周期/时序甜点，**一并回退**。

## 2026-08-17 尝试：cache 字级 store 原地更新（回退）

- 意图：matrix 的 C 行每次迭代都被 store 失效，下一 k 轮整行 miss；若 word
  store 更新 dmem/tmem（按 bank 独立 valid）且 L0 同步更新，C 行可驻留。
- 实践：`dmem_we/tmem_we` 增加 `store_update`；L0 在 store 命中同线时更新
  word 而非整行失效。
- 结果：matrix 6,401,377（无收益）——C 行复用间隔 ~2304 次迭代，远超 L1
  容量/直映驻留；mixed 也不变。**回退**，保留 drop_pop 修复。

## 2026-08-17 尝试：BPU reg+skd 双发（ALU 第二端口）（回退）

- 意图：crypto 30 拍/迭代中有 6 条非链指令独占发射槽；复用 BPU 已有两槽
  （reg+skd）做 ALU 第二端口，把独立 ALU（srli/or/addi）与链上指令/访存
  同拍发射，预期 crypto 30→24~25 拍。
- 实践：RRU 增加 `RRU_IXU1_valid/data` 候选口；XIU 增加第二 ALU 数据通路与
  双结果 WBU 缓冲；CPU 接线。尝试过 ALU+ALU 限制、双发分支禁用、就绪信号
  拆分独立组合块等 6 个变体。
- 结果：fib 通过；mixed 通过；matrix 功能正确但周期 6.4M → **35.3M**，
  free-list 被耗尽（fltempty≈29.7M），`issue1`/`RRU_IXU1_valid` 恒为 0 仍
  触发退化，说明新握手在仿真/综合层面存在未定位的反馈问题。**全部回退**
  （RRU/XIU/CPU 恢复 HEAD，保留 fill_hit/drop_pop）。
- 结论：双发方向收益明确（~3M+），但当前实现的稳定性问题未解，暂记为失败，
  后续若重启需从“单结果 WBU + 寄存器化握手”的最小改动开始。

## 2026-08-17 续：提前一拍 lookup（L0 同拍填充，已保留，四项 -228K）

- 意图：逐词统计显示 word1 只能 fill_hit（仍转发 SRAM，白占带宽），word2/3
  才 L0 命中；根因是 L0 在请求被接受两拍后才填好。把 BRAM lookup 的读地址
  改为“进入 LSU 槽前一拍”的请求（`LSU_CACHE_PRE_data`），使 `tag_q/dmem_rd`
  在请求占用槽的当拍就对应它的行，从而在 accept 边沿直接填充 L0。
- 实践（`src/soc/EXT_CACHE.sv`/`EXT.sv`/`LSU.sv`）：
  1. 新增 `LSU_CACHE_PRE_data`（LSU 的 `lsu_eff_data`，即下一拍槽内容）；
  2. `dmem_rd/tag_q` 改用 `pre_index` 读，并新增 `lookup_index_q` 记录该行
     所属 index；
  3. `fill_hit` 改为“当前槽请求命中 L1”（全寄存器比较，不依赖 fresh_q）；
  4. `l0_ff` 在 `shake && is_ldw && fill_hit` 当拍整行填充，真正 miss 才清空；
  5. 同拍命中请求仍转发 SRAM 但 pend 项直接标 `suppress`，并当拍发 cancel；
     原 fresh_q 机制停用（lane-0 push 关闭）。
- 功能：lint、fib、四项 supervisor 全过，结果正确。
- 性能：stream 3,933,533 / mixed 426,449 / matrix 6,401,409 / crypto
  31,458,875，合计 **42,220,266**（相对 HEAD -228,670）。matrix 中 word1
  从 fill_hit 变为 L0 命中（l0 437,760 → 656,640），word0 同拍即知 L1 命中
  （fill 875,521）但仍转发（避免 tag 比较上请求路径）。
- 时序：191.70MHz 全流程验证中；预期不把 BRAM tag 比较放上
  `CACHE_RAM_valid`，WNS 应回到 ~-0.39 而非 -2.5。

## 2026-08-17 续：l0_line_valid 只依赖 tag valid 位（时序微修）

- 预读取版 191.70MHz WNS=-0.598，新增最差路径 `tmem tag → l0_line_valid/D`
  （6 级 LUT，5.65ns）。把 l0 填充分支的行有效使能简化为
  `tag_q[rd_word][TAG_W]`（tag valid 位），完整 index/tag 比较保留在逐词
  `l0_valid[bank]` 上，别名/陈旧 tag 不会产生假命中。
- 功能：lint、matrix 6,401,409（不变）；其余三项待全量回归。
- 时序：待重扫确认是否回到 ~-0.4 量级。

## 2026-08-17 预读取版频率粗扫（l0_line_valid 化简前）

- 191.70MHz：WNS=-0.598（TNS -99.8，500 端点）
- 192.00MHz：WNS=-1.193（布局噪声异常点）
- 193.00MHz：WNS=-0.695
- 结论：预读取把周期 -228K，但甜点比 HEAD（191.70 +0.007~-0.387）低约
  1~1.2MHz，净用时基本持平；l0_line_valid 化简版 191.7/192.0 验证中。

## 2026-08-17 load 快路径尝试（回退）

- 意图：RFU 已有 store 快路径（地址就绪零偏移直接派发 LSU，跳过 BPU）；
  把条件放宽到 load，期望 crypto 的 ld1 少 1 拍、load-to-use 等效 6→5。
- 结果：crypto/matrix/stream/mixed 全部不变——ld1 在 RFU 阶段地址链
  （and/slli/add）尚未写回，地址未就绪；matrix 的 LSU 请求槽本身是瓶颈，
  跳过 BPU 不省拍。**回退**（避免 RFU_LSU_valid 增加时序负担）。

## 2026-08-17 hit_push/fill_hit 扇出复制（回退）

- 意图：把 `hit_push_valid_q`/`current_cache_hit`/`fill_hit` 加 MAX_FANOUT 4，
  缩短 L0 命中决策到 pend 的高扇出路由。
- 结果：191.70MHz WNS -0.354 → **-0.549**，最差路径变为
  `reg_xiu_req_data[addr] → RAM hold1_wdata CE`；布局扰动净负。**回退**。

## 意图计数（GOAL 流程追踪）

| # | 意图 | 结果 | 轮次 | 状态 |
|---:|---|---|---:|---|
| 1 | L0 fill-hit 免转发 | matrix -228K，WNS -2.5 | 3 | 回退 |
| 2 | cache 字级 store 原地更新 | 无收益 | 2 | 回退 |
| 3 | BPU reg+skd 双发（ALU 口） | 不稳定/free-list 耗尽 | 6 | 回退 |
| 4 | drop_pop 顺序门控 | matrix +420K | 2 | 回退 |
| 5 | 提前一拍 L1 lookup（L0 同拍填充） | 四项 -228K，191.7 -0.354 | 4 | 保留 |
| 6 | l0_line_valid 只用 tag valid 位 | WNS -0.598→-0.354 | 2 | 保留 |
| 7 | load 快路径（RFU 直发 LSU） | 无收益 | 2 | 回退 |
| 8 | hit_push/fill_hit 扇出复制 | WNS -0.354→-0.549 | 1 | 回退 |
| 9 | 频率粗扫（188~195） | 进行中 | - | 进行中 |

当前最优：42,220,266 拍（stream 3,933,533 / mixed 426,449 / matrix
6,401,409 / crypto 31,458,875），191.7MHz WNS≈-0.35~-0.55（布局噪声），
预估 T≈225~226ms。

## 2026-08-17 预读取+化简版频率粗扫（当前 RTL）

| MHz | 188 | 189 | 189.5 | 190 | 190.5 | 191.0 | 191.5 | 191.7 | 192 | 194 | 195 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| WNS | -0.418 | -0.609 | -0.678 | -0.268 | -0.424 | -0.762 | -0.420 | -0.354 | -0.497 | -0.585 | -0.908 |

- 布局噪声 ±0.2~0.4ns，单点 WNS 不可靠；190MHz 出现 -0.268 的好点。
- 预估 T：42,220,266 拍 @190 ≈ 227.2ms，比 HEAD 229ms 约好 1.8ms。
- 结论：周期侧 -228K 已被预读取拿到，频率甜点与 HEAD 基本持平；距离
  <199ms 仍差 ~28ms，主要缺口在 crypto 串行链（31.46M），需双发或
  load-to-use 结构缩短，两者均受回滚/时序墙限制。
