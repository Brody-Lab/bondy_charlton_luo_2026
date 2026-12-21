function [Xw, accuracy] = logistic_regression_L1(X,y,varargin)
%{
cross-validated, L1-regularized logistic regression

ARGUMENT
-`X`: design matrix, without the constant. Columns correspond to variables, and rows correspond to
variables
-`y`: Bernoulli observations. The number of elements in y must be the same as those in X

OUTPUT
-`Xw`: cross-validated linear predictor

OPTIONAL ARGUMENT
-kfold: number of cross-validation folds
%}
assert(numel(y)==size(X,1))
assert(all(y==0 | y==1))
P=inputParser;
P.addParameter('kfold', 5, @(x) validateattributes(x,{'numeric',}, {'scalar', 'positive', 'integer'}));
P.parse(varargin{:});
P=P.Results;
nsamples = size(X,1);
cvp = cvpartition(nsamples, 'KFold', P.kfold);
Xw = nan(nsamples,1);
for k = 1:P.kfold
    trainindices = training(cvp,k);
    testindices = test(cvp,k);
    Xtrain = X(trainindices,:);
    ytrain = y(trainindices);
    Xtest = X(testindices,:);
    [B, FitInfo] = lassoglm(Xtrain, ytrain, 'binomial');
    [~,minindex] = min(FitInfo.Deviance);
    Xw(testindices) = FitInfo.Intercept(minindex) + Xtest*B(:, minindex);
end
p = 1./(1+exp(-Xw));
accuracy = mean(1-abs(y-p));