function col_mean = colMean(delta_clicks, DV, time_clicks, time_DV, lags)
% Column mean (Fig 7k): for each click time, the pooled correlation (mean_corr) between
% the clicks at that time and the DV at the times set by the selected lags.

% lags: in units of click time - DV time
% col_mean: (1, ntimes_click); NaN where no DV time matches

col_mean = NaN(1, numel(time_clicks));
for j = 1:numel(time_clicks)
    idx_i = find(ismember(round(time_clicks(j) - time_DV, 3), round(lags, 3)));
    if ~isempty(idx_i)
        col_mean(j) = mean_corr(delta_clicks, DV, repmat(j, size(idx_i)), idx_i);
    end
end
end
