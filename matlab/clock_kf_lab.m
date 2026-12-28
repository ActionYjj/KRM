function clock_kf_lab(useBuiltin)
% 在 MATLAB 中运行 clock_kf_lab。先核对手算，再仿真，最后回放两份 CSV。
% 在 twoState 中给预测、更新两行打断点，可以逐拍查看新息和增益。
T = 1;                         % s，沿用原回放假设
A = [1 T; 0 1];
C = [1 0];
if nargin==0
    useBuiltin = ~isempty(which('trackingKF'));
end
if ~useBuiltin
    fprintf('本次仅运行手写滤波及手算校验。\n');
end

%% 1. 与 clock_kalman.m 同一例题，单位 ns、ns/s
[X, ~] = twoState([100 108 113], [100; 2], eye(2), A, C, eye(2), 3, useBuiltin);
assert(norm(X - [100 105 111.2; 2 3 4.4], 'fro') < 1e-10);
fprintf('手算校验通过。第 2 秒钟差 %.1f ns，变化率 %.1f ns/s。\n', X(:,end));

%% 2. 已知真值的仿真。以下统一用 ps、ps/s
% 先固定测量噪声和真值，只改 qFilter 或 sigmaFilter 中的一项再运行。
qTrue = 1;                     % T=1 s 时频偏增量标准差为 1 ps/s
sigmaTrue = 60;                % 测量标准差，ps
qFilter = 1;                   % 滤波器假设，默认与网页回放一致
sigmaFilter = 60;              % 滤波器假设，ps
G = [T^3/3 T^2/2; T^2/2 T];  % 频率随机游走对两个状态的共同影响
Q = qFilter^2 * G;
R = sigmaFilter^2;
P0 = diag([R, 100]);
stream = RandStream('mt19937ar','Seed',42);
N = 1000;
t = (0:N-1)*T;
truth = zeros(2,N);
truth(:,1) = [0; 10];
noise = qTrue * chol(G,'lower') * randn(stream,2,N-1);
for k = 2:N
    truth(:,k) = A*truth(:,k-1) + noise(:,k-1);
end
y = C*truth + sigmaTrue*randn(stream,1,N);
[X, ~] = twoState(y, [y(1); 0], P0, A, C, Q, R, useBuiltin);
rmsErr = @(e) sqrt(mean(e.^2));
idx = 101:N;                   % 跳过初始化阶段
fprintf('仿真 RMSE | 原始钟差 %.2f ps | 估计钟差 %.2f ps | 估计变化率 %.2f ps/s\n', ...
    rmsErr(y(idx)-truth(1,idx)), rmsErr(X(1,idx)-truth(1,idx)), ...
    rmsErr(X(2,idx)-truth(2,idx)));

figure('Name','已知真值的二状态仿真','Color','w','Position',[100 100 940 590]);
subplot(2,1,1);
plot(t,y-truth(1,:),'Color',[.72 .75 .8]); hold on;
plot(t,X(1,:)-truth(1,:),'b'); grid on;
ylabel('钟差误差 (ps)'); legend('原始测量减真值','滤波估计减真值');
title('固定真值与测量序列，比较滤波前后误差'); set(gca,'FontSize',11);
subplot(2,1,2);
plot(t,truth(2,:),'k',t,X(2,:),'b'); grid on;
xlabel('时间 (s)'); ylabel('变化率 (ps/s)'); legend('真值','滤波估计');
set(gca,'FontSize',11);

%% 3. 实测回放。没有真值，比较对下一次 raw_ps 的预测能力
% D、P 含控制记录，此处仅做无控制补偿的基准，不能当作自由运行实验。
folder = fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'samples');
files = {'样本_145848.csv','样本_154512.csv'};
figure('Name','实测回放：预测误差');
for j = 1:numel(files)
    data = readtable(fullfile(folder,files{j}));
    y = data.raw_ps.';
    [~, innovation] = twoState(y, [y(1); 0], P0, A, C, Q, R, useBuiltin);
    idx = 101:numel(y);
    baseline = y(idx) - data.filt_ps(idx-1).';  % 只能用上一拍的 FILT
    fprintf('%s | 一步预测 RMSE | KF %.2f ps | 上一拍 FILT %.2f ps\n', ...
        files{j}, rmsErr(innovation(idx)), rmsErr(baseline));
    subplot(2,1,j);
    plot((idx-1)*T,innovation(idx)); grid on;
    title(files{j},'Interpreter','none'); ylabel('新息 (ps)'); xlabel('时间 (s)');
end
end

function [X, innovation] = twoState(y, x, P, A, C, Q, R, useBuiltin)
% 首点只用于初始化。从第二点开始，先预测，再读取本拍观测进行校正。
X = zeros(2,numel(y));
X(:,1) = x;
innovation = nan(size(y));
if useBuiltin
    ref = trackingKF('MotionModel','Custom','StateTransitionModel',A, ...
        'MeasurementModel',C,'State',x,'StateCovariance',P, ...
        'ProcessNoise',Q,'MeasurementNoise',R);
    maxDiff = zeros(2,1);
end
for k = 2:numel(y)
    xp = A*x;
    Pp = A*P*A' + Q;
    innovation(k) = y(k) - C*xp;
    K = Pp*C'/(C*Pp*C' + R);
    x = xp + K*innovation(k);
    J = eye(2) - K*C;
    P = J*Pp*J' + K*R*K';      % Joseph 形式
    X(:,k) = x;
    if useBuiltin
        predict(ref);
        xr = correct(ref,y(k));
        maxDiff = max(maxDiff,abs(x-xr));
    end
end
if useBuiltin
    fprintf('与 trackingKF 最大绝对差（钟差、变化率） %.3g, %.3g\n', maxDiff);
    assert(all(maxDiff < 1e-7),'手写与内置结果不一致，请核对模型与初值。');
end
end
