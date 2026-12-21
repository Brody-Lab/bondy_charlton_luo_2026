function [params, tl_mean] = fitTrilinear(t, curves)
% Fit a Trilinear to each row of curves (e.g. the column means of each bootstrap resample).
% The fit to the mean curve gives the starting point of the fit to each row.

% t: (1, M) time axis; curves: (N, M)
% params: (N, 6), [m1 m2 m3 x1 x2 y0] of each row; tl_mean: Trilinear fit to the mean curve

tl_mean = Trilinear.fit(t, mean(curves, 1));
mp      = tl_mean.asVector();             % [m1 m2 m3 x1 x2 y0]
N       = size(curves, 1);
params  = nan(N, 6);
parfor i = 1:N
    tl = Trilinear.fit(t, curves(i, :), ...
        'm10', mp(1), 'm20', mp(2), 'm30', mp(3), ...
        'x10', mp(4), 'x20', mp(5), 'y00', mp(6));
    params(i, :) = tl.asVector();
end
end
