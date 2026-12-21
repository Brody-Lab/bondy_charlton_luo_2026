function slope = logit_slope(x, y)
    model = fitglm(x, y, 'Distribution', 'binomial', 'Link', 'logit');
    slope = model.Coefficients{'x1', 'Estimate'};
end
