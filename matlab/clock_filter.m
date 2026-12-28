function out = clock_filter(y,T,q,sigma,opt)
% 第 07 至 11 章。y 是等间隔的原始钟差，单位 ps。
% DeltaF(k) 表示上一采样区间已生效的变化率增量，单位 ps/s。
arguments
    y (1,:) double {mustBeReal,mustBeFinite,mustBeNonempty}
    T (1,1) double {mustBeFinite,mustBePositive}
    q (1,1) double {mustBeFinite,mustBeNonnegative}
    sigma (1,1) double {mustBeFinite,mustBePositive}
    opt.DeltaF (1,:) double {mustBeReal,mustBeFinite} = []
    opt.ThreeState (1,1) logical = false
    opt.DriftNoise (1,1) double {mustBeFinite,mustBeNonnegative} = 0.01
    opt.Adaptive (1,1) logical = false
end
N = numel(y);
dv = opt.DeltaF;
if isempty(dv), dv = zeros(1,N); end
assert(numel(dv)==N && dv(1)==0,'DeltaF 须和 y 等长，首项为 0。');
R0 = sigma^2;
R = R0;
if opt.ThreeState
    [A,Q] = clock_model(T,q,opt.DriftNoise);
    P = diag([R0,100,0.01]);
else
    [A,Q] = clock_model(T,q);
    P = diag([R0,100]);
end
n = size(A,1);
C = [1 zeros(1,n-1)];
B = [T/2;1;zeros(n-2,1)];    % 假设变化率在一个区间中线性变化
X = zeros(n,N);
X(1,1) = y(1);
pred = nan(1,N); r = pred; S = pred; P11 = pred;
gain = nan(n,N); Rused = R0*ones(1,N);
for k = 2:N
    xp = A*X(:,k-1) + B*dv(k);
    Pp = A*P*A' + Q;
    pred(k) = C*xp;
    r(k) = y(k) - pred(k);
    P11(k) = Pp(1,1);
    Rused(k) = R;
    S(k) = C*Pp*C' + R;
    K = Pp*C'/S(k);
    gain(:,k) = K;
    X(:,k) = xp + K*r(k);
    J = eye(n)-K*C;
    P = J*Pp*J' + K*R*K';
    % 本次新息仅能调整下一拍的 R。第 1 点用于初始化，没有新息。
    if opt.Adaptive && k >= 65
        idx = k-63:k;
        candidate = var(r(idx),0) - mean(P11(idx));
        R = 0.95*R + 0.05*min(4*R0,max(0.25*R0,candidate));
    end
end
out = struct('X',X,'pred',pred,'r',r,'S',S,'K',gain,'R',Rused,'nis',r.^2./S);
end
