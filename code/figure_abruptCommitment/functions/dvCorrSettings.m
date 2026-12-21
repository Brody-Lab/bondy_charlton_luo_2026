function [params, sessions] = dvCorrSettings()
% Settings of the click-DV correlation analysis (Fig 7j-m), shared by the scripts that run it.

% params: settings read by alignToNTc and clickDVCorr
% sessions: (nsessions, 1) recording sessions

sessions = ["A324_2023_07_19a";
    "A324_2023_07_20";
    "A324_2023_07_21";
    "A324_2023_07_22";
    "A324_2023_07_23";
    "A324_2023_07_24";
    "A324_2023_07_25";
    "A327_2023_08_31";
    "A327_2023_09_01";
    "A327_2023_09_02";
    "A327_2023_09_03";
    "A327_2023_09_04";
    "A327_2023_09_08";
    "C211_2023_12_14";
    "C211_2023_12_17";
    "C211_2023_12_18";
    "C211_2023_12_19";
    "C211_2023_12_30";
    "C211_2023_12_31"];

% which DV, and which nTc it is aligned to
params.region_i = "M1"; % region whose DV is used; "" if each file holds a single DV (e.g. one pooled across regions)
params.nTc_source = 'loo'; % 'loo': nTc from all regions except params.region_i (files in params.nTc_Loo_path);
                           % or a field of Trials.stateTimes, e.g. 'committime_s_M1' (nTc from M1 alone)
params.nTc_Loo_path = "C:\github\UberPhys\kaiyue\nTc_Loo_0314\";
% time relative to nTc
params.thre_clicks_bef = -0.4;
params.thre_clicks_aft = 0.3;
params.thre_DV_bef = -0.4;
params.thre_DV_aft = 0.6;
params.offset=0;
params.nboot=300;
params.thre_trial = 1200; % sets only where the curves in Fig 7j (top) end; the column means (Fig 7k-m) use no trial threshold
params.nfold = 5; % cross-validation folds ('union_cv')
params.cv_seed = 101; % random seed for the fold assignment ('union_cv')
end
