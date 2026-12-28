function clock_plot_stability()
% 第 09 章。两个相互独立的纵轴分别报告频率稳定度和时间稳定度。
s = clock_stability();
a = s(s.Sample=="145848",:);
b = s(s.Sample=="154512",:);
figure('Name','原始观测稳定度','Color','w','Position',[80 100 980 440]);
tiledlayout(1,2,'TileSpacing','compact');
for k = 1:2
    nexttile;
    if k==1
        vals = [a.OADEV b.OADEV]; label = 'OADEV';
        titleText = '重叠 Allan 偏差';
    else
        vals = [a.TDEV_ps b.TDEV_ps]; label = 'TDEV (ps)';
        titleText = '时间偏差';
    end
    loglog(a.Tau_s,vals(:,1),'-o',b.Tau_s,vals(:,2),'-s','LineWidth',1.5);
    grid on; xlim([0.85 640]); xticks([1 10 100 500]);
    ylabel(label); xlabel('平均时间 (s)'); title(titleText);
    legend('145848','154512','Location','southwest');
    set(gca,'FontSize',11);
end
end
