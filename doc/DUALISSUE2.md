# 双发射 v2 设计（重建）

> 目标：在保留单发射已验证的 rename/bypass/回滚语义的前提下，把每个
> 周期可发射的指令数提到 2，隐藏 crypto 两条串行 load 与 matrix 的
> 8 连读延迟。历史 CPU2 的失败模式：taken-branch 4 拍回滚、单 WBU 口、
> 保序气泡。本设计针对这三点重做。

## 周期预算

- crypto：循环携带链 ≈ 3（and/slli/add）+ 6（ld1）+ 5（t3 链）+
  6（ld2）+ 2（mul）+ 1（add a1）≈ 23 拍；双发射把 store/尾部控制
  重叠后预计 25~26M（现 31.46M）。
- matrix：8 连读双发射 + 4 store 流水后预计 ~20 拍/迭代 ≈ 4.4~5.3M
  （现 7.29M）。
- stream：addi/addi/bne 与 ld/st 重叠，预计 ~5 拍/迭代 ≈ 3.8M
  （现 4.72M）。
- 合计预计 ~35M 拍；@193MHz = 181~186ms。

## 关键结构决策

1. **发射窗**：BPU 保留两个槽（slot0 老、slot1 新）。同拍：
   - slot0 永远可发射（若就绪）；
   - slot1 仅在「不依赖 slot0 本拍结果」时发射（拍间旁路只给
     ALU→ALU 的背靠背，slot1 依赖 slot0 时下一拍发射）。
   - 分支（BJU）只允许 slot0；flush 只冲刷 slot0 之后的指令。
   - LSU 只进 slot0（保持单请求口与已验证的 cache 握手）。
2. **回滚**：不用 7 状态逐级撤销。rename 时把每个被覆盖的 RAT 项
   `(ard, old_prd)` 压入一个 16 深 undo FIFO，并在每次 BJU rename 时
   记下 FIFO 水位与 FLT head 快照（最多 2 个在途分支，2 组快照）。
   误预测时从快照水位往回弹出 undo FIFO（每拍 2 条）+ 恢复 FLT head，
   1~3 拍完成，而不是固定 4~7 拍。
3. **写回**：双 ALU 各带独立 WBU 口，PRF 用 2 写口（双口分布式 RAM，
   或按奇偶物理寄存器分两个 bank）。MUL/LSU 与 ALU0 共用优先级汇合，
   保持 LSU > MUL > ALU 的既有仲裁；ready 反压到对应 issue 端口。
4. **就绪判定**：沿用 RFU_state/WBU_state 奇偶对 + 写回广播旁路；
   slot1 对 slot0 的同拍结果用「下一拍补数据」的规则，避免组合环。
5. **一致性**：RFU 的 store 快路径与 LSU 单请求口保留单发射语义；
   两个槽的程序序由 BPU 的 reg/skd 保序（吸取 CPU2 教训 12/13：
   任何条目不得越过未发射的 slot0）。

## 分步落地

1. RAU2：RAT 3 读 2 写 + FLT 2 读 2 写 + undo FIFO + 分支快照；
   独立 tb 验证 rename/依赖/回滚。
2. RFU2/BPU2：双 PRF 读 + 双槽 + 双旁路；tb 验证就绪/保序/同拍传播。
3. CPU2 顶层：IFU2 + RRU2 + 2×XIU + 2×MUL + LSU（slot0）+ WBU2；
   fib 先通。
4. 四项 supervisor + commit/Konata 双口化；对比周期。
5. 时序扫描，WNS≥0 才合入 mid。

## 与历史 CPU2 的差异备忘

- 回滚：状态级撤销链 → undo FIFO + 快照（CPU2 教训 8）。
- WBU：单口 → 双口（教训：单口串行化）。
- 发射：BPU 四槽自由流动 → 严格两槽保序 + slot1 依赖规则（教训 2/12/13）。
- RAU 同拍传播：slot1 的 prs 读透 slot0 的分配（教训 4/9）。
