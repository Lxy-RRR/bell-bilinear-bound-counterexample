# Wu 的双线性 Bell 界猜想为假

[原文 v2 第 11 页 Conjecture 1](https://arxiv.org/pdf/2611.24604v2#page=11) 存在一个双方各三设置、各三维的严格反例。Lean 4 已证明原声明的否定，并验证完整违反量至少为 $8/5$。该结论只涉及文中相关型 Bell 泛函。

[English](README.md) · [英文证明](PROOF.md) · [目标陈述](STATEMENT.md) · [Lean 反例](lean/Bell/Counterexample.lean) · [验证记录](VERIFICATION.md)

## 反例与证书

双方都取 $A_1=B_1=Z$、$A_2=B_2=X$、$A_3=B_3=D$，其中

$$
M=\begin{pmatrix}1&1&0\\1&-1&0\\0&0&1\end{pmatrix},\quad
Z=\operatorname{diag}(1,-1,1),\quad
X=\begin{pmatrix}0&1&0\\1&0&0\\0&0&1\end{pmatrix},\quad
D=\operatorname{diag}(1,1,-1).
$$

关键在于 $D$ 与另两个测量均对易，且在见证向量所占的二维局部子空间上等于恒等算符。增加 $D\otimes D$ 使经典值、量子值各增一，却没有增加交换子惩罚。猜想比较两值的平方，平方展开的交叉项就产生了违反。$D$ 在第三个基向量上的本征值为 $-1$，因此这是完整空间上的真实双边相关项。所有局部测量都有两种输出。

对任何符号赋值，$s^TMt=s_1(t_1+t_2)+s_2(t_1-t_2)+s_3t_3$。括号中一项为零，另一项的绝对值为二。全取正号达到三，故 $\beta_C=3$。唯一需要计算的非零交换子满足 $[Z,X]^\dagger[Z,X]=\operatorname{diag}(4,4,0)$。根据原文定理 1，两个方向的次序分数都为 $1/2$。36 个有序组合中恰有四项非零，故完整惩罚为 $R=4$。

记 $f=|00\rangle-|11\rangle$、$g=|01\rangle+|10\rangle$。直接相乘可得

$$
v=2f+g,\qquad \mathcal Bv=8f+3g,\qquad
\|v\|^2=10,\qquad \|\mathcal Bv\|^2=146 .
$$

因此

$$
\Delta=\beta_Q^2-\bigl(\beta_C^2+R\bigr)
\ge \frac{146}{10}-(9+4)=\frac85>0 .
$$

同一纯态的归一化期望为 $19/5$，其平方也超过 13。[英文证明](PROOF.md) 另给出精确谱值 $\beta_Q=1+2\sqrt2$，故实际违反量为 $4(\sqrt2-1)$。形式化证明只需上述有理下界。

## 机器验证与可信边界

- [冻结命题](lean/Bell/Statement.lean) 采用有限复 Hilbert 空间、Kronecker 积、欧氏诱导算子范数、任意正设置数和维数、实系数及全体经典符号。分数直接采用原文式 (6) 的交换子表达式。没有从概率定义另行证明原文定理 1。
- [Lean 反例](lean/Bell/Counterexample.lean) 验证了厄米对合、正负本征向量、经典最大值、交换子范数、完整有序惩罚、九维向量作用和严格违反。主定理为 `Bell.not_conjecture1 : ¬ Bell.Conjecture1`。
- 项目使用 Lean 4.36.0 和 Mathlib v4.36.0。清理本项目构建输出后，`lake build` 与关键文件的严格检查均成功。最终定理仅依赖 `propext`、`Classical.choice`、`Quot.sound`。附加的批量内核重放曾在 Windows 上异常退出，原因未确定。随后分进程单线程重放两个含声明的模块均成功。原始结果和重试见[验证日志](lean/verification.log)。
- 一名未参与推导的隔离 AI 审稿代理独立核对原文、证明、源码和算术，没有发现实质性漏洞。另有[标准库精确复算](experiments/check.py)覆盖五组对照。外部人工同行评审尚未进行。
- [查重记录](LITERATURE.md)中直接对应的 Lean4Human 项目在检查的版本只含目标和题源审核。部分引文库和代码搜索受限，无法据此断定全球首创。

## 如何复核

在仓库根目录运行 `python -B experiments/check.py` 即可用 Python 标准库精确复算。Lean 版本和依赖已锁定。[构建说明](README.md#reproduce)列出获取缓存、编译和检查公理的命令。发布日志用 `<project>` 代替了一处本地路径。

本项目使用 OpenAI Codex 辅助研究和编写代码，欢迎独立复核与指正。
