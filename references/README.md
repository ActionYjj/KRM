# 从学习问题找到原文

[学习首页](../README.md) · [第 6 部的 Q 推导](../docs/05-07_MATLAB仿真/06_时钟噪声与Q矩阵.md) · [第 9 部的稳定度](../docs/08-09_实测与评价/09_频率稳定度与时间偏差.md) · [第 10 部的驯服仿真](../docs/10-11_驯服与进阶/10_控制补偿与晶振驯服.md)

九份 PDF 统一存放在 [originals](originals/README.md)。下表编号与[文件清单](清单.csv)对应，页码以 PDF 阅读器的页序为准。外链指向作者、出版社或机构提供的入口。用[阅读笔记模板](notes/阅读笔记模板.md)记录推导和复现结果。

**第一次读**　先用 02 解释 Q 的交叉项，再用 05 核对稳定度公式。要把仿真和实际控制联系起来，优先读 04 及 09 中的第 5.3 节。

| 编号及来源 | 从哪里开始 | 读完写下一件事 |
|---|---|---|
| 01　Pei 等，[An Elementary Introduction to Kalman Filtering](https://arxiv.org/abs/1710.04055) | 第 3 节的标量融合，再读第 6 节 | 用一句话解释为什么观测只有一个数，增益却有两个分量。 |
| 02　Jarlemark、Jaldehag、Rieck，[Clock models for Kalman filtering](https://ri.diva-portal.org/smash/get/diva2%3A944456/FULLTEXT01.pdf#page=7) | 第 7–8 页和附录 C 第 14 页 | 写出随机游走的积分权重，逐项核对 Q 的时间幂次。 |
| 03　Venhoek，[Estimating noise for clock-synchronizing Kalman filters](https://tweedegolf.nl/images/estimating-noise-for-clock-synchronizing-kalman-filters-copyright.pdf) | 第 II、III 节 | 列出用现有四列 CSV 能识别和不能识别的噪声来源。 |
| 04　Gödel、Schmidt、Furthner，[Comparison between Simulation and Hardware Realization for Different Clock Steering Techniques](https://elib.dlr.de/127013/1/LQR_PP_Metrologia_paper_revised.pdf) | 在 PDF 内搜索 simulation 和 hardware | 对照执行器、测量周期和控制变量，写出需要重新标定的参数。 |
| 05　Riley，[NIST SP 1065 · Handbook of Frequency Stability Analysis](https://nvlpubs.nist.gov/nistpubs/Legacy/SP/nistspecialpublication1065.pdf#page=26) | 第 26–28 页，第 5.2.4 至 5.2.6 节 | 区分 OADEV、MDEV 与 TDEV，检查单位和有效项数。 |
| 06　柯腾伦等，[基于“当前”统计模型的卡尔曼滤波在北斗单向授时中的应用](https://dhdwyss.spacejournal.cn/article/pdf/preview/dhdwyss_20230304.pdf) | 对照状态方程和授时场景 | 标出本项目能借鉴的状态和必须重新估计的参数。 |
| 07　Sun、Gong、Peng，[光纤时间传递的伪码测距和载波相位观测](https://www.mdpi.com/2304-6732/10/9/981) | 第 6 页滤波模型、第 8 页实验 | 分清参与滤波的观测和用于独立评价的测量。 |
| 08　Howe 等，[Total Hadamard Variance: Application to Clock Steering by Kalman Filtering](https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=920081) | 对照频漂与稳定度估计的讨论 | 记录出现频漂时选用其他稳定度统计量的原因。 |
| 09　董嘉萌，《光纤链路高精度时间同步技术研究》，北京邮电大学博士论文，本机已有 | PDF 第 74 页起第 4.3 节，第 104 页起第 5.3 节 | 分别画出时延滤波、独立时基相位补偿的观测量和控制对象。 |

## 按问题补读

- 查看预测和校正程序接口，可读 [MathWorks trackingKF](https://www.mathworks.com/help/fusion/ref/trackingkf.html) 与 [predict](https://www.mathworks.com/help/fusion/ref/trackingkf.predict.html)。原基础笔记中的观测器示意图可配合 [MathWorks 卡尔曼滤波系列视频](https://www.mathworks.com/videos/series/understanding-kalman-filters.html) 阅读。
- 想知道仅靠新息能否同时确定 Q 和 R，可读 [Zhang 等关于噪声协方差辨识的论文](https://pmc.ncbi.nlm.nih.gov/articles/PMC8638515/)。
- 对照国内驯服与自适应方案，可从[光纤时间传递系统中时钟驯服模块的设计和实现](https://sxtt.cbpt.cnki.net/portal/journal/portal/client/paper/6ba04aff381ad4036627e1e768e4638f)及[自适应卡尔曼滤波的精密时钟同步方法](https://service.jices.cn/CN/Y2023/V23/I5/59)的出版页开始。
- 想再练一次从常增益到卡尔曼滤波的推导，可以对照 [Labbe 的交互式教材](https://github.com/rlabbe/Kalman-and-Bayesian-Filters-in-Python)与 [Welch、Bishop 入门讲义](https://sreal.ucf.edu/wp-content/uploads/2017/02/kalman_intro.pdf)。

读完每篇后，记录论文的测量通道、状态量、采样间隔、噪声来源、控制器和独立评价方法。若与当前系统不同，单独注明哪些结论不能直接移用。
