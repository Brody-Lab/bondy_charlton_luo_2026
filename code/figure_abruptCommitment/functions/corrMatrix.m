function [corr_mat, corr_num] = corrMatrix(delta_clicks, DV)
% Correlation across trials between DV at each time (rows) and delta clicks at each
% time (columns), using the trials with data at both times.

% delta_clicks: (ntrials, ntimes_click); DV: (ntrials, ntimes_DV)
% corr_mat: (ntimes_DV, ntimes_click); corr_num: number of trials in each pixel

corr_mat = NaN(size(DV,2), size(delta_clicks,2));
corr_num = zeros(size(DV,2), size(delta_clicks,2));
for j = 1:size(delta_clicks,2)
    for i = 1:size(DV,2)
        idx = ~isnan(DV(:,i)) & ~isnan(delta_clicks(:,j));
        if any(idx)
            corr_mat(i,j) = corr(DV(idx,i), delta_clicks(idx,j));
            corr_num(i,j) = sum(idx);
        end
    end
end
end
