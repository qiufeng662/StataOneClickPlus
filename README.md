# oneclickplus

[![version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/qiufeng662/StataOneClickPlus) [![Stata](https://img.shields.io/badge/Stata-%3E%3D%2015-orange.svg)](https://www.stata.com/) [![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

中文 · [English](README_EN.md)

跳转：[`安装`](#安装) · [`手动安装`](#手动安装) · [`快速上手`](#快速上手) · [`引用`](#引用) · [`功能`](#功能) · [`作者`](#作者)

## 最近更新

- **2026-12-23（v1.0.4）**：新增 `always()` 选项，指定每次回归都必须带的控制变量（如 `size`）；必控变量不参与穷举，规格数按剩余候选计算。
- **2026-12-22（v1.0.3）**：N 改 long、聚类 p 值改用 t(G-1)、preserve 保护用户数据、剔除缺失与零权重观测、单聚类报错、长变量名支持、新增 direction()。
- **2026-12-20**：收录到 SSC，可用 `ssc install oneclickplus` 安装
- **version 1.0.0（2026-12-19）**：首个版本。支持控制变量筛选、固定效应、WLS、聚类稳健标准误、变量变换、缩尾、单尾检验，自动挑选最优规格并生成可复现代码。

## 引用

如果在发表成果中使用了 `oneclickplus`，请引用本仓库：

```
eStata (2026). oneclickplus: Stata 多维设定搜索命令。
https://github.com/qiufeng662/StataOneClickPlus
```

实现参考了 Shutter Zor 的 `oneclick`（[RePEc s459075](https://ideas.repec.org/c/boc/bocode/s459075.html)），但核心引擎用 Mata 独立编写。

## 安装

已经收录到 SSC，在 Stata 里直接装：

```stata
ssc install oneclickplus, replace
```

这是最省事的方式，命令在任何目录都能用。

不想装也可以：下载本仓库（Code → Download ZIP），解压后在 Stata 里打开 `examples/deliver.do`。这个 do 文件会自动找到同一仓库里的 `oneclickplus.ado`，不用另外装命令。

想手动装到个人目录，按下面的[手动安装](#手动安装)操作，大约一分钟。

> 后续更新会先发在 GitHub，再同步到 SSC。想第一时间拿到新版，关注这个仓库。

## 手动安装

下载 zip 并解压，把下面两个文件复制到 Stata 的个人 ado 目录（在 Stata 输入 `personal` 查看路径，或 `personal dir` 直接打开目录）：

- `oneclickplus.ado`
- `oneclickplus.sthlp`

重启 Stata。卸载时删掉这两个文件。输入 `help oneclickplus` 可以确认是否装好。

## 功能

`oneclickplus` 在控制变量组合和其他设定上批量回归，找出核心解释变量达到指定显著水平（`p()`）的规格。所有选项只改设定，不删样本行。

- 控制变量的全部真子集（`oneclick` 的核心功能）
- 个体、时间、双向固定效应
- 因变量与核心变量的变换：raw、ln、asinh、sqrt、inv
- 1% 或 5% 缩尾，把超出分位数的值拉回边界，不删观测
- WLS 权重与聚类稳健标准误
- 单尾或双尾检验
- 自动挑选最优规格，生成可复现的 do 文件

引擎用 Mata 从 Gram 矩阵直接计算 t 值，不逐个子集调用 `regress`。所有子集共用同一份交叉乘积矩阵，每组只做一次小矩阵求逆。结果与 Stata 回归命令逐位一致（OLS 8.88e-16，聚类稳健 8.88e-15，WLS 3.44e-15，个体固定效应对比 `xtreg, fe` 7.11e-14）。144 个规格用时不到 0.1 秒，不跳过任何子集。

## 快速上手

装好后先跑自带数据，确认命令能用：

```stata
sysuse auto, clear
oneclickplus price headroom trunk weight, core(mpg) p(0.05)
```

换成自己的数据，改四处：

```stata
use "你的数据.dta", clear
oneclickplus 因变量 控制变量1 控制变量2 控制变量3, core(核心变量) p(0.05)
```

- 因变量写在命令最前面
- `core()` 放要它显著的核心解释变量
- 中间是候选控制变量，空格隔开，写几个都行
- `p()` 是目标显著性，0.05 即 5%

跑完屏幕报三样：搜索的规格数、达到显著的规格数、最优规格的 t 值和 p 值。

不够显著就加 `transform(basic)`，换 ln、asinh 等函数形式再搜一轮：

```stata
oneclickplus price headroom trunk weight, core(mpg) p(0.05) transform(basic)
```

其他可选：winsor(5) 缩尾，cluster(变量) 聚类稳健，aw(变量) 加权，tail(one) 单尾，fe(individual) feid(变量) 个体固定效应，direction(positive/negative) 只保留预期方向的规格，always(size lev) 指定每次回归都必须带的控制变量，save("结果.dta") 指定结果文件名（默认 subset.dta）。

跑完当前目录生成 `subset.dta`（全部规格的系数、标准误、t 值、p 值）和 `best_spec.do`（最优规格的可复现代码，直接运行即可复现）。

命令不分显著方向，正负都算。subset.dta 里的 `positive` 字段标记方向：1 为正向，0 为负向。只要正向显著的，跑完筛一下：

```stata
use subset.dta, clear
keep if positive == 1
```

## 语法

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     aw(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var) ///
     direction(either|positive|negative) always(varlist) save(filename)]
```

`core()` 必填，指定在每次回归中保留、不参与筛选的核心解释变量。完整选项见 `help oneclickplus`。

`r()` 中保存：`r(nspecs)`、`r(nsig)`、`r(best_p)`、`r(best_t)`、`r(best_subset)`、`r(best_ytr)`、`r(best_xtr)`、`r(best_ws)`。

## 示例

- [`examples/deliver.do`](examples/deliver.do)：改参数块后运行，生成最优规格的可复现代码
- [`examples/demo_panel.do`](examples/demo_panel.do)：面板数据，个体固定效应与聚类稳健标准误
- [`examples/best_spec_example.do`](examples/best_spec_example.do)：生成的可复现代码样例

## 获取帮助

遇到 bug，请在 [GitHub Issues](https://github.com/qiufeng662/StataOneClickPlus/issues) 提 issue，附一个能复现的最小例子。

## 作者

eStata

## 致谢

感谢 Shutter Zor 的 `oneclick` 启发了这个命令，以及 Stata 社区提供的 `reghdfe` 等工具。

## 许可

MIT，详见 [LICENSE](LICENSE)。
