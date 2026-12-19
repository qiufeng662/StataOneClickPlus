<div align="center">

# oneclickplus

Stata 设定搜索命令：在控制变量组合和其他设定上批量回归，找出核心解释变量达到指定显著水平的规格。

[![version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/qiufeng662/StataOneClickPlus)
[![license](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![stata](https://img.shields.io/badge/Stata-15%2B-orange.svg)](https://www.stata.com/)
[![stars](https://img.shields.io/github/stars/qiufeng662/StataOneClickPlus?style=social)](https://github.com/qiufeng662/StataOneClickPlus)

[中文](README.md) · [English](README_EN.md)

</div>

---

## 目录

- [功能](#功能)
- [安装](#安装)
- [快速开始](#快速开始)
- [语法](#语法)
- [工作原理](#工作原理)
- [精度与速度](#精度与速度)
- [存储结果](#存储结果)
- [示例](#示例)
- [引用与许可](#引用与许可)

## 功能

`oneclickplus` 在下列维度上组合搜索，找出核心变量达到指定显著水平（`p()`）的规格。所有操作只改设定，不删样本行。

| 维度 | 选项 | 说明 |
| :--- | :--- | :--- |
| 控制变量组合 | 默认 | 全部真子集穷举 |
| 固定效应 | `fe(individual/time/both)` | 个体、时间、双向固定效应 |
| 变量变换 | `transform(none/basic/all)` | Y 与 X 各取 raw / ln / asinh / sqrt / inv 交叉 |
| 缩尾 | `winsor(1/5)` | 1% 或 5% 缩尾，拉回边界不删样本 |
| 加权 | `aw(var)` | WLS 权重 |
| 聚类 | `cluster(var)` | 聚类稳健标准误 |
| 单尾 | `tail(two/one)` | 单尾或双尾检验 |
| 目标显著性 | `p(0.05)` | 自定目标 p 值 |

社区命令 `oneclick` 支持的控制变量筛选和固定效应，这里都有。此外还加入了变量变换、缩尾、加权、聚类、单尾，并会自动挑出最优规格、生成可复现代码。Mata 引擎比逐个回归快 20 到 75 倍。

## 安装

把 `oneclickplus.ado` 放进 Stata 的 ado 搜索路径，重启 Stata。个人目录（`ado/personal`，运行 `personal` 可查看路径）或当前工作目录都行。

命令是单文件，除 Stata 本身外没有其他依赖。

SSC 审核通过后也可以用：

```stata
ssc install oneclickplus, replace
```

## 快速开始

```stata
sysuse auto, clear
oneclickplus price headroom trunk weight, core(mpg) p(0.05) transform(basic)
```

屏幕会列出搜索规格数、显著规格数，以及最优规格的 t 值和 p 值。当前目录会生成 `subset.dta`，保存全部规格的结果。

## 语法

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     aw(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var)]
```

`core()` 必填，指定在每次回归中保留、不参与筛选的核心解释变量。

| 选项 | 说明 |
| :--- | :--- |
| `p()` | 目标双尾 p 值，默认 0.05 |
| `transform()` | Y 与 X 的函数形式；`basic` 为 raw / ln / asinh，`all` 再加 sqrt / inv |
| `winsor()` | 对 Y 和 X 做 1% 或 5% 缩尾 |
| `aw()` | WLS 权重变量，用 `aw` 避开 Stata 的 `weight` 保留字 |
| `cluster()` | 聚类稳健标准误 |
| `tail()` | 单尾或双尾，默认双尾 |
| `fe()` | 个体、时间或双向固定效应，配 `feid()` / `fetid()` 指定面板 ID |

## 工作原理

每个控制变量子集下，核心变量的 t 值由 Mata 从 Gram 矩阵直接解出，而不是对每个子集调用一次 `regress`。所有子集共用同一份交叉乘积矩阵，每组只需一次小矩阵求逆。

方差计算支持 WLS 和聚类稳健 sandwich 估计，固定效应用虚拟变量法（LSDV）。与 Stata 回归命令逐位一致：

| 场景 | 误差 |
| :--- | --- |
| OLS | 8.88e-16 |
| 聚类稳健 | 8.88e-15 |
| WLS | 3.44e-15 |
| 个体固定效应 vs `xtreg, fe` | 7.11e-14 |

144 个规格用时不到 0.1 秒，不跳过任何子集。

## 存储结果

`r()` 中保存：

| 返回值 | 含义 |
| :--- | :--- |
| `r(nspecs)` | 搜索的规格数 |
| `r(nsig)` | 达到显著的规格数 |
| `r(best_p)`、`r(best_t)` | 最优规格的 p 值和 t 值 |
| `r(best_subset)`、`r(best_ytr)`、`r(best_xtr)`、`r(best_ws)` | 最优规格的控制变量与设置 |

## 示例

- [`examples/deliver.do`](examples/deliver.do)：改参数块后运行，生成最优规格的可复现代码
- [`examples/demo_panel.do`](examples/demo_panel.do)：面板数据，个体固定效应与聚类稳健标准误
- [`examples/best_spec_example.do`](examples/best_spec_example.do)：生成的可复现代码样例

## 引用与许可

实现参考了 Shutter Zor 的 [`oneclick`](https://github.com/ShutterZor/StataOneClick)，代码独立编写，未使用其源码。发表成果时请引用。

MIT 协议，详见 [LICENSE](LICENSE)。

作者：eStata
