# MATLAB 实验入口

[学习首页](../README.md) · [样本说明](../data/README.md) · [结果基准](../reports/README.md)

在仓库根目录打开 MATLAB，执行 `cd matlab`。下面的命令以这个文件夹为起点。已在 R2024a 验证。所有实验读取本地数据，不访问板卡。

## 1. 从一次手算到一次仿真

| 文件 | 运行命令 | 检查点 |
|---|---|---|
| [clock_kalman.m](clock_kalman.m) | `clock_kalman` | 第 2 秒应得到 111.2 ns 和 4.4 ns/s。原始教学脚本会清空工作区并关闭图窗。 |
| [clock_kf_lab.m](clock_kf_lab.m) | `clock_kf_lab` | 手算校验、1000 点仿真和两组实测回放。使用 `clock_kf_lab(false)` 可跳过内置 `trackingKF` 对照。 |

对照[第 05 章](../docs/05-07_MATLAB仿真/05_MATLAB仿真与内置验证.md)观察预测和校正。手算用 ns，后续实验用 ps。

## 2. 单独检查模型或输入

```matlab
[A,Q] = clock_model(1,1);
d = clock_sample("145848");
f = clock_filter(d.raw_ps.',1,1,60);
disp(f.X(:,1:3))
```

- [clock_model.m](clock_model.m) 由采样周期与噪声强度构造 A、Q。传入第三个参数可建立三状态模型。
- [clock_sample.m](clock_sample.m) 读取 `145848` 或 `154512` 的原始记录，检查字段和行数。
- [clock_filter.m](clock_filter.m) 计算状态、新息、增益和预测方差。第一个点只用于初始化。`DeltaF`、`ThreeState` 和 `Adaptive` 分别控制调频补偿、频漂状态和自适应 R。

## 3. 按问题选择实验

| 学习问题 | 入口 | 对照结果 |
|---|---|---|
| 如何权衡噪声和延迟？ | [clock_sweep](clock_sweep.m) | [五组参数](../reports/sweep.csv) |
| 计入调频后能否预测得更准？ | [clock_replay](clock_replay.m) | [十二组回放](../reports/replay.csv) |
| 怎样计算稳定度？ | [clock_stability](clock_stability.m) | [OADEV、MDEV、TDEV](../reports/stability.csv) |
| 不同平均时间的表现怎样？ | [clock_plot_stability](clock_plot_stability.m) | [稳定度曲线](../reports/figures/stability.png) |
| 只校频能否消除钟差？ | [clock_feedback](clock_feedback.m) | [闭环仿真](../reports/feedback.csv) |

## 4. 复核默认结果

运行 [clock_checks](clock_checks.m) 可重算四份表，并检查协方差、时序、稳定度和控制限幅。通过时显示 `KRM: clock_checks passed`。该命令不写入样本或结果表。测试失败时先核对样本和默认参数，再决定是否更新基准。
