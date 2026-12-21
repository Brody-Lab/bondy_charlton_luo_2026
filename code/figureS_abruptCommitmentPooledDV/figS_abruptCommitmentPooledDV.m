% Supplementary figure: Fig 7k-m for dmFC, M1, ADS and a DV decoded from the pooled
% neurons of the seven other regions (S1, mPFC, TS, MGB, HPC, NAc, BLA+).
% The analysis and the panels are those of Fig 7 (code/figure_abruptCommitment):
%   - dmFC, M1, ADS: as in Fig 7 (each region's DV, aligned to the nTc from all other regions)
%   - pooled DV: aligned to the nTc from M1 alone
% Takes about 5 minutes.
fig_path = fileparts(which(mfilename));
addpath(fullfile(fig_path,'..','figure_abruptCommitment','functions'), ...
        fullfile(fig_path,'..','figure_abruptCommitment','trilinear_fits'));
[params, path] = dvCorrSettings;
lagMode = 'union_cv';
clear res rows

% dmFC, M1, ADS: the DVs of Fig 7 (see make_dv_corr_data_fig_abruptCommitment.m)
clear data
for i=1:numel(path)
    data{i} = load("D:\DVs_latest\" + path(i) + "_DVs.mat");
end
top = ["dmFC","M1","ADS"];
params.nTc_source = 'loo';
for r=1:numel(top)
    params.region_i = top(r);
    res(r) = clickDVCorr(data,path,params,lagMode);
    c = uberphys.get_brain_region_colors(top(r));
    rows(r).label = top(r);
    rows(r).color = c(1:3);
end

% pooled DV: one DV per session, from cluster DV run 2026_12_17_12_06_44
%   /jukebox/brody/abondy/UberPhys/DVs/2026_12_17_12_06_44/<session>_DVs.mat
% (made with DV.calculate_dvs_batch, UberPhys repo, with 'by_region',false,
%  'regions',["S1","mPFC","TS","MGB","HPC","NAc","BLA"],'by_hemisphere',false,'causal',true,'frozen',false).
clear data
for i=1:numel(path)
    data{i} = load("X:\abondy\UberPhys\DVs\2026_12_17_12_06_44\" + path(i) + "_DVs.mat");
end
params.region_i = ""; % each file holds a single DV
params.nTc_source = 'committime_s_M1'; % nTc from M1 alone
r = numel(top)+1;
res(r) = clickDVCorr(data,path,params,lagMode);
rows(r).label = "Pooled";
rows(r).color = [0.45 0.2 0.65]; % ADS is near-black, so the pooled DV gets its own color

% trilinear fits
x = res(1).click_times;
for r=1:numel(rows)
    rows(r).col_mean = res(r).col_mean;
    [rows(r).tri_params, rows(r).tl_mean] = fitTrilinear(x, res(r).col_mean);
end

% panels, as Fig 7k, l, m
plotColMeans(rows,x);
common.savefig(gcf,fullfile(fig_path,'figS_abruptCommitmentPooledDV_k'));
stats = plotBeforeAfter(rows,x);
common.savefig(gcf,fullfile(fig_path,'figS_abruptCommitmentPooledDV_l'));
drop_stats = plot_trilinear_summary(rows);
common.savefig(gcf,fullfile(fig_path,'figS_abruptCommitmentPooledDV_m'));

% before and after nTc, reduction, p-values, drop time and drop duration of each row
stats = [stats drop_stats(:,2:end)];
stats.n_trials = [res.n_trials]';
disp(stats);
writetable(stats,fullfile(strrep(fig_path,'code','plots'),'figS_abruptCommitmentPooledDV_stats.csv'));
