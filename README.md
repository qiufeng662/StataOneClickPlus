# oneclickplus

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE) [![Stata 15+](https://img.shields.io/badge/Stata-15%2B-orange.svg)](https://www.stata.com/)

[English](README_EN.md)

## 概览

`oneclickplus` 是一个 Stata 命令，在控制变量组合和其他设定上批量回归，找出核心解释变量达到指定显著水平的规格。它在社区命令 [`oneclick`](https://github.com/ShutterZor/StataOneClick) 的基础上扩展了搜索维度，用 Mata 重写了计算引擎。代码独立编写，未使用 `oneclick` 的源码。

它搜索的维度包括：

- `controls`：控制变量的全部真子集
- `transform()`：因变量和核心变量的函数形式（raw、ln、asinh、sqrt、inv）
- `winsor()`：1% 或 5% 缩尾
- `fe()`：个体、时间或双向固定效应
- `aw()`、`cluster()`：WLS 权重、聚类稳健标准误
- `tail()`：单尾或双尾检验

`oneclick` 支持的控制变量筛选和固定效应都覆盖；其余维度是新增的。所有操作只改设定，不删样本行。

## 安装

下载这个仓库（点绿色 Code 按钮 → Download ZIP），解压到一个文件夹。不用另外安装 Stata 命令。

在 Stata 里打开 `examples/deliver.do`，改掉里面标好的参数，整段运行。这个 do 文件会自动找到同一仓库里的 `oneclickplus.ado`。

要在自己的 do 文件里直接用 `oneclickplus` 命令，把 `oneclickplus.ado` 和你的 do 文件放进同一个文件夹就行。

### 手动安装（可选）

想让命令在任意目录都能用，就把它装到 Stata 的个人目录：

1. 在 Stata 命令窗口输入 `personal`，回车。屏幕会显示你的个人 ado 目录，例如 `C:\Users\你的用户名\ado\personal\`。
2. 用文件管理器打开这个目录（也可以直接在 Stata 输入 `personal dir` 打开）。
3. 把仓库里的 `oneclickplus.ado` 和 `oneclickplus.sthlp` 两个文件复制进去。
4. 重启 Stata。

之后在任何目录都能用 `oneclickplus` 命令，用 `help oneclickplus` 能看帮助。装错了或想卸载，把这两个文件删掉即可。

## 使用

```stata
sysuse auto, clear
oneclickplus price headroom trunk weight, core(mpg) p(0.05) transform(basic)
```

输出示例：

```
------------------------------------------------------------
  oneclickplus v1.0 | 72 specs | N=74 | p<.05 | transform=basic | fe=none | tail=two
------------------------------------------------------------
  significant specs: 44 / 72
  ----------------------------------------------------------
  BEST: y=raw x=raw controls=( headroom)
        b=   -.3984  se=    .0603  t=   -6.606  p= 3.95e-11
  ----------------------------------------------------------
  full results -> subset.dta
------------------------------------------------------------
```

当前目录生成 `subset.dta`，包含全部规格的系数、标准误、t 值、p 值、样本量和所用设定。

## 语法

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     aw(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var)]
```

`core()` 必填，指定在每次回归中保留、不参与筛选的核心解释变量。其余选项：

- `p()`：目标双尾 p 值，默认 0.05
- `transform()`：Y 与 X 的函数形式；`basic` 为 raw / ln / asinh，`all` 再加 sqrt / inv
- `winsor()`：对 Y 和 X 做 1% 或 5% 缩尾，把超出分位数的值拉回边界，不删除观测
- `aw()`：WLS 权重变量。用 `aw` 是为了避开 Stata 的 `weight` 保留字
- `cluster()`：聚类稳健标准误
- `tail()`：单尾或双尾，默认双尾
- `fe()`：个体、时间或双向固定效应，配 `feid()` / `fetid()` 指定面板 ID

## 实现

对每个控制变量子集，核心变量的 t 值由 Mata 从 Gram 矩阵直接解出，不逐个子集调用 `regress`。所有子集共用同一份交叉乘积矩阵，每组只做一次小矩阵求逆。方差计算支持 WLS 和聚类稳健 sandwich 估计，固定效应用虚拟变量法（LSDV）。

与 Stata 回归命令的结果逐位一致：

| 场景 | 误差 |
| :--- | --- |
| OLS | 8.88e-16 |
| 聚类稳健 | 8.88e-15 |
| WLS | 3.44e-15 |
| 个体固定效应 vs `xtreg, fe` | 7.11e-14 |

144 个规格用时不到 0.1 秒，不跳过任何子集。

## 存储结果

`r()` 中保存：

- `r(nspecs)`：搜索的规格数
- `r(nsig)`：达到显著的规格数
- `r(best_p)`、`r(best_t)`：最优规格的 p 值和 t 值
- `r(best_subset)`、`r(best_ytr)`、`r(best_xtr)`、`r(best_ws)`：最优规格的控制变量与设定

## 示例

- [`examples/deliver.do`](examples/deliver.do)：改参数块后运行，生成最优规格的可复现代码
- [`examples/demo_panel.do`](examples/demo_panel.do)：面板数据，个体固定效应与聚类稳健标准误
- [`examples/best_spec_example.do`](examples/best_spec_example.do)：生成的可复现代码样例

## 获取帮助

遇到 bug，请在 [GitHub Issues](https://github.com/qiufeng662/StataOneClickPlus/issues) 提 issue，附一个能复现的最小例子。命令用法见 `help oneclickplus`。

## 许可

MIT，详见 [LICENSE](LICENSE)。

作者：eStata
