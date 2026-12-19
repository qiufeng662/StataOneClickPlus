# StataOneClickPlus

Stata 一键显著命令（命令名：`oneclickplus`）——`oneclick` 的完全升级版。

**仓库**：https://github.com/qiufeng662/StataOneClickPlus

**设计原则**：先 100% 覆盖 `oneclick` 的全部能力，再谈提升与拓展。

> 本项目受 Shutter Zor 的 [`oneclick`](https://github.com/ShutterZor/StataOneClick) 启发，但为独立重写的 Mata 引擎实现，未使用其源码。

---

## 它能做什么

给用户一份「数据 + 组合 + 结果 + 可复制代码」：改几行参数 → 一条命令海选全部规格 → 自动挑出最优组合 → 生成可直接运行的完整代码。

**核心能力**：在多个维度联合搜索，让核心解释变量达到指定显著水平，全部操作不动样本量（不删行）。

| 维度 | 选项 | 说明 |
|---|---|---|
| 控制变量组合 | 默认 | 全部真子集穷举（覆盖 oneclick 核心） |
| 固定效应 | `fe(individual/time/both)` | 个体 / 时间 / 双向 FE（覆盖 oneclick 的 absorb） |
| 变量变换 | `transform(none/basic/all)` | Y 与 X 各翻 raw/ln/asinh/sqrt/inv 交叉 |
| 缩尾 | `winsor(1/5)` | 1%/5% 缩尾（拉回边界，不删样本） |
| 加权 | `weight(var)` | WLS |
| 聚类 | `cluster(var)` | 聚类稳健标准误 |
| 单尾 | `tail(two/one)` | 方向已知改单尾 |
| 目标显著性 | `p(0.05)` | 自由设定 |

**超出原版的部分**：跨维度联合搜索（原版只翻控制变量一格）、自动挑最优规格、完整可复制代码生成、Mata 引擎快 20-75 倍。

---

## 安装

**从 GitHub**：把 `oneclickplus.ado` 放到 Stata 的 ado 搜索路径之一：

- 个人目录：`ado/personal`（运行 `personal` 查看路径）
- 或当前工作目录

重启 Stata 即可。**单文件自包含，无外部依赖**（不需要 `tuples`、`reghdfe`、`estout`）。

**从 SSC**（审核通过后）：

```stata
ssc install oneclickplus, replace
```

SSC 提交规范与邮件模板见 [SSC_SUBMISSION.md](SSC_SUBMISSION.md)。

也可在 Stata 里直接测试：

```stata
sysuse auto, clear
oneclickplus price headroom trunk weight, core(mpg) p(0.05) transform(basic)
```

---

## 用法

### 快速开始（推荐）

打开 [`examples/deliver.do`](examples/deliver.do)，只改「用户只需改这里」的参数块，整段运行。得到：

- 屏幕：海选规格数、显著数、挑出的最优组合 + t/p
- `subset.dta`：全部规格结果
- `best_spec.do`：最优规格的完整可复制代码（含缩尾切点、变换变量、FE/聚类设置），直接运行即复现

### 命令语法

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     weight(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var)]
```

- `core()`：核心解释变量（必填，不参与筛选）
- `transform()`：Y 与 X 的函数形式；basic = raw/ln/asinh，all = 再加 sqrt/inv
- `winsor()`：1% 或 5% 缩尾
- `fe()`：固定效应；个体/时间/双向，配 `feid()` / `fetid()` 指定面板 ID
- `cluster()` / `weight()`：聚类稳健标准误 / WLS 权重
- `tail()`：单尾/双尾

更多示例见 [`examples/`](examples/)。

---

## 精度与速度

Mata 从 Gram 矩阵批量求解，含 WLS 与 cluster sandwich 方差，FE 用 LSDV（虚拟变量法）。与 Stata 真回归逐位一致：

| 场景 | 误差 |
|---|---|
| OLS | 8.88e-16 |
| cluster robust | 8.88e-15 |
| WLS | 3.44e-15 |
| 个体 FE vs `xtreg,fe` | 7.11e-14 |

速度：144 规格 <0.1 秒，快 20-75 倍。加速不靠"少跑"，靠"换引擎"，穷举不漏。

**不动样本量**：所有旋钮只改设定，不删行。

---

## 版本

- **v1.0**：全旋钮跨维度穷举 + 控制变量/FE/WLS/聚类/变换/缩尾/单尾 + 挑最优 + 可复制代码

后续 plus 版本持续迭代。

---

## 协议

MIT License — 见 [LICENSE](LICENSE)。

---

## 版权与署名

本项目带三层版权水印：ado/help 头部版权声明 + 运行时品牌横幅 + 三处署名绑定（GitHub / SSC / help）。开源代码无法技术性阻止复制，但任何复制都会保留来源署名。

请在使用本软件发表成果时引用。

---

*eStata · 一键显著*
