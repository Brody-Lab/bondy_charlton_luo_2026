function [col_mean, fold_lags] = cvColMean(delta_clicks, DV, sess_idx, gamma, time_clicks, time_DV, params)
% Cross-validated column means (lagMode 'union_cv').
% Trials are split into params.nfold folds at random within each session x gamma group.
% For each fold, the lags are selected (selectLags, union rule) on the other folds, and
% the column means are computed from the held-out fold only. The fold curves are
% combined, weighted by the number of held-out trials with clicks at each time.
% Bootstrap: lags stay fixed per fold. Each resample draws one set of sessions, shared
% by all folds (as in hierarchical_bootstrp_samples), then resamples trials within
% those sessions in each fold.

% col_mean: (params.nboot, ntimes_click); fold_lags: (1, params.nfold) cell of lag sets

nfold = params.nfold;
nt = numel(time_clicks);

% assign folds
rng(params.cv_seed, 'twister');
fold = zeros(size(sess_idx));
G = findgroups(sess_idx, gamma);
for g = 1:max(G)
    ix = find(G == g);
    ix = ix(randperm(numel(ix)));
    fold(ix) = mod((0:numel(ix)-1)' + randi(nfold) - 1, nfold) + 1; % balanced, random start
end

% select lags on the training folds
fold_lags = cell(1, nfold);
for k = 1:nfold
    train = fold ~= k;
    corr_mat = corrMatrix(delta_clicks(train,:), DV(train,:));
    fold_lags{k} = selectLags(corr_mat, delta_clicks(train,:), DV(train,:), time_clicks, time_DV, true);
end

% bootstrap the held-out column means
sessions = unique(sess_idx);
ns = numel(sessions);
rng(1, 'twister');
boot_sessions = randi(ns, [params.nboot, ns])'; % sessions included in each resample
col_mean = NaN(params.nboot, nt);
for b = 1:params.nboot
    fold_mean = NaN(nfold, nt);
    n = zeros(nfold, nt);
    for k = 1:nfold
        trials = find(fold == k);
        s = boot_sessions(ceil(rand(numel(trials),1)*ns), b); % session of each resampled trial
        samp = zeros(size(trials));
        for i = unique(s)'
            pool = trials(sess_idx(trials) == sessions(i));
            samp(s == i) = pool(ceil(rand(sum(s == i),1)*numel(pool)));
        end
        fold_mean(k,:) = colMean(delta_clicks(samp,:), DV(samp,:), time_clicks, time_DV, fold_lags{k});
        n(k,:) = sum(~isnan(delta_clicks(samp,:)), 1);
    end
    n(isnan(fold_mean)) = 0;
    fold_mean(isnan(fold_mean)) = 0;
    col_mean(b,:) = sum(fold_mean .* n, 1) ./ sum(n, 1); % NaN where no fold has a value
end
end
