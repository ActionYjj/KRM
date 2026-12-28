function result = clock_stability(x_ps,T,mList)
% 第 09 章。输入等间隔、无缺测的钟差 (ps)，返回重叠 Allan 偏差和时间偏差。
% 无参数调用时，计算两份样本的原始观测通道。
if nargin==0
    result = table;
    for id = ["145848","154512"]
        d = clock_sample(id);
        tab = clock_stability(d.raw_ps,1,[1 2 5 10 20 50 100 200 500]);
        tab = addvars(tab,repmat(id,height(tab),1),'Before',1,'NewVariableNames','Sample');
        result = [result; tab]; %#ok<AGROW>
    end
    return
end
validateattributes(x_ps,{'numeric'},{'vector','real','finite','nonempty'});
validateattributes(T,{'numeric'},{'real','scalar','positive','finite'});
validateattributes(mList,{'numeric'},{'vector','real','positive','integer','nonempty','finite'});
x = double(x_ps(:))*1e-12;  % 先从 ps 转到 s，OADEV 为无量纲
n = numel(x);
mList = double(mList(:));
assert(all(3*mList<=n),'每个 m 至少需要 3m 个相位样本才能同时计算 TDEV。');
tau = mList*T;
oa = zeros(size(tau)); md = oa;
for j = 1:numel(mList)
    m = mList(j);
    d2 = x(1+2*m:end)-2*x(1+m:end-m)+x(1:end-2*m);
    oa(j) = sqrt(mean(d2.^2)/2)/tau(j);
    averaged = conv(d2,ones(m,1)/m,'valid');
    md(j) = sqrt(mean(averaged.^2)/2)/tau(j);
end
td_ps = 1e12*tau.*md/sqrt(3);
result = table(tau,oa,md,td_ps,n-2*mList,n-3*mList+1,'VariableNames', ...
    {'Tau_s','OADEV','MDEV','TDEV_ps','PairsOA','TermsTD'});
end
