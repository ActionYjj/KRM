function [scores,runs] = clock_feedback(showPlot)
% 第 10 章。理想数值实验，不访问硬件。命令为变化率增量，立即在区间起点生效。
% 与 clock_replay 中的线性爬升假设不同，这里给定明确可控的仿真对象。
if nargin==0, showPlot = true; end
T = 1;
[A,Q] = clock_model(T,1);
C = [1 0];
B = [T;1];
R = 60^2;
N = 600;
st = RandStream('mt19937ar','Seed',216);
w = chol(Q,'lower')*randn(st,2,N-1);
v = sqrt(R)*randn(st,1,N);
names = ["自由运行"; "只校频"; "校频并校时"];
% u(k) = -g_theta*thetaHat(k) - g_f*fHat(k)，单位 ps/s
G = [0 0; 0 0.35; 0.025 0.35];
runs = struct([]);
scores = table;
for j = 1:size(G,1)
    x = zeros(2,N); x(:,1) = [1200;15];
    est = zeros(2,N); est(:,1) = [x(1,1)+v(1);0];
    P = diag([R,100]);
    u = zeros(1,N-1);
    for k = 1:N-1
        u(k) = min(20,max(-20,-G(j,:)*est(:,k)));
        x(:,k+1) = A*x(:,k) + B*u(k) + w(:,k);
        xp = A*est(:,k) + B*u(k);
        Pp = A*P*A' + Q;
        K = Pp*C'/(C*Pp*C'+R);
        y = C*x(:,k+1) + v(k+1);
        est(:,k+1) = xp + K*(y-C*xp);
        J = eye(2)-K*C;
        P = J*Pp*J' + K*R*K';
    end
    runs(j).truth = x;
    runs(j).estimate = est;
    runs(j).control = u;
    idx = 101:N;
    item = table(names(j),mean(x(1,idx)),sqrt(mean(x(1,idx).^2)), ...
        sqrt(mean(x(2,idx).^2)),sqrt(mean(u(100:end).^2)), ...
        'VariableNames',{'Mode','Mean_ps','OffsetRMS_ps','RateRMS_ps_s','CommandRMS_ps_s'});
    scores = [scores; item]; %#ok<AGROW>
end
if showPlot
    figure('Name','理想驯服仿真','Color','w','Position',[100 100 920 620]);
    t = (0:N-1)*T;
    tiledlayout(2,1,'TileSpacing','compact');
    labels = ["真实钟差 (ps)","真实变化率 (ps/s)"];
    for row = 1:2
        nexttile; hold on;
        for j = 2:3
            plot(t,runs(j).truth(row,:),'LineWidth',1.3);
        end
        ylabel(labels(row)); grid on; xlim([0 300]);
        if row==1
            title('相同噪声下的两种反馈策略（前 300 秒）');
            legend(names(2:3),'Location','east');
        else
            xlabel('时间 (s)');
        end
        set(gca,'FontSize',12);
    end
end
end
