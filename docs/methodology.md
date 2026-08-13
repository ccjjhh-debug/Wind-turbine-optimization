# 方法链路与代码映射

## 1. 数据与载荷估计

原始 Live Script 从 100 台风机结构体中读取时间、功率指令、风速、主轴扭矩、塔架推力、实际功率、桨距角和转速。载荷估计部分使用风速、功率和转速关系构造主轴扭矩与塔架推力代理，并以残差检查估计效果。

这部分依赖附件 2/3 的大型 `.mat` 数据，因此公开仓库保留原 `.mlx` 供代码阅读，但不上传原始数据。

## 2. 疲劳损伤

原始 `code_submit.mlx` 和 `main_solve.mlx` 使用连续四点构造三个相邻载荷范围，当满足范围递增条件时记录一次循环，并通过均值修正、S–N 曲线和累积损伤得到各机组的疲劳序列。

`src/fatigue_evaluation.m` 将该循环整理为可读函数，保留：

- S–N 指数 `10`。
- 曲线常数 `9.77e70`。
- `1 - mean(load)/max(load)` 的均值修正形式。
- 按时间累计各机组损伤的输出结构。

它用于说明原算法结构，不替代论文中的完整推导或原提交结果。

## 3. 优化目标

原 `fun3.mlx` 根据功率指令与风速构造两类载荷代理：

```text
main-shaft proxy = 0.8 × Pref / V
tower proxy      = Pref / V
```

随后用每个时刻的系数平滑下一时刻载荷，并以塔架损伤和加权主轴损伤构成目标。`src/fatigue_objective.m` 将 `Pref` 与 `V` 改为显式参数，避免公开代码在函数内部硬编码加载被排除的 `pb3.mat`。

## 4. 粒子群入口

`src/power_allocation_optimization.m` 对应原 Live Script 的粒子群调用，保留：

- 变量边界 `[-1, 1]`。
- `pswplotbestf` 迭代显示。
- `MaxStallIterations = 50`。

大型数据未公开，代码只进行静态检查；本次整理没有重新运行粒子群或声称复现论文中的数值结果。

## 5. 噪声与通信延迟

完整论文和提交结果还分析 AGC 噪声及通信延迟，通过滑动窗口预测、滤波/修正和动态场景检查功率约束与输出一致性。公开仓库保留论文与结果表，不额外复制大型附件。

## 6. 文件对应关系

| 可读文件 | 原始来源 |
|---|---|
| `src/fatigue_evaluation.m` | `A24103610019/code_submit.mlx`、`main_solve.mlx` 的疲劳循环 |
| `src/fatigue_objective.m` | `A24103610019/fun3.mlx` |
| `src/power_allocation_optimization.m` | `code_submit.mlx` 的 particleswarm 调用 |

原 `.mlx` 仍是提交代码的来源记录；新增 `.m` 只提供面向网页阅读的结构化入口。
