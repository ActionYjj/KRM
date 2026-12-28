function clock_checks()
% 在 matlab 目录执行 clock_checks。只读测试，无图形、无硬件、无需 trackingKF。
% 将新结果与 reports 中的教学基线逐项对照。
[A1,Q1] = clock_model(1,1);
[A2,Q2] = clock_model(2,1);
assert(norm(A2-A1^2,'fro')<1e-12);
assert(norm(Q2-A1*Q1*A1'-Q1,'fro')<1e-12);
[A,Q] = clock_model(0.5,1,0.01);
[Ad,Qd] = clock_model(1,1,0.01);
assert(norm(Ad-A^2,'fro')<1e-12 && norm(Qd-A*Q*A'-Q,'fro')<1e-12);
assert(min(eig(Q))>0 && min(eig(Q1))>0);

% 序列前缀不随未来观测而改变。突变只可影响本拍校正及后续预测。
d = clock_sample("145848");
y = d.raw_ps.';
a = clock_filter(y,1,1,60,Adaptive=true,ThreeState=true);
y(200:end) = y(200:end)+1000;
b = clock_filter(y,1,1,60,Adaptive=true,ThreeState=true);
assert(isequal(a.X(:,1:199),b.X(:,1:199)));
assert(isequaln(a.pred(1:200),b.pred(1:200)));
assert(isequal(a.R(1:200),b.R(1:200)));
assert(all(a.R(1:65)==3600) && all(a.R>=900 & a.R<=14400));
assert(isnan(a.r(1)) && a.r(2)==-24);

% 相位线性时稳定度为零。二次相位的二阶差分可直接手算。
s = clock_stability(1000+5*(0:999),1,[1 10 100]);
assert(max(abs(s.TDEV_ps))<1e-9);
s = clock_stability([0 1 4 9 16 25],1,2);
assert(abs(s.TDEV_ps-8/sqrt(6))<1e-12);
assert(abs(s.OADEV-8e-12/sqrt(2)/2)<1e-24 && s.TermsTD==1);
s = clock_stability();
assert(all(s.OADEV(s.Tau_s==1)==s.MDEV(s.Tau_s==1)));
checkReport(s,'stability.csv',3);
r = clock_replay();
checkReport(r,'replay.csv',3);
checkReport(clock_sweep(false),'sweep.csv',1);
[f,runs] = clock_feedback(false);
assert(all(abs(runs(3).control)<=20));
checkReport(f,'feedback.csv',2);
disp('KRM: clock_checks passed')
end

function checkReport(actual,name,firstNumeric)
path = fullfile(fileparts(mfilename('fullpath')),'..','reports',name);
expected = readtable(path,'TextType','string','Encoding','UTF-8');
assert(isequal(size(actual),size(expected)) && ...
    isequal(actual.Properties.VariableNames,expected.Properties.VariableNames));
for j = 1:firstNumeric-1
    assert(isequal(string(actual{:,j}),string(expected{:,j})));
end
a = actual{:,firstNumeric:end};
b = expected{:,firstNumeric:end};
assert(isequal(isnan(a),isnan(b)));
idx = ~isnan(b);
assert(all(abs(a(idx)-b(idx))<=1e-8*max(abs(b(idx)),1e-16)), ...
    '结果与 %s 不一致，请检查采样、参数、随机种子或代码。',name);
end
