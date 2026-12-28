function [scores,curves] = clock_sweep(showPlot)
% 第 07 章。每个随机种子下，五组滤波参数共享同一真值和同一测量。
if nargin==0, showPlot = true; end
q = [0.1;1;10;1;1];
sigma = [60;60;60;20;180];
nRuns = 30;
N = 1000;
idx = 101:N;
[~,Qtrue] = clock_model(1,1);
err = zeros(numel(q),nRuns,3);
for run = 1:nRuns
    st = RandStream('mt19937ar','Seed',100+run);
    w = chol(Qtrue,'lower')*randn(st,2,N-1);
    rate = 10 + [0 cumsum(w(2,:))];
    phase = [0 cumsum(rate(1:end-1)+w(1,:))];
    y = phase + 60*randn(st,1,N);
    for j = 1:numel(q)
        f = clock_filter(y,1,q(j),sigma(j));
        err(j,run,1) = sqrt(mean((f.X(1,idx)-phase(idx)).^2));
        err(j,run,2) = sqrt(mean((f.X(2,idx)-rate(idx)).^2));
        err(j,run,3) = mean(f.nis(idx));
    end
end
% 第二个实验隔离动态响应。t=500 s 后，真值变化率从 0 跳到 20 ps/s。
t = 0:700;
y = 20*max(t-500,0);
curves = zeros(numel(q),numel(t));
delay = nan(size(q));
for j = 1:numel(q)
    f = clock_filter(y,1,q(j),sigma(j));
    curves(j,:) = f.X(2,:);
    first = find(t>=500 & curves(j,:)>=18,1);
    if ~isempty(first), delay(j)=t(first)-500; end
end
scores = table(q,sigma,mean(err(:,:,1),2),mean(err(:,:,2),2), ...
    mean(err(:,:,3),2),delay,'VariableNames', ...
    {'q','Sigma_ps','OffsetRMSE_ps','RateRMSE_ps_s','MeanNIS','First90_s'});
if showPlot
    figure('Name','变化率阶跃','Color','w','Position',[100 100 920 460]);
    plot(t-500,curves(1:3,:).','LineWidth',1.6); hold on;
    stairs(t-500,20*double(t>=500),'k--','LineWidth',1.3);
    grid on; xlim([-5 90]); ylim([-2 26]);
    xlabel('阶跃后时间 (s)'); ylabel('钟差变化率 (ps/s)');
    title('相同的变化率阶跃，不同的过程噪声假设');
    legend('q = 0.1','q = 1','q = 10','真值','Location','southeast');
    set(gca,'FontSize',12);
end
end
