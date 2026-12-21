# Legend

**Figure S. Psychometric functions for residual click differences either after or before nTc**

(A) Psychometric function for the post-nTc residual click difference ($N$ = 3,844 trials). Here, nTc was inferred from spikes across all recorded brain regions. The residual is the observed minus the expected right-minus-left click count between nTc and stimulus offset. Error bars in (A-C) show 95% binomial confidence intervals.

(B) Psychometric function for the pre-nTc residual click difference on the same trials as in (A).

(C) Psychometric function for the post-mock-nTc residual click difference on trials without a detected nTc ($N$ = 2,090 trials). We assigned a mock nTc using the median latency from the stereoclick to detected nTc on trials from the same recording session with the same signed $\gamma$.

(D) Logistic regression weights for the residual click differences in (A-C), in log odds of choosing right per click. Orange, black, and gray bars show the post-nTc, pre-nTc, and post-mock-nTc weights, respectively. Error bars show 95% bootstrap confidence intervals.

(E) Logistic regression weights as in (D), with nTc inferred separately for each brain region. M1 (3,890 Post- or pre-nTc trials / 2,187 post-mock-nTc trials), dmFC (2,703 / 2,416), mPFC (1,797 / 2,524), MGB (2,127 / 3,240), ADS (2,940 / 2,575), TS (1,509 / 2,197), NAc (902 / 1,381), BLA+ (700 / 1,438)HPC (1,264 / 1,904), and S1 (1,110 / 1,230).

# STAR Methods

## Post-nTc psychometric functions

For each trial and time window, we calculated the residual click difference by subtracting the expected right-minus-left click count from the observed count. The expected difference was

$$
\Delta_{\mathrm{expected}} = 40\,T\,\tanh(\gamma/2),
$$

where $T$ is the duration of the window in seconds, 40 clicks/s is the combined click rate, and $\gamma$ is the log ratio of the right and left click rates used to generate the stimulus on each trial. The pre-nTc window ran from the stereoclick to nTc, and the post-nTc window ran from nTc to stimulus offset. Both analyses used the same trials with a detected nTc before stimulus offset, allowing us to test whether choice can be predicted by residual clicks before nTc in the same trials used for the post-nTc analysis.

The influence of the residual click difference on choice was quantified using a logistic regression with an intercept and a single coefficient for the trial-level residual. We fit the model separately for each condition using iteratively reweighted least squares and computed 95% bias-corrected and accelerated confidence intervals from 1,000 bootstrap resamples of the trials for each fit.

As a positive control, we asked whether late clicks predicted choice on trials without a detected nTc. For each such trial, we assigned a mock nTc at the median latency from the stereoclick to detected nTc for trials from the same recording session with the same  $\gamma$. Trials on which the mock nTc occurred after stimulus offset were excluded.

# Figure generation

- Place the 19 MATLAB files containing `Cells` in `data/raw/`.
- Add the repository's `code/` directory to the MATLAB search path so the `+PBups` and `+UBT` packages are available.
- Open and run `code/figureS_post_nTc_psychometric/main.m` from the MATLAB R2025b Editor with Statistics and Machine Learning Toolbox and Parallel Computing Toolbox available. The script exports one PDF per nTc definition.
