function [lags, noiseFloor] = selectLags(corr_mat, delta_clicks, DV, time_clicks, time_DV, useUnion)
% Select the lags (diagonals of the correlation matrix) used in the column mean.
% Using click times before nTc: the longest run of lags whose diagonal-mean lower 95% CI
% is above the acausal noise floor (diagonalMean, colMeanPixels).
% If useUnion, the same rule is also applied to click times at or after nTc (with its
% own noise floor) and the two lag sets are combined (any gap between them is kept).

% lags: in units of click time - DV time (<= 0)
% noiseFloor: noise floor of the pre-nTc pass

bef = time_clicks < 0;
[~, offsets, lower] = diagonalMean(delta_clicks(:,bef), DV, time_clicks(bef), time_DV);
[lags, ~, noiseFloor] = colMeanPixels(corr_mat(:,bef), lower, time_clicks(bef), time_DV, offsets);
if useUnion
    aft = ~bef;
    [~, offsets, lower] = diagonalMean(delta_clicks(:,aft), DV, time_clicks(aft), time_DV);
    lags_aft = colMeanPixels(corr_mat(:,aft), lower, time_clicks(aft), time_DV, offsets);
    lags = union(round(lags,2), round(lags_aft,2));
end
end
