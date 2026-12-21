function rho = residualcorrelation(x1,x2,g,varargin)
%{
residual linear correlation

ARGUMENT
-`x1`: vector specifying the value of the samples in the first dimension
-`x2`: vector specifying the value of the samples in the second dimension
-`group`: vector specifying the index of the group of each sample.

RETURN
-`rho`: a residual correlation
%}
validateattributes(x1,{'numeric'},{'vector'})
validateattributes(x2,{'numeric'},{'vector'})
validateattributes(g,{'numeric'},{'vector', 'positive', 'integer'})
assert(numel(x1)==numel(x2))
assert(numel(x2)==numel(g))
P=inputParser;
P.addParameter('nshuffle', 100, ...
    @(x) validateattributes(x,{'numeric',}, {'scalar', 'positive', 'integer'}));
P.parse(varargin{:});
P=P.Results;
nsamples = numel(x1);
ngroups = max(unique(g));
rhorand = nan(P.nshuffle,1);
for i = 1:P.nshuffle
    [shuffledindices1, shuffledindices2] = deal(nan(nsamples,1));
    for j = 1:ngroups
        indices_this_group = find(g==j);
        randomized_for_1 = indices_this_group(randperm(numel(indices_this_group)));
        randomized_for_2 = indices_this_group(randperm(numel(indices_this_group)));
        shuffledindices1(indices_this_group) = randomized_for_1;
        shuffledindices2(indices_this_group) = randomized_for_2;
    end
    rhorand(i) = corr(x1(shuffledindices1), vertcat(x2(shuffledindices2)));
end
rho = corr(x1,x2) - mean(rhorand);