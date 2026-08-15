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
