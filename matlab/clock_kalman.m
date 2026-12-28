clear;
clc;
close all;

%% 1. 模型参数
T = 1;                 % 采样周期，单位 s

A = [1 T;
     0 1];             % 状态转移矩阵

C = [1 0];             % 观测矩阵

Q = [1 0;
     0 1];             % 过程噪声协方差

R = 3;                 % 测量噪声方差

P = eye(2);            % 初始误差协方差

%% 2. 初始状态与测量数据
x = [100; 2];          % 初始钟差和变化率

y = [100, 108, 113];   % TIC测量钟差，ns

N = length(y);
t = (0:N-1)*T;

% 保存计算结果
X = zeros(2,N);
X(:,1) = x;

%% 3. 卡尔曼滤波循环
for k = 2:N

    % 预测状态
    x_pred = A*x;

    % 预测误差协方差
    P_pred = A*P*A';

    P_pred = P_pred + Q;

    % 计算卡尔曼增益
    K = P_pred*C'/(C*P_pred*C' + R);

    % 计算新息
    e = y(k) - C*x_pred;

    % 更新状态
    x = x_pred + K*e;

    % 更新误差协方差
    P = (eye(2)-K*C)*P_pred;

    % 保存估计结果
    X(:,k) = x;
end

%% 4. 显示计算结果
result = table(t', y', X(1,:)', X(2,:)', ...
    'VariableNames', ...
    {'Time_s','TIC_ns','Offset_ns','Rate_ns_s'});

disp(result);

%% 5. 绘制滤波结果
figure;

subplot(2,1,1);
plot(t,y,'r-o',t,X(1,:),'b-o');
legend('TIC测量','卡尔曼估计');
xlabel('时间 (s)');
ylabel('钟差 (ns)');
grid on;

subplot(2,1,2);
plot(t,X(2,:),'b-o');
xlabel('时间 (s)');
ylabel('钟差变化率 (ns/s)');
grid on;