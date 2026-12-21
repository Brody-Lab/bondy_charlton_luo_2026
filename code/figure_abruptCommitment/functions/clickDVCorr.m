function out = clickDVCorr(data, sessions, params, lagMode)
% Click-DV correlation analysis for one DV (Fig 7j-m): the correlation between the click
% difference at each time and the DV at each time, both aligned to nTc, and its column
% mean at each click time for each hierarchical bootstrap resample.

% data, sessions, params: see alignToNTc and dvCorrSettings
% lagMode: the lags (diagonals of the correlation matrix) included in the column means
%   'manuscript': selected on click times before nTc (the version in the Cell manuscript)
%   'union':      selected before nTc and, separately, after nTc; the union of the two
%                 (gives the same lags as 'manuscript' in every region)
%   'union_cv':   'union' with cross-validation: lags selected on the training folds,
%                 column means computed from the held-out trials
% out.col_mean: (params.nboot, ntimes_click)
% out.lags: the lags used; for 'union_cv', a (1, params.nfold) cell with the lags of each fold

[delta_clicks, DV, sess_idx, gamma] = alignToNTc(data, sessions, params);
time_clicks = round(params.thre_clicks_bef:0.05:params.thre_clicks_aft,3)+params.offset;
time_DV = round(params.thre_DV_bef:0.05:params.thre_DV_aft,3)+params.offset;

% the whole correlation matrix and the number of trials in each pixel
[corr_mat, corr_num] = corrMatrix(delta_clicks, DV);

% Correlation as a function of DV time after the click, one curve per click time (Fig 7j, top)
% For each click time, the first DV time with fewer than params.thre_trial trials
isAboveThre = corr_num >= params.thre_trial; % (ntimes_DV, ntimes_click)
pixBelowThre = findFirstZeroVec(isAboveThre); % (1, ntimes_click)
% every curve ends at the same DV time: the latest of those per-click-time cutoffs
pixBelowThre = ones(size(pixBelowThre))*max(pixBelowThre);
% maximum length of all the curves
maxLength = max(pixBelowThre - (1:length(time_clicks)));
src_times = 0:0.05:0.05*maxLength;
src = NaN(numel(src_times),length(time_clicks));
for j = 1:length(time_clicks)
    endPixel = pixBelowThre(j)-1;
    src(1:(endPixel-j+1),j) = corr_mat(j:endPixel,j);
end

% Column mean at each click time, for each hierarchical bootstrap resample
if strcmp(lagMode, 'union_cv')
    [col_mean, lags] = cvColMean(delta_clicks, DV, sess_idx, gamma, time_clicks, time_DV, params);
else
    lags = selectLags(corr_mat, delta_clicks, DV, time_clicks, time_DV, strcmp(lagMode,'union'));
    rng(1);
    idx = hierarchical_bootstrp_samples(params.nboot,sess_idx);
    col_mean = NaN(params.nboot, numel(time_clicks));
    for i=1:params.nboot
        col_mean(i,:) = colMean(delta_clicks(idx(:,i),:), DV(idx(:,i),:), time_clicks, time_DV, lags);
    end
end

out.click_times = time_clicks;
out.dv_times = time_DV;
out.corr_mat = corr_mat;
out.corr_num = corr_num;
out.src = src;
out.src_times = src_times;
out.col_mean = col_mean;
out.lagMode = lagMode;
out.lags = lags;
out.n_sessions = numel(unique(sess_idx));
out.n_trials = numel(sess_idx);
end


function row_idx = findFirstZeroVec(isInclude)
    [m, n] = size(isInclude);
    
    [rows, cols] = meshgrid(1:m, 1:n);
    mask = (rows' >= cols') & (isInclude == 0);
    
    row_idx = linspace(m, m, n);
    for j = 1:n
        first = find(mask(:,j), 1, 'first');
        if ~isempty(first)
            row_idx(j) = first;
        end
    end
end
