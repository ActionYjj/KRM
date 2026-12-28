function [A,Q] = clock_model(T,q,qd)
% 第 06、11 章。q 和 qd 是连续驱动噪声强度的平方根。
% 省略第三个参数时，返回钟差和变化率的二状态模型。
arguments
    T (1,1) double {mustBeFinite,mustBePositive}
    q (1,1) double {mustBeFinite,mustBeNonnegative}
    qd (1,1) double {mustBeFinite,mustBeNonnegative} = 0
end
A = [1 T;0 1];
Q = q^2 * [T^3/3 T^2/2; T^2/2 T];
if nargin == 3
    A = [1 T T^2/2; 0 1 T; 0 0 1];
    Q = blkdiag(Q,0) + qd^2 * [T^5/20 T^4/8 T^3/6; ...
                               T^4/8  T^3/3 T^2/2; ...
                               T^3/6  T^2/2 T];
end
end
