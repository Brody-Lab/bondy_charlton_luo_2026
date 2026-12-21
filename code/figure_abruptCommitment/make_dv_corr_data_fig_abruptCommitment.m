% Click-DV correlation analysis for each brain region (data for Fig 7j-m).
% Makes `output` (one entry per region, see clickDVCorr) and `regions`;
% trilinear_fits.m and dv_corr_plots.m use them.
addpath(fullfile(fileparts(mfilename('fullpath')),'functions'));
[params, path] = dvCorrSettings;

clear data output
% D:\DVs_latest is a local copy of the cluster DV run 2026_03_19_10_15_00:
%   /jukebox/brody/abondy/UberPhys/DVs/2026_03_19_10_15_00/<session>_DVs.mat
% (made with DV.calculate_dvs_batch, UberPhys repo, with 'by_hemisphere',false,'causal',true,'frozen',false).
for i=1:numel(path)
    data{i} = load("D:\DVs_latest\" + path(i) + "_DVs.mat");
end

% lags included in the column means (Fig 7k-m): 'manuscript', 'union' or 'union_cv' (see clickDVCorr)
if ~exist('lagMode','var')
    lagMode = 'union_cv';
end

% each region's DV, aligned to the nTc from all the other regions
regions = DV.get_brain_regions;
params.nTc_source = 'loo';
r=0;
for region = regions
    r=r+1;
    params.region_i = region;
    output(r) = clickDVCorr(data,path,params,lagMode);
end
