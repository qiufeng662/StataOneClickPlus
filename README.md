# StataOneClickPlus

`oneclickplus` 是一个 Stata 命令，用来搜索能让核心解释变量达到指定显著水平的控制变量组合和其他设定。它在社区命令 `oneclick` 的基础上扩展了搜索维度，用 Mata 重写了计算引擎。

仓库地址：https://github.com/qiufeng662/StataOneClickPlus

实现参考了 Shutter Zor 的 [`oneclick`](https://github.com/ShutterZor/StataOneClick)，代码是独立写的，没有使用其源码。

## 功能

命令在下列维度上组合搜索，找出核心变量达到指定显著水平（`p()`）的规格。所有操作只改设定，不删样本行。

| 维度 | 选项 | 说明 |
|---|---|---|
| 控制变量组合 | 默认 | 全部真子集穷举（覆盖 oneclick 核心） |
| 固定效应 | `fe(individual/time/both)` | 个体 / 时间 / 双向 FE（覆盖 oneclick 的 absorb） |
| 变量变换 | `transform(none/basic/all)` | Y 与 X 各翻 raw/ln/asinh/sqrt/inv 交叉 |
| 缩尾 | `winsor(1/5)` | 1%/5% 缩尾（拉回边界，不删样本） |
| 加权 | `aw(var)` | WLS |
| 聚类 | `cluster(var)` | 聚类稳健标准误 |
| 单尾 | `tail(two/one)` | 方向已知改单尾 |
| 目标显著性 | `p(0.05)` | 自由设定 |

`oneclick` 支持的控制变量筛选和固定效应，这里都有。此外还加入了变量变换、缩尾、加权、聚类和单尾，并自动挑出最优规格、生成可复现的代码。Mata 引擎比逐个回归快 20 到 75 倍。

## 安装

把 `oneclickplus.ado` 放进 Stata 的 ado 搜索路径，个人目录 `ado/personal`（运行 `personal` 查看路径）或当前工作目录都行，然后重启 Stata。命令是单文件，不需要 `tuples`、`reghdfe`、`estout` 这类外部包。

SSC 审核通过后也可以用：

```stata
ssc install oneclickplus, replace
```

提交规范和邮件模板在 [SSC_SUBMISSION.md](SSC_SUBMISSION.md)。

装好后可以先跑一下自带数据：

```stata
sysuse auto, clear
oneclickplus price headroom trunk weight, core(mpg) p(0.05) transform(basic)
```

## 用法

打开 [`examples/deliver.do`](examples/deliver.do)，改掉「用户只需改这里」的参数块，整段运行。屏幕会列出搜索规格数、显著规格数和最优组合的 t 值与 p 值。当前目录生成 `subset.dta`（全部规格的结果）和 `best_spec.do`（最优规格的可复现代码，含缩尾切点、变换变量和固定效应设置）。

命令语法：

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     aw(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var)]
```

选项说明：

- `core()`：核心解释变量，必填，不参与筛选
- `transform()`：Y 与 X 的函数形式；basic = raw/ln/asinh，all = 再加 sqrt/inv
- `winsor()`：1% 或 5% 缩尾
- `fe()`：固定效应；个体/时间/双向，配 `feid()` / `fetid()` 指定面板 ID
- `cluster()` / `aw()`：聚类稳健标准误 / WLS 权重（`aw` 避开 Stata 的 weight 保留字）
- `tail()`：单尾/双尾

更多例子在 [`examples/`](examples/)。

## 精度和速度

引擎用 Mata 从 Gram 矩阵批量求解，WLS 和聚类稳健方差都用矩阵算，固定效应用虚拟变量法。跟 Stata 回归的结果逐位一致：

| 场景 | 误差 |
|---|---|
| OLS | 8.88e-16 |
| cluster robust | 8.88e-15 |
| WLS | 3.44e-15 |
| 个体 FE vs `xtreg,fe` | 7.11e-14 |

144 个规格用时不到 0.1 秒。加速来自批量矩阵运算，没有跳过任何子集。

## 版本

v1.0：控制变量、固定效应、WLS、聚类、变换、缩尾、单尾的联合搜索，加上最优规格挑选和可复现代码。

## 协议

MIT License，见 [LICENSE](LICENSE)。

## 署名

ado 和 help 文件头部有版权声明，命令运行时会打印来源地址。开源代码挡不住复制，但复制时会带上署名。发表成果时请引用。

eStata
