function d = clock_sample(id)
% 只按文件名读取已整理样本，不修改原始 CSV。
arguments
    id (1,1) string {mustBeMember(id,["145848","154512"])}
end
path = fullfile(fileparts(mfilename('fullpath')),'..','data','samples', ...
    "样本_" + id + ".csv");
d = readtable(path);
assert(isequal(d.Properties.VariableNames,{'raw_ps','filt_ps','D','P'}) && ...
    height(d)==2000 && all(isfinite(d{:,:}),'all'),'样本字段、行数或数值异常。');
end
