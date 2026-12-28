function scores = clock_replay()
% 第 08、10、11 章。与 web/回放算法.js 使用相同的演示参数。
% 先预测后读数。用第 101 至 2000 个测量点评分。
scores = table;
names = ["FILT上一拍","二状态","二状态+控制","三状态+控制", ...
         "二状态+控制+自适应R","三状态+控制+自适应R"];
for id = ["145848","154512"]
    d = clock_sample(id);
    y = d.raw_ps.';
    idx = 101:numel(y);
    code = d.D.' + (d.P.'-50000000)/2500000;
    c = code(1);
    dv = zeros(size(y));
    for k = 2:numel(y)
        dc = 0.25*(code(k-1)-c);    % 只使用上一行命令
        c = c + dc;
        dv(k) = -16*dc;            % 演示响应，尚无独立硬件回执验证
    end
    for j = 1:numel(names)
        if j==1
            r = y(idx)-d.filt_ps(idx-1).';
            nis = NaN;
        else
            f = clock_filter(y,1,1,60,DeltaF=dv*(j>=3), ...
                ThreeState=ismember(j,[4 6]),Adaptive=(j>=5));
            r = f.r(idx);
            nis = mean(f.nis(idx));
        end
        b = r-mean(r);
        rho = sum(b(1:end-1).*b(2:end))/sum(b.^2);
        item = table(id,names(j),sqrt(mean(r.^2)),mean(abs(r)),rho,nis, ...
            'VariableNames',{'Sample','Model','RMSE_ps','MAE_ps','Rho1','MeanNIS'});
        scores = [scores; item]; %#ok<AGROW>
    end
end
end
