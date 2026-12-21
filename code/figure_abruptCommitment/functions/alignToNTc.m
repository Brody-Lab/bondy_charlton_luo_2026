function [delta_clicks_aligned, DV_aligned, sess_idx, gamma_all] = alignToNTc(data, sessions, params)
% For each session: subtract the mean within gamma from the DV and from the binned click
% difference, keep the trials that have an nTc, and align both to nTc. The sessions are
% then concatenated.

% data: (1, nsessions) cell, the loaded <session>_DVs.mat files
% sessions: (nsessions, 1) session names
% params.region_i, params.nTc_source: which DV, and which nTc (see dvCorrSettings)
% delta_clicks_aligned: (ntrials, ntimes_click); DV_aligned: (ntrials, ntimes_DV)
% sess_idx, gamma_all: (ntrials, 1) session number and gamma of each trial

session = repmat(struct(),numel(sessions),1);
for i = 1:numel(sessions)

    res = data{i}.res{1,1};
    % which DV
    if params.region_i == ""
        region_idx = 1;
    else
        region_idx = find([res.region]==params.region_i);
        if isempty(region_idx) % region not recorded in this session
            continue
        end
    end
    % DV: (ntrials, ntimes)
    DV = res(region_idx).log_odds_same_lambda;
    % time points of DV
    time_DV = res(region_idx).bin_params.time_s;
    % gamma: (ntrials,1)
    gamma = res(1).Trials.gamma;
    % first click: (ntrials, 1)
    first_click = res(1).Trials.stateTimes.first_click;
    % nTc: (ntrials, 1)
    if strcmp(params.nTc_source,'loo')
        n = load(params.nTc_Loo_path + sessions(i) + ".mat");
        nTc = n.nTc_Loo([n.nTc_Loo.region]==params.region_i).nTc;
    else
        nTc = res(1).Trials.stateTimes.(params.nTc_source);
    end
    nTc = nTc+params.offset;

    % delta_clicks: (ntrials, ntimes); bin_centers: (1, ntimes)
    [delta_clicks, time_DC] = get_binned_delta_clicks(res(1).Trials, 'interval', [0, 1]);

    % subtract the mean within gamma
    DV_centered = subtractMean(DV, gamma);
    delta_clicks_centered = subtractMean(delta_clicks, gamma);

    % choose trials with valid nTc
    trial_idx = find(~isnan(nTc));
    gamma = gamma(trial_idx,:);
    nTc = nTc(trial_idx);
    first_click = first_click(trial_idx);
    DV_centered = DV_centered(trial_idx,:);
    delta_clicks_centered = delta_clicks_centered(trial_idx,:);

    % realign data
    % the whole aligned matrix
    nTc_fc = nTc - first_click;
    [DV_all_aligned, time_to_nTc] = realign_data_mom(DV_centered, time_DV, nTc_fc);
    delta_clicks_all_aligned = realign_data_mom(delta_clicks_centered, time_DC, nTc_fc);
    time_to_nTc = round(time_to_nTc,3);
    % Column for delta_clicks
    clicks_idx = find(time_to_nTc >= params.thre_clicks_bef & time_to_nTc <= params.thre_clicks_aft);
    session(i).delta_clicks_aligned = delta_clicks_all_aligned(:, clicks_idx);
    % Column for DV
    DV_idx = find(time_to_nTc >= params.thre_DV_bef & time_to_nTc <= params.thre_DV_aft);
    session(i).DV_aligned = DV_all_aligned(:, DV_idx);
    session(i).gamma = gamma;
end

% concatenate the sessions
DV_aligned = [];
delta_clicks_aligned = [];
sess_idx=[];
gamma_all=[];
for i = 1:numel(sessions)
    DV_aligned = [DV_aligned; session(i).DV_aligned];
    delta_clicks_aligned = [delta_clicks_aligned; session(i).delta_clicks_aligned];
    sess_idx = [sess_idx;ones(size(session(i).DV_aligned,1),1)*i];
    gamma_all = [gamma_all; session(i).gamma];
end
end
