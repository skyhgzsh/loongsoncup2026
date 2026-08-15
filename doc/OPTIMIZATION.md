# 性能优化实验记录

> 2026-08-13。记录在 188.5MHz 基线之后进行的 RTL/floorplan 实验，
> 以便后续重构时复用结论、避免重复试错。

## 当前有效基线（已验证）

- LSU 两槽 XIU 请求队列：连续访存可提前入队，matrix 10.14M -> 9.69M。
- RAM 响应直通旁路：读响应在控制器输出当拍直接喂给等待中的 store，
  stream 5.51M -> 4.72M。
- RAM `rsp_free_q`：读完成对响应槽的依赖打一拍，188.5MHz WNS -0.185 -> -0.102。
- RAM IFU refill 请求边界打拍：req_* 的 CE 不再依赖 IFU 组合状态，
  188.5MHz WNS -0.102 -> -0.036（同轮最好布局）。

官方周期（konata-all，supervisor interval）：

| workload | cycles |
|---|---:|
| stream | 4,719,956 |
| mixed | 440,057 |
| matrix | 9,689,304 |
| crypto | 33,556,017 |
| 合计 | 48,405,334 |

@188.5MHz = 256.79ms（不含真实 UART 差异 5ms）。

## 已实验并回退的方案

1. 32 位 carry-select 加法器：WNS 全面恶化（188.9 -0.007 -> -0.436）。
   Artix-7 CARRY4 本身很快，16+16 拆分的额外 mux/面积/扇出超过收益。
2. 两级 EXU（E0 选数 + E1 计算）：CPI 上 matrix -2.3%，但 crypto +9.4%
   或 WNS -1.2~-1.8，净收益为负。
3. Pblock 压缩 IFU/RRU/XIU 或 RRU/MUL：均使 WNS 变差；设计仅占 2%
   资源但受 IOB 引脚布局约束，粗粒度分区会破坏 IOB 侧路径。
4. naive 128KB 直接映射写直通 cache：功能正确，matrix -1.2%、crypto -16.8%，
   总周期 48.4M -> 53.9M。
5. 带 MSHR 的 hit-under-miss cache：crypto -20%、matrix -7%，同样净负。
   crypto 是低局部性负载，单 SRAM 通道把 miss 串行化，cache 只有开销。
6. LSU WBU 响应 look-through（空时组合直通 RAM 响应）：crypto -6.2%、
   matrix -2.3%，总量降到 46.07M，但 188.5MHz WNS 降到 -2.6（新路径约
   7.9ns，全在 RAM rsp -> LSU -> RRU 的组合链上），频率会掉到 ~130MHz，
   净收益为负，已回退。

## 未解决的瓶颈

- 频率：最差路径在 `MUL/reg_s2.prd -> RRU 旁路/issue -> MUL s1_pp CE`
  与 RAM `req_be_n` CE 之间轮换，多为 80% 路由；188.5MHz WNS 跨布局
  在 -0.04 ~ -0.19 波动，尚未稳定非负。
- CPI：crypto（33.5M，占 69%）是负载延迟 + MUL 3 拍延迟链；matrix 是
  8 次串行 SRAM 读。单 SRAM 通道下 cache/队列都难以同时兼顾两者。

## 下一步候选（需架构级改动）

1. 双发射或乱序执行，隐藏 load/MUL 延迟（crypto 主要收益）。
2. 真正非阻塞 cache：多 MSHR + 写缓冲 + 读命中乱序返回。
3. MUL 延迟降到 2 拍（DSP 级联/PCIN），并处理由此带来的 bypass 时序。
4. 重新设计 SRAM 控制器状态机，避免响应状态参与请求 CE 组合链。

## 双发射流水线设计草案

目标：单周期最多发射两条已就绪指令，隐藏 crypto/matrix 的 load、MUL 延迟。

1. 前端：IFU 每拍送一条指令即可（双发射以 RFU 的 skid 缓冲吸收）；PCU 仍
   顺序预测。若两条中第二条是分支，仅允许端口 0 发射，端口 1 空转。
2. 重命名：RAT 3 读 2 写；FLT 2 读 2 写。两条指令按端口顺序分配 prd，
   第二条的 prs 必须能看到第一条的新 prd（同一拍重命名传播）。
3. 就绪判定：发射前检查两条指令的 Rs1/Rs2 是否与在途生产者冲突；一条
   依赖另一条时，只允许放在端口 0，端口 1 用“拍间旁路”在下一拍补数据。
4. 执行资源：2×ALU/BJU、2×MUL、1×LSU（LSU 只进端口 0）。端口分配：
   LSU→0；MUL→0/1；ALU/BJU→任意。分支只能端口 0，flush 只冲刷端口 0
   之后的指令。
5. WBU：4 路（ALU0/ALU1/MUL0/MUL1/LSU）按 LSU>MUL1>MUL0>ALU1>ALU0 汇合，
   或改为按 ROB 顺序提交的 WBU 选择器。
6. 旁路：ALU/MUL/LSU 写回全部进入统一 BPU 四选一，仍是寄存器级旁路；
   执行级只读寄存器直出，保证时序与单发射版本相同。
7. 回滚：沿用 RAU/RFU/BPU 的 reg+skd 撤销链，但每拍撤销两个条目；
   FLT 恢复按反向端口顺序写回。
8. 预期：crypto 的两条串行 load/MUL 链可部分重叠，矩阵的 8 连读可双发射，
   CPI 从当前约 1.3~1.4 接近 1；周期预计降到 36~40M，配合 188.5MHz
   可到 190~215ms 区间。

## 双发射 CPU 集成清单（未完成）

已完成的独立模块：IFU2/RAU2/RFU2/BPU2/RRU2，均已 lint 并通过
tb_rru2 的基础/依赖/端口用例。

待接入主 CPU：

1. 复制 CPU.sv 为 CPU2.sv，替换 `u_IFU/u_RRU/u_XIU/u_MUL` 为
   IFU2/RRU2 + XIU0/XIU1 + MUL0/MUL1，LSU 仅接端口 0；
2. 新增 tb_cpu2.sv（或 TST2 wrapper），先跑 fib/stream；
3. WBU 仲裁：LSU > MUL1 > MUL0 > ALU1 > ALU0，并把各 ready 反压到
   RRU2 对应的 FU 端口；
4. flush/回滚：分支从 XIU0 广播，RRU2 用 rback 按端口1→端口0 撤销，
   IFU2 同时重定向；
5. SIMU/Konata/commit 轨迹双端口化，保证四个 workload 检查器仍可读；
6. 通过四项测试后，用 konata-all 和时序扫描复测里程碑。

### CPU2 首启状态（2026-08-13）

- CPU2.sv 已建立并整树 lint 通过：IFU2→RRU2→双 XIU/双 MUL→共享 LSU。
- tb_cpu2.sv 可编译运行；IFU2 能发出指令，RFU2/BPU2 有有效条目，但
  fib 尚未写入 ExtRAM，说明发射/执行/写回链路某处停住。
- Verilator 层次引用探针结果不稳定，下一步需用 `--trace`/VCD 或给
  关键信号加 `/*verilator public*/`，按周期确认 IXU0_ready、
  WBU_ALU0_ready、operands_ready 与 flush_bcast。

### CPU2 首次正确执行（2026-08-13，同日后续）

`tb_cpu2` 现已跑完最小 fib，ExtRAM[0..7]=2,3,5,8,13,21,34,55，与
`tb_cpu` 的 CHECK_FIB 期望一致。过程中修复的双发射问题：

1. `CPU2.sv` 把 `.flush` 接在 `xiu0_out_valid`（“刚发射 BJU”）上，
   每个 BJU 都会清空 BPU；改为 `xiu0_out_valid && flush_valid`。
2. `BPU2` 四个槽不按程序序流动，port1 能越过未发射的上一对 port1；
   收紧 `in0/in1/out0/out1` gate，并让 `out1_valid` 使用与排水相同的
   保序条件，杜绝 XIU1 对同一条 reg1 反复发射。
3. `RAU2` 在 IFU 背压保持 valid 时每拍重复重命名；引入
   `accept0/accept1` 握手，只有下游真正接受的那一拍才写 RAT/FLT。
4. `RAU2` 的 FLT 双分配：port0 无目的（如 ST.W）而 port1 有目的时，
   `prd_1` 固定取 `FLT[head+1]`，但 head 只前进 1；改为
   `FLT[head + (|ard_0 ? 1 : 0)]`。
5. `RAU2` 的 port1 同拍重命名传播条件 `~|ard_0 && ars1_1==ard_0` 写反，
   修正为 `|ard_0 && ars1_1==ard_0`。
6. 乱序写回可把仍在途的 `old_wd` 提前放回 FLT；`RFU2` 增加 `rd_ready`
   奇偶校验并纳入 accept，`WBU_release_ok` 只在上一任生产者完成后
   才允许释放。
7. `WBU2` 固定优先级 ALU1>ALU0 会让 ALU0 饿死；改为两 ALU lane 轮转。

已添加 `sim/tb_cpu2_sup.sv`（无 commit/Konata 的 supervisor harness）。
stream 的 monitor 现已越过引导/BSS/串口初始化，进入 TESTR 的 UART 轮询
循环，但仍在 poll 循环处的 load 写回链死锁（约 16K 拍），尚未到可测量
周期阶段。

后续修复（均保留在 CPU2 相关模块）：

8. `BPU2` 增加四槽 raw 输出；`RRU2` 把单条 rback 改为“冲刷时快照
   reg0/reg1/skd0/skd1，按新→旧顺序四个周期撤销”，并整体 hold
   IFU/WBU，修复分支冲刷后年轻指令的 RFU_state/RAT 悬挂。
9. `RAU2` 同一 pair 写同一架构寄存器时，port1 的 `old_wd` 需要读透
   port0 刚分配的 prd；否则身份物理寄存器被重复释放、中间 prd 泄漏。
10. `WBU2` 原固定优先级会互相饿死：ALU0/ALU1 增加轮转，并改为按每个
    候选源 `old_wd` 的释放可接受性预选（`RFU2` 输出 5 位 `rel_ok`）。
11. `WBU2` 在所有候选都不可选时仍以陈旧 ALU0 数据驱动 `WBU_RRU_valid`，
    污染 BPU/FU 旁路；改为只有真正选中才 valid。

12. `BPU2` 的 out1/out1_valid 恢复 `!skd0_valid` 保序项，避免“A 阻塞时
    B0 停 skd0、B1 进 reg1”的拆分 pair 中 B1 越过 B0。
13. BJU 停在 `BPU reg0` 时彻底关闭 in0/in1，禁止任何年轻条目排在分支
    后面，确保冲刷快照只包含真正未发射的条目。

14. 进一步确认 UART 通路本身正常：welcome 的 38 个 TX 字节都被 harness
    收到，`rx_ready` 也能置位/清除，supervisor UART 脚本已成功注入。
    当前卡点前移到 shell 处理脚本字节的 READSERIAL/TESTR 循环——脚本已
    注入但 monitor 始终没有发出 TIMERSET，下一步查 READSERIAL 读回字节
    的数值/JIRL 链路，而不是 UART 传输本身。

15. 用 LSU/URT 响应探针确认：shell 实际上读到了全部 5 个正确脚本字节
    `47 08 20 00 1c`（`G` + UTEST_STREAM 地址），UART 数据路径正确。
    卡点进一步缩小到 shell 对第一个操作符字节的比较：`a0='G'` 与
    `SH_OP_G` 的 BEQ 没有走 `.OP_G`，shell 退回继续把后续地址字节当
    操作符读取；下一步抓 READSERIAL 返回的 `a0`、`sub.w` 结果和该 BEQ
    的比较输入。

16. 抓取 shell 比较链的 XIU 轨迹：`sub.w a0` 得到正确的 `0x47`，前三个
    BEQ 也都正确未跳转；但 `ori r12,0x47` 的执行条目里 `Rs1.rdata` 是
    `pc_ext(PC)`（即 `S1_PC` 语义）而不是 `r0`，导致 BEQ(`a0, r12`)
    比较失败。下一轮直接追该 ori 的 IFU→RAU/RFU 条目生成，确认是译码
    还是 BPU 槽位错位。

17. 根因：`RFU2` 读寄存器的 WBU 旁路缺少 `WBU_RRU_data.prd != 0`
    守卫，`prd=0` 的 BJU/JIRL 链接值会误旁路到 `r0` 源。补上后 shell
    正确进入 `.OP_G`。

### CPU2 首次通过 supervisor workload

- stream 通过：TIMERSET 12858，TIMETOKEN 10237584，
  interval **10,224,726**（单发射 4,719,967，慢 2.17x）。
- mixed 能跑完：interval 699,527（单发射 440,057，慢 1.59x），
  但结果 source[2] 不一致，仍有一类数据正确性 bug。
- 结论：当前双发射结构因 taken-branch 4 拍回滚、单 WBU 口和保序气泡，
  净性能明显劣于单发射。继续修补该架构的收益为负，应转回单发射的
  频率/访存优化，或推倒重做双发射的 issue/回滚结构。

### 单发射 WBU/MUL 实验（均回退）

1. 移除 RRU 的 WBU 寄存器级（objective 5.2）：四项 supervisor 周期完全
   不变（旁路本已隐藏该拍），但移除缓冲后需要 `!|old_wd` 例外才不死锁，
   且组合 WBU 增加时序风险，已回退。
2. MUL 3 拍改 2 拍（s2 组合求和直出）：matrix 9.689M->9.468M，
   crypto 33.556M->32.507M，总周期 48.405M->47.136M，但官方 flow
   WNS 从约 -0.04 恶化到 **-1.531ns**，净收益为负，已回退。
   MUL 若要降到 2 拍必须用 DSP48 级联/PCIN 把求和吸收进 DSP，不能只删
   一个寄存器。

   -1.531ns 的最差路径证据：`MUL_WBU_data[wdata][3]`（DSP48E1 P 输出）
   -> MUL 内 LUT/CARRY4 部分积求和 -> RRU WBU 组合 mux -> 寄存器，
   数据路径 6.619ns（logic 3.944 / route 2.675）。DSP 位于 DSP48_X0Y31、
   目的寄存器在 SLICE_X18Y81，跨列路由是主要成本。可再尝试的方向是：
   在 s1 预加 pp1+pp2（减少 s2 求和级数），或对 MUL->RRU 做最小
    floorplan，而不是纯删寄存器。

3. 2 拍 MUL 的“预求和”改进：先把 `pp1+pp2` 移入 s1，WNS -1.531 -> -0.414；
   再把 `pp0` 高位也预加进 s1，输出变成纯拼接，WNS 进一步到 -0.318，但
   最差路径转移到 MUL 内部 DSP(P)->CARRY4->s1_pp12。Vivado 自动给乘加链
   加了 DSP P 寄存器，实际仍是 3 拍且仍违例。要拿到真正的 2 拍，下一步
   必须显式例化 DSP48E1 并把 `PREG=0` 固定下来，让“三个乘法+求和”在
    s0->s1 一拍内完成。

4. 显式 DSP48E1（`AREG/BREG/PREG=0`）+ SIMU 行为级回退的 2 拍 MUL 已实现：
    MUL 路径不再是时序最差路径，官方 flow 两次实现 WNS 稳定为
    **-0.210ns**，最差路径转移为 XIU 内部 ALU 旁路进位链（XIU
    reg_WBU[7] -> RRU bypass -> ALU CARRY4 -> XIU reg_WBU[13]）。
    周期收益保持：matrix 9.468M、crypto 32.507M、总周期 47.136M。
    下一步修 ALU 旁路这条稳定路径（把 bypass 从 ALU 组合输入移出或缩短
    进位链），目标是 WNS>=0 后保留此 2 拍 MUL。

   DSP-MUL 版四项周期已完整复核：
   stream 4,719,967 / mixed 440,069 / matrix 9,468,132 /
   crypto 32,507,454，合计 47,135,622。

5. ALU 旁路尝试“RRU 影子寄存器”：把一个 ALU_WBU 副本放在 RRU 侧，
    旁路源从 XIU 寄存器改为影子。结果是功能/CPI 二选一的困境：
    影子必须滞后一拍才稳定（背靠背 ALU 退化为 2 拍 IPC），若消费当拍
    清除又会在 ready 与 valid 同拍时丢掉结果（fib 失败）。已回退，
    保留组合旁路。下一步应改为把 ALU 计算/输出寄存器本身挪进 RRU，或
    用非 carry-select 的方式缩短 7->13 位的进位旁路路径。

6. ALU 旁路尝试“XIU 本地解析”：RRU 对 BypAlu 直通、XIU 用自己的
    reg_WBU 本地旁路。CPU2 fib 通过，但单发射 fib 失败；把 RRU 恢复为
    原旁路后单发射又通过。结论：单发射 RRU 的 BypAlu 更新还参与
    BPU 捕获/状态语义，不能简单直通；本地旁路因此无法单独替换它。
    已回退 XIU/RRU 功能改动，保留 DSP-MUL。

7. “统一 WBU”实验：去掉 XIU 两级缓冲、ALU 结果直接进 RRU WBU，
    matrix 死锁（ALU issue 与 LSU/MUL 仲裁耦合），已回退。
8. “混合影子”实验：保留 XIU 缓冲，RRU 从 ALU issue 直接打本地影子供
    旁路读取。fib/matrix/crypto 均通过且周期不变，但官方 flow WNS 从
    -0.210 变为 -0.255：最差路径转移到 RRU 内部 BPU 捕获 mux
    （Rs2.prs 比较 -> Rs1.rdata 选择，路由 4.451ns）。已回退。
    结论：该 BPU 捕获比较网络本身是路由瓶颈；下一步应减少其扇出/比较
    宽度（如用 one-hot 或打拍比较），而不是继续换旁路源。

9. BPU 捕获两拍拆分实验：第一拍只存候选数据和 1 位比较，第二拍做宽
   数据 mux。fib 通过，但 matrix 再次死锁（blocked 条目的就绪被多延
   迟一拍破坏了握手链），已回退。

10. 按“把旁路移到 reg_BPU 之前、执行级寄存器直出 + 提前取 ALU 组合
    直出”改法：register-direct 输出让 crypto 从 33.556M 涨到 36.702M
    （+9.4%）。原因是 blocked reg/skd 中的依赖丢失了同拍组合旁路，
    单发射 1-IPC ALU 链必须保留执行级前的组合选择；已回退。

11. “只把 ALU 数据 mux 移到 XIU、RRU 保留 byp 匹配”的最小改法：当
    RRU 把 BypAlu 置为 Rdy 后，XIU 侧无法再知道该源来自 ALU 旁路
    （出处信息丢失），要么数据为 0 要么误覆盖普通源，fib 均失败。
    结论：要做数据路本地化，必须在 Rsrc_t 增加 sideband 源标签字段，
    并同步修改单/双发射所有流水结构；已回退。

12. 按 11 实施 sideband `src` 标签后仍失败：ALU 结果一旦被 XIU 的
    reg_WBU 消费，阻塞条目中保存的 0 数据无法恢复；数据必须在条目
    阻塞时物理复制进 BPU 寄存器，长路径本质无法通过本地 mux 消除。
    已回退所有 sideband 改动。

13. 重新评估 DSP-MUL 后，未约束版官方 flow 稳定 WNS=-0.070（远好于
    之前的 -0.210）。最差路径 `reg_BPU_IXU[Rs1][byp][1] ->
    XIU reg_WBU[wdata][21]`，路由 4.287ns。Pblock 远端/紧收 RRU+XIU
    均使 WNS 恶化（-3.997），`max_fanout` 也使 WNS 恶化（-0.443），
    均已撤销。4 行 I-cache 使 stream +16.6%、matrix +4.8%，已撤销。
    当前 DSP-MUL + 2 行 cache：47,135,622 cycles，WNS -0.070。

14. 尝试重排 byp_t 编码让关键选择位更短：破坏了 `byp_t'(Fu)` 的隐式
    映射（FuAlu=00 会映射成新的 BypRdy），fib 失败，已回退。

   最终决策：在 ALU 旁路路径修到 WNS>=0 之前，不保留 2 拍 MUL；
   `MUL.sv` 已恢复为原 3 拍版本，工作树回到单发射基线。所有 2 拍 MUL
   实现（组合求和 / 预求和 / DSP48E1）的周期与 WNS 数据均已记录，待
   下一步完成 ALU/RRU 握手重构后可原样复用。

## 2026-08-13 后续：保守 DSP-MUL + RAM 两槽队列

工作基线移到 `evolve` 分支顶端 `6ad6b0a`（RAM 提前读响应 + 单槽 hold）。
在它之上：

- `MUL.sv`：2 拍 DSP48E1，三个独立 `MULTIPLY`/`MULTIPLY-ACCUMULATE`，
  不使用 PCIN。修了三个硬件配置错误：OPMODE 纯乘法为 `0000101`、
  `ACASCREG/BCASCREG=0`、以及 B 口 18 位补码导致的低 18 位乘法符号
  错误（B 只放低 17 位，C 口补 `src1<<17`）。
- `RAM.sv`：hold 从 1 槽扩到 2 槽，并把 hold 写数据在捕获时预移位，
  去掉 `RAM_out_valid` 的 `!rst` 门控；matrix 9,237,700 -> 8,786,110。
- `LSU.sv`：去掉 IFU/WBU 响应 ready 上的 `!rst` 组合门控。

四项周期：

| workload | cycles |
|---|---:|
| stream | 4,719,931 |
| mixed | 427,742 |
| matrix | 8,786,110 |
| crypto | 30,410,262 |
| 合计 | 44,344,045 |

178MHz 实现两次 WNS 均为 +0.072，总时间 249.1ms + 5ms ≈ 254.1ms。
最差路径仍以 `RRU.reg_BPU_IXU[Rs1][byp] -> XIU ALU CARRY4 ->`
`XIU.reg_WBU` 为主，路由约占 75%。

## 2026-08-14 第二轮：结构路径裁剪 + IPC 审计

### 本轮落地且保留的 RTL/XDC 修改

1. XIU WBU 两级缓冲的 skid 捕获改 CE 直通：`skd_WBU_data` 直接取
   `wbu_new_data`，去掉回环 mux；`reg` 的 drain mux 保留（单一数据口，
   指针式双寄存器实测反而把 read-mux 放到旁路数据输入上，更差，已回退）。
2. RRU WBU skid 同样 CE 直通。
3. MUL 恢复 b204b92 的显式 3×DSP48E1 并行乘法：低 32 位分解为
   `aL*bL + ((aL*bH + aH*bL)<<18)`，三个 DSP 无 PCOUT/PCIN 级联，最终和
   存进 `s1_pp12` 寄存器。较行为级 32×32 推断（4 DSP 级联，PCOUT->PCIN
   固定 4.8ns 逻辑延迟）MUL 不再出现在最差路径。
4. LSU store fast-path 注册化：`reg_fast_valid/reg_fast_data` 把
   `RFU_LSU_valid` 的 fanout 从 ~94 降为 1，LSU 合并 mux 的 select 变成
   寄存器；`LSU_XIU_ready` 加 `!reg_fast_valid` 保序。
5. `store_fast` 直接判 `(rs1_valid || rs1_bypass)`，`RFU_owner[prs1]`
   的 distributed-RAM 读退出 fast-path 关键链。
6. `RRU_IXU_data` 的两个 rdata 字段拆到 `(* max_fanout = 12 *)` 独立线
   网，让工具复制 Fu 旁路 mux 驱动，避免单棵高扇出路由树。
7. XDC 给 BPU 旁路选择位 `reg_BPU_IXU[Rs{1,2}][byp][{0,1}]/Q` 设
   `MAX_FANOUT 12`。注意：XDC 不支持 `foreach`，且 `get_nets` 没有
   `-quiet`（否则约束静默失效）。
8. RAM 控制器 IFU refill 请求注册化（`reg_ifu_valid`）：指令缓存填充状态
   不再组合直通 SRAM 仲裁，`req_*` 建立路径只跨一段 IFU->控制器寄存器。

### 四项 workload 周期（supervisor interval，SIMU=1 @190MHz）

| workload | cycles | 指令数 (emu) | CPI  | IPC |
|---|---:|---:|---:|---:|
| stream  | 4,719,944 | 3,933,284 | 1.200 | 0.833 |
| mixed   |   415,473 |   308,312 | 1.348 | 0.742 |
| matrix  | 8,141,004 | 5,623,750 | 1.448 | 0.691 |
| crypto  |29,361,701 |23,069,804 | 1.273 | 0.786 |
| 合计    |42,638,122 |32,935,150 | 1.295 | 0.772 |

指令构成（emu perf 计数器）：

- stream：ALU 40.0%、load/store 各 20.0%、分支 20.0% —— 访存吞吐与
  分支刷新共同限制，CPI 1.20。
- mixed：ALU 65.1%、store 13.3%、branch 13.3%、load 8.0%。
- matrix：load 31.6%、ALU 28.5%、store 15.7%、mul 15.7%、branch 8.4% ——
  MUL 依赖链 + load 延迟，CPI 1.45（四项最差）。
- crypto：ALU 68.2%、store 11.4%、load 9.1%、branch 6.8%、mul 4.5% ——
  Keccak/Blake 的 XOR-rotate 长链挂在 MUL/load 结果上，CPI 1.27。

单发射 IPC 上限 1.0，理论最少 32.94M 拍；当前多出 9.70M 拍停滞
（stream +0.79M、mixed +0.11M、matrix +2.52M、crypto +6.29M）。
估算用时 = cycles / freq（不含真实 UART ~5ms）：

| freq MHz | 179.5 | 182.4 | 185.0 | 188.5 | 190.0 | 196.0 |
|---|---:|---:|---:|---:|---:|---:|
| ms | 237.5 | 233.7 | 230.5 | 226.2 | 224.4 | 217.6 |

结论：42.64M 拍下，179.5MHz 估计用时 237.5ms 已 < 240ms；含 UART 修正后
仍需要 ≥182.4MHz 才稳妥。

### 时序状态

最差路径族（同 RTL 下 WNS 在 -0.01~-0.15 之间随布局抖动）：

1. BPU 旁路选择 -> 移位器 -> WBU 缓冲：已由 7/8 的旁路复制 + skd CE
   直通压缩，188.5MHz 下退出前十。
2. LSU `reg_wbu_data` -> RRU 旁路 -> ALU 进位链 -> XIU WBU：load 结果
   背靠背被加法消费，7 级 CARRY4 进位链 + LSU->RRU 高扇出数据网。
3. IFU 填充状态 -> RAM 控制器 `req_be_n`：已由第 8 条注册化切断。
4. LSU 槽 `Rs2.byp` -> BSE/EXT/URT ready 门控 -> `req_be_n`：槽寄存器
   靠近核心、IOB 寄存器靠近引脚，跨片路由 ~3.7ns。

粗粒度 pblock（RRU/XIU/MUL 紧区）会拉远 IFU 与 RAM 控制器的 refill 路径，
净收益为负，已回退；`DSP48E1_X...` 在 7 系上的正确 site 名是 `DSP48_X...`。

补充实测（第 8 条 + XDC 复制之后）：

| freq MHz | 179.5 | 180.5 | 182.4 | 185.0 | 188.5 |
|---|---:|---:|---:|---:|---:|
| WNS ns  | +0.043 | +0.162 | +0.017* | -0.084 | -0.244 |
| 估计 ms | 237.5 | 236.2 | 233.7 | 230.5 | 226.2 |

`*` 182.4 需要额外把同步复位 `rst_reg` 复制（`MAX_FANOUT 64`），否则其
772 负载的高扇出树把 LSU 请求槽 valid 路径压到 -0.156。复制复位后
179.5 与 182.4 均为正，185/188.5 转为 RAM 控制器 hold/req 的跨片路由
（req_* 是 `iob=true` 且 BaseRAM 引脚分属 bank13/14，控制器逻辑被拆在
左右两个 bank 之间，属板级引脚布局决定的瓶颈，不宜动 IOB 时序）。

提交配置：clk_boost 182.4MHz，42.64M 拍 → 233.7ms（含真实 UART 修正
约 +5ms 仍 <240ms）。

## 2026-08-14 第三轮：MUL 硬件修复与 230ms 冲刺

### 硬件乘法器修复（9b70334）

手写 DSP48E1（b204b92）在仿真里正确、在 FPGA 上算错：实测 matrix 第一个
结果字 `0x42 vs 0xa7`、crypto `0x9d vs 0x51`，而 stream/mixed（`perf_mul=0`）
全过。根因是仿真走 `SIMU` 行为级回退、硬件走手写 OPMODE/PREG，两者不等价。
改为行为级「低 18 × 高 14」分解：

```systemverilog
pp0 = src1[17:0] * src2[17:0];        // 18x18, B 口用满
pp1 = src1[13:0] * src2[31:18];       // 14x14
pp2 = src1[31:18] * src2[13:0];       // 14x14
prod = { pp0[31:18] + pp1[13:0] + pp2[13:0], pp0[17:0] };  // 低32位
```

仿真与硬件同源，Vivado 推断 3 个并行 DSP48E1（无 PCOUT/PCIN 级联）。
注意：最后的 14 位加法要加 `(* use_dsp = "no" *)`，否则工具会把一个 DSP 的
P 输出接到另一个的 C 输入，P->C->P 链变成最差路径（-0.103 -> 修复后 MUL
退出前十）。四个 supervisor + mulselftest 全过、周期不变；180.5MHz 实测
**240ms** 且 matrix/crypto 结果正确；再加 `ing_RAM_shake` 的 MAX_FANOUT
复制后，184.7MHz 时序为正（WNS +0.007）且实测 **235ms**，作为当前上板
配置。

### crypto 主循环 IPC 分析

`UTEST_CRYPTONIGHT` 的 `crn_hext` 循环体 20 条指令/迭代 × 1M 迭代：
`and/slli/add -> ld -> (srli/slli/xor/and/xor) -> slli/st -> add/ld -> mul ->
addi/add/st/xor -> bne`。循环携带链是 `a1 -> addr1 -> ld1 -> t3 -> addr2 ->
ld2 -> mul -> a1`，其中两次 load 串行（第二次地址依赖第一次数据），mul 2 拍，
理论链长约 18 拍，实测 29.4 拍/迭代；多余 ~9 拍来自单发射顺序执行的
load 延迟等待。BNE 在 IFU 里已预测 taken（`NPC=BPC`），不产生冲刷；
I-cache 为 2×32 字，循环体 20 字在一条 line 内，也没有中途 refill。
结论：crypto 的 IPC 瓶颈是 load 延迟链 + 单发射，纯 IPC 手段（双发射/OoO）
历史上净收益为负；230ms 主要走频率路线。

### 尝试后回退：LSU 响应缓冲移除

曾实验去掉 LSU 的 WBU 响应缓冲（响应组合直通 RRU、`BypLsu` 读 RRU 本地
影子）：stream -16.7%、总量 -1.82%（42.64M → 41.86M 拍），但响应组合
跨 IOB→RRU 及控制器 ready 链让 185+ 时序系统性恶化 ~0.3ns，控制类信号
又不能移出 IOB（外部 SRAM 时序），净收益未闭环，已全部回退，保留 184.7
配置为当前基线。后续 230ms 冲刺可在此基础上重新评估该 IPC 收益与时序
代价。

### 第四轮：store 数据 comb 捕获 + 响应移位 FIFO（230ms 达成）

1. **store 数据 comb 捕获**：LSU 单槽严格按序，store 停在槽里等待时不会
   有第二个在途请求，所以「下一个组合响应」一定是该 store 的 load 生产者。
   在 loopback 分支里直接捕获 `wbu_in_*`（SRAM 末拍的组合响应），比响应
   缓冲早一拍——stream 4,719,944 → 3,933,513（-16.7%），总量 42,638,122 →
   41,851,691（-1.84%），crypto/matrix/mixed 不变。

2. **响应移位寄存器 FIFO（4 项）**：`req_end` 不再依赖响应是否被接受
   （SRAM 周期恒定 RAM_CYC 拍），load 响应 push 进 FIFO、从第 0 项寄存器
   直出（展示路径无 mux）。这把 `rsp_state`（fo~64）从 `req_be_n` 关键链
   上彻底移除，控制器墙被打破。

3. **域译码 one-hot `dont_touch`**：is_base/ext/uart 在槽附近算一次，
   控制器只消费 1 位，`addr[24:22]` 不再进各控制器的门控。

结果（WNS，同 RTL 各频点）：

| freq MHz | 186.0 | 187.0 | 188.0 | 189.0 | 190.0 |
|---|---:|---:|---:|---:|---:|
| WNS ns | +0.058 | +0.051 | +0.106 | +0.043 | +0.007 |

41,851,691 拍：188.0MHz = 222.6ms、190.0MHz = 220.3ms，均 ≤225ms 且
WNS ≥ 0。提交配置 clk_boost 188.0MHz；四项 workload + fib 全过、周期
42.64M → 41.85M。

### matrix 流水线分析

`UTEST_MATRIX` 的 loop3 每轮 8 次 load（B 行 4 + C 行 4）+ 4 mul + 4 add +
4 store + 5 控制，且 A/B/C 全在 EXT（0x1c400000 起）→ 12 次访存全部打到
同一块 SRAM。3 拍/次 ⇒ 理论 36 拍/轮，实测 ~37 拍/轮（matrix 8.14M 拍 ≈
221K 轮 loop3），即 matrix 已贴在单 SRAM 通道的吞吐极限；乘法（2 拍链）和
load 延迟都被这堵墙盖住，纯流水线/组合优化无收益。出路只有双 LSU
（BSE/EXT 并行，需大改）或缓存（历史 net-negative），暂不动。

### 190–200 扫描与 IOB 约束

`req_be_n` 上的 `dont_touch` 会把该寄存器从 OLOGIC 挤到 fabric（Shape
Builder 18-132 告警），属于非法收益，已移除。合法配置下 190MHz 前后最差
路径回到 `op[2] -> we_n/be_n 门控 -> IOB`；下一步把 be_n 译码前移到请求槽
（`XIU_LSU_t` 增加 4-bit `be_n` 字段），控制器只做 3 选 1。

## 2026-08-15：ExtRAM cache 排队命中与 SRAM 提前终止

基线为 `7e4d156`（周期 40,770,625：stream 3,932,289 / matrix 7,063,618 /
mixed 414,345 / crypto 29,360,373）。复现 WNS：191.5 MHz **+0.002**、
199.0 MHz **-0.212**、200.0 MHz **-0.214**。199 的最差路径是
`XIU reg_WBU_data[wdata][3] -> RRU BPU 操作数捕获 -> 4 级移位器 ->
XIU skd_WBU_data[wdata][23]`，逻辑仅 0.904ns、绕线 3.990ns，属移位器
旁路链而非 cache。

### 实测与结论

- cache 扩容 4K→8K→16K：matrix 命中数和周期完全不变；4K 容量未饱和。
- crypto 的结构性 0% 命中：每次 ldw 后紧跟同地址 stw（写穿失效），
  且 512K 字随机域远大于可用 BRAM，直映 cache 无法帮助。
- **组合 tag→ready**（waited hit 直接进 `CACHE_LSU_ready`）：matrix
  7,063,618→6,844,738，但 191.5 的 WNS 直接崩到约 **-2.0**（BRAM tag
  比较穿过 cache→LSU→XIU→RRU），不可接受。
- **寄存器化 waited-hit**：把 tag 比较只在本地打一拍再参与 ready，
  功能上拿到同样 6,616,738，但它的收益依赖 RAM hold 被压满；一旦去掉
  hold 派发前取消，该分支几乎没有触发。
- **hold 派发前取消**（在 `hold_pop/ing_is_hold` 加地址比较）：配合
  abort 可达 matrix 6,616,738，但把 20 位比较放进了 `req_be_n`/hold 派发
  门控链，post-place WNS 约 -0.55~-0.81，回退。
- **lookahead hold**（RAM busy 时新 load 留一拍查 tag）：SRAM 读再省
  218,880，但单槽被占一拍，matrix 反而 +656,640，回退。

### 最终保留的修改

1. cache 索引/标签位域参数化（`LOW_W/TAG_W`），便于后续换容量。
2. cache 在 `cancel_q/cancel_addr_q` 之外新增延迟一拍的
   `cancel2_q/cancel2_addr_q`，经 LSU/EXT 透传给 RAM。
3. RAM 对已上 SRAM 的投机读做**提前终止**：`cancel` 或 `cancel2` 匹配
   当前 `req_addr` 且在早期 beat 时，同拍释放控制器并把一个 `canceled`
   占位响应按原顺序推进响应 FIFO，保证 pend/响应序对齐。

结果：matrix 7,063,618 → **6,835,618（-228,000，-3.2%）**，总量
40,770,625 → 40,542,625；stream/mixed/crypto/fib 不变且全过。实测
post-physopt WNS：191.5 **+0.046**、199 **0.000**（与基线同频点基本
一致，绕线后以最终 timing_summary 为准）。

### 时序扫频与高扇出复制

提前终止让布局噪声增大：190.00–195.00 按 0.05MHz 各跑一次，只有
190.00 为正（+0.079），191.5 单次 -0.184、199 -0.272。191.5 最差路径
回到 RRU `RFU_state` 分布式 RAM 的 WE 链（`prd` 与 `rfu_lsu_valid` 两条
1ns 级高扇出网），与 cache 逻辑无直接耦合。

对 `rau_prd/rau_prs1/rau_prs2`（max_fanout=4）、`rfu_lsu_valid`
（max_fanout=2）、LSU `reg_xiu_req_accept`（max_fanout=8）做复制后：
同 RTL 不同次布局 191.5 为 **-0.034** 或 **-0.214**、192 为 **-0.199~
-0.241**、194 为 **-0.313**；post-physopt 在 0 附近抖动。说明该点设计
已贴住工具布局噪声边界，必须用多点扫描挑选闭合实例；功能与周期不受
这些属性影响。

最终保留组合收敛为 **cancel2 提前终止 + RRU 两条高扇出复制**（回退了
移位器 3 级化和 LSU CE 复制）。该组合单次复现 191.5 **-0.034**、
192 **-0.241**、194 **-0.313**；距 210ms 所需的约 198MHz 仍差约
0.25ns，且 crypto 29.36M 周期无法靠直映 cache 优化。后续方向是继续修
RRU RFU_state/LSU 请求 CE 这两条关键路径，或对 crypto 做独立的访存/
发射优化。

## 2026-08-15 晚：LSU WBU look-through 第二版（回退）

在 `42c149e`（40,542,625 拍）上重试「WBU 缓冲空且 RRU 接受时，把当前
组合响应直接直通 RRU」：

```systemverilog
wbu_look_through =
    wbu_in_valid && !reg_wbu_valid && !skd_wbu_valid && WBU_LSU_ready;
LSU_WBU_valid = reg_wbu_valid || wbu_look_through;
LSU_WBU_data  = reg_wbu_valid ? reg_wbu_data : wbu_in_data;
```

周期收益与第一版同构、且精确等于 crypto 的 load 数：

| workload | 42c149e | look-through | delta |
|---|---:|---:|---:|
| stream | 3,932,289 | 3,932,289 | 0 |
| matrix | 6,835,618 | 6,625,858 | -209,760 |
| mixed | 414,345 | 406,152 | -8,193 |
| crypto | 29,360,373 | 27,263,222 | **-2,097,151** |
| 合计 | 40,542,625 | **38,227,521** | -2,315,104 |

38,227,521 拍若 190MHz 闭合约 206.2ms、187MHz 约 209.4ms，均可进
210ms。但时序再次爆炸，最终 `timing_summary.rpt` 的 WNS：

| freq MHz | 185 | 190 | 191.5 | 199 |
|---|---:|---:|---:|---:|
| WNS ns | -1.807 | -2.423 | -1.959 | -2.330 |

190 最差路径：`BSE f_rdata[0][7] -> … -> XIU reg_WBU[wdata][30]`，
数据路径 7.351ns（logic 2.352 + route 4.999）、14 级逻辑，需求
5.263ns。响应组合链一旦越过 LSU 缓冲直达 RRU 操作数捕获，BSE 数据腿
也被拉进关键路径。已回退；工作树回到 `42c149e`。

两个供未来复用的实现细节：

1. naive 直通会把同一条响应既组合直通、又在同拍锁进 `reg_wbu`，下一
   拍重复写回一次（同 prd 同 data 幂等，但白占一拍 WBU 且语义可疑）；
   干净的实现必须在 look-through 当拍跳过 reg 捕获，并只给「无更高
   优先级响应并存」的 EXT miss 开放专用 fast-wire。
2. 即使只保留 EXT miss 一条 fast-wire，也必须处理 ext_mem 与 bse 响应
   同拍到达时的仲裁：ext_mem 在 LSU 合并处没有反压 ready（RAM 侧已按
   cache 请求侧 ready 消费），naive 优先级 mux 会静默丢响应。

## 2026-08-15 战役终盘：全部实验裁决总账

按最终裁决把两个分支上尝试过的优化归类如下；数字均为当时实测。

### A. 有效并保留

1. RAM 读响应提前一拍组合直出：49.64M→46.75M 拍；188.5MHz WNS 变
   -0.041，降频 182MHz 后 +0.024，净为正。
2. RAM 两槽请求队列（hold0+hold1，写死双槽）：matrix 10.14M→9.69M→
   8.78M。
3. store rs2 原始响应直捕（raw load→store rs2 bypass）：stream
   4.72M→3.93M（-16.7%，IPC=1.0），总量 -1.8%，落在关键路径之外。
4. 4 项响应移位 FIFO：req_end 与响应接受解耦，打破 req_be_n 墙。
5. 域译码 one-hot + dont_touch；XIU/RRU WBU skid CE 直通捕获。
6. MUL 行为级 18×14 三并行 DSP + 末级加法 use_dsp="no"：修复上板算错，
   MUL 退出最差路径。
7. LSU store fast-path 注册化、store_fast 就绪直读 rs1_valid/bypass、
   RRU_IXU_data max_fanout=12 复制、XDC MAX_FANOUT 12 on BPU byp
   select、RAM IFU refill 注册化。
8. issue-valid 链重构（数据寄存器常开，late issue 只门控 valid 位）：
   周期不变，WNS -0.279→-0.246。
9. 16 KiB sector cache（IDX_W=10）：matrix -9.5%；后由 4 KiB word cache
   取代（matrix -8.7% 且时序略好）。
10. 响应 FIFO 两槽 + registered rst_done + EXT IFU tie-off：周期中性，
    WNS +0.073→+0.141。
11. core pblock SLICE_X0Y55:SLICE_X45Y150：稳定 +0.03~0.10ns。
12. BJU OpSub 重编码（Beq=011/Lnk=101/Jrl=111）：加法结果选择 16:1→
    8:1，周期中性。
13. EXT_CACHE 投机派发 + cancel/cancel2 SRAM 提前终止（当前 HEAD）：
    matrix 7,063,618→6,835,618（-3.2%），总量 40,542,625，时序与基线
    同频点基本一致。
14. RRU 高扇出复制（rau_prd/prs1/prs2=4、rfu_lsu_valid=2）：功能周期
    不变，布局噪声中最好单次 191.5MHz -0.034。

### B. 周期有效但时序爆炸（回退）

1. LSU WBU look-through 第一版：总量 46.07M，188.5MHz WNS -2.6。
2. LSU WBU look-through 第二版：总量 38,227,521，185/190/191.5/199
   WNS -1.807/-2.423/-1.959/-2.330。
3. MUL 3→2 组合求和：47.136M 拍，WNS -1.531；预求和 -0.318；显式
   DSP48E1 PREG=0 -0.210，均未闭合。
4. 组合 tag→ready：matrix -3.1%，WNS ≈ -2.0。
5. raw load→RRU 全消费者旁路：crypto -3.3%，WNS -1.705。
6. MUL s2 消除：总量 41.73M（185.5MHz 即 230ms），WNS -1.43~-1.92。
7. BPU 级删除（RFU→XIU 组合旁路）：周期 -0.1%，WNS +0.073→-1.285。
8. RRU WBU 寄存器删除：WNS -0.430。
9. LSU 响应缓冲移除 + RRU 本地影子：总量 -1.82%，185MHz+ 恶化 ~0.3ns。
10. hold 派发前取消（20 位地址比较进派发门控）：matrix 6,616,738，
    WNS -0.55~-0.81。
11. LSU 1-entry store buffer：stream -8.3%，WNS +0.073→-0.599。
12. 每域独立 LSU 槽：stream IPC 1.0，WNS -0.341~-0.865。
13. 多入口 LSU 请求队列（旧版）：matrix -1.36M，WNS 越界；后由 RAM
    两槽 hold 等价达成。
14. 1 MiB BRAM cache 全家族（bit-plane/4-way/8-way + INITING +
    posted-write 队列，9+ 次迭代）：周期最优 -4.73%（43,247,679），
    WNS 从 -6.2 修到 -1.04；280 个 BRAM36 扰动所有基线路径，等效
    <153MHz，低于 ~177MHz 盈亏点。
15. 组合命中 abort：matrix 8,019,954→7,447,110 实为坏读伪影，修好后
    回到基线，方向关闭。
16. younger-first issue：总量 -0.01%，WNS -2.47（1246 违例端点）。

### C. 周期有效但上板失败（回退）

1. 两拍 fused MUL（b204b92）：sim 全过、189MHz WNS +0.057、crypto
   30,408,946；真板 MATRIX/CRYPTONIGHT 均 WaitDone 超时挂死，回退到
   三拍 MUL（7478df9 实测 248ms）。
2. 行为级推断 2 拍 MUL（c8b5e02）：板上低 32 位算错。
3. 手写 DSP48E1 OPMODE/PREG：仿真对、板上错（SIMU 行为级回退与硬件
   不等价），由 18×14 行为级三 DSP 取代。

### D. 性能倒退（回退）

1. naive 128KB 直映写通 cache：crypto -16.8%，总量 +11%（48.4M→53.9M）。
2. MSHR hit-under-miss cache：crypto -20%、matrix -7%，净负。
3. 两级 EXU：crypto +9.4% 或 WNS -1.2~-1.8。
4. BPU register-direct / 提前取 ALU 组合直出：crypto 33.56M→36.70M
   （+9.4%）。
5. 4 行 I-cache：stream +16.6%、matrix +4.8%。
6. lookahead hold：matrix +656,640。
7. 16-entry word cache：matrix +20.1%、mixed +5.8%、crypto +6.7%。
8. 256 KiB cache：crypto +2.5%、总量 +0.3%；64 KiB IDX_W=12 因命中队列
   撞 MUL/ADD/store 链而 matrix +180K。
9. 1 MiB RESOLVE_AGE=1：总量 +2.2%。
10. CPU2 双发射整机：stream 慢 2.17×、mixed 慢 1.59×。
11. restricted dual-issue（BPU skid 作第二 ALU 通道）：1,048,576 次
    双发射但周期完全不变，零收益。
12. 简化 1 MiB cache（统一 FIFO 单拍 staging）：总量 +1.36%；store 直发
    版 -1.43% 但 WNS -1.623，净负。

### E. 功能错误/死锁（回退）

1. ALU 旁路影子寄存器：背靠背 ALU 退化或 ready/valid 同拍丢结果。
2. ALU 旁路 XIU 本地解析：CPU2 过、单发射 fib 失败（BypAlu 参与 BPU
   捕获语义）。
3. 统一 WBU（删 XIU 两级缓冲）：matrix 死锁。
4. BPU 捕获两拍拆分：fib 过、matrix 死锁。
5. ALU 数据 mux 移到 XIU / sideband src 标签 / byp_t 重编码：均 fib
   失败（出处信息丢失或隐式映射破坏）。
6. EXT-only slot + BSE/URT 组合直通：stream 死锁。
7. 16-entry direct-mapped cache：matrix C[2] 结果损坏。
8. carry-select SLT「差符号」版：正-负场景算错，改溢出安全恒等式才
   修好（整体仍因时序回退）。
9. 1 MiB cache 早期两版：rd_line 每拍重算假命中、tag 未覆盖整字
   aliasing（已修，方向整体仍不可行）。

### F. 时序中性/无净收益（回退）

1. 32 位 carry-select 加法器：WNS -0.007→-0.436（另一记录 +0.073→
   -0.234）。
2. 各种 pblock（压缩/扩大/含 IFU/紧区）、LOC、keep_hierarchy、早期
   MAX_FANOUT：均更差，只保留最终 core pblock。
3. dont_touch on req_be_n：把寄存器挤出 OLOGIC，非法收益，移除。
4. 移除 RAM 请求寄存器 iob="true"：pre-route +0.030、routed -0.333，
   且改板级引脚时序。
5. 移位器 3 级化 + LSU CE 复制、LSU 响应指针式双寄存器、RAU skid
   删除：无净收益或更差。
6. BJU link 并入 ALU 结果选择、BJU OpSub wildcard `?`：周期中性，
   随后回退。
7. Parallel head/live raw match、ExtRAM-only raw bus、per-FU issue
   split：均比合并 bus 更差（-0.33~-0.39 vs -0.14~-0.20）。
8. cache 4K→8K→16K 扩容：matrix 命中数和周期完全不变（4K 未饱和）。

### 总结规律

单发射 + 单 SRAM 通道下，凡是要省 crypto 的 load-to-use 一拍
（look-through、raw bypass、s2 消除、2 拍 MUL），都要求把组合旁路放进
BPU/RRU 操作数链，而该链本就贴着时序墙，普遍换回 1.2~2.6ns 恶化；
凡是要省 stream/matrix 访存拍，都要加 store buffer/cache 逻辑，扰动
本已贴墙的布局。唯一稳拿住的组合是：store rs2 直捕（stream IPC 1.0，
在关键路径外）+ 4K word cache 的 SRAM 提前终止（matrix -3.2%，时序
中性）。

当前端点：`opt210` @ `42c149e`，40,542,625 拍；190.00MHz 估算
≈218.4ms（213.4ms + 5ms UART 修正），未达 <210ms。
