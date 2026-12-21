clc
clear
[folderpath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
repo_path = fileparts(fileparts(folderpath));

%-----------------------
T = readtable(fullfile(repo_path, 'data/common/nTc.csv'));
list = dir(fullfile(repo_path, 'data/raw/*.mat')); % this where the MAT files are stored 
Trials = cell(numel(list),1);
for i = 1:numel(list)
    load(fullfile(list(i).folder, list(i).name), 'Cells')
    Trials{i} = Cells{1}.Trials; 
    Trials{i}.record_id = list(i).name(1:end-4);
end
recording_ids = cellfun(@(x) string(x.record_id), Trials);
T.recording_id = string(T.recording_id);
for i = 1:numel(Trials)
    Trials{i}.stereoclick_time_s = PBups.get_stereo_click_time(Trials{i});
end
T = T(ismember(T.recording_id, recording_ids),:);

%%
%-------------------
for nTc_type = ["all", ...
                "dmFC", ...
                "mPFC", ...
                "M1", ...
                "MGB", ...
                "ADS", ...
                "TS", ...
                "BLA", ...
                "HPC", ...
                "NAc", ... 
                "S1"]
nTc_col = ['committime_s_' char(nTc_type)];

% Estimate a surrogate latency separately for each session and signed gamma.
nTc_latency_s = T.(nTc_col) - T.stereoclick_time_s;
nTc_latency_s(~isfinite(nTc_latency_s) | nTc_latency_s < 0) = nan;
session_gamma_group = findgroups(T.recording_id, T.gamma);
median_nTc_latency_s = splitapply(@(latency) median(latency, 'omitnan'), ...
    nTc_latency_s, session_gamma_group);
needs_surrogate = isnan(T.(nTc_col)) & isfinite(session_gamma_group);
surrogate_candidate_s = nan(height(T),1);
surrogate_candidate_s(needs_surrogate) = T.stereoclick_time_s(needs_surrogate) + ...
    median_nTc_latency_s(session_gamma_group(needs_surrogate));

T.surrogate_nTc_s = nan(height(T),1);
T.RminusL_post_nTc = nan(height(T),1);
T.RminusL_pre_nTc = nan(height(T),1);
T.post_nTc_residual = nan(height(T),1);
T.pre_nTc_residual = nan(height(T),1);
T.pre_surrogate_residual = nan(height(T),1);
T.post_surrogate_residual = nan(height(T),1);
T.choice = nan(height(T),1);
for i = 1:height(T)
    j = T.recording_id(i) == recording_ids;
    ind = find(T.stereoclick_time_s(i) == Trials{j}.stereoclick_time_s);
    if ~isscalar(ind)
        continue
    end
    clicks_off_s = Trials{j}.stateTimes.clicks_off(ind);
    if isfinite(surrogate_candidate_s(i)) && isfinite(clicks_off_s) && ...
            surrogate_candidate_s(i) <= clicks_off_s
        T.surrogate_nTc_s(i) = surrogate_candidate_s(i);
    end
    if isnan(T.(nTc_col)(i)) && isnan(T.surrogate_nTc_s(i))
        continue
    end

    tL = Trials{j}.leftBups{ind} - Trials{j}.leftBups{ind}(1);
    tR = Trials{j}.rightBups{ind} - Trials{j}.rightBups{ind}(1);
    T.choice(i) = Trials{j}.pokedR(ind);

    if isfinite(T.surrogate_nTc_s(i))
        surrogate_latency_s = T.surrogate_nTc_s(i) - T.stereoclick_time_s(i);
        expected_RminusL_rate = 40 * tanh(Trials{j}.gamma(ind)/2);
        observed_RminusL = sum(tR <= surrogate_latency_s) - sum(tL <= surrogate_latency_s);
        expected_RminusL = surrogate_latency_s * expected_RminusL_rate;
        T.pre_surrogate_residual(i) = observed_RminusL - expected_RminusL;

        post_duration_s = clicks_off_s - T.surrogate_nTc_s(i);
        if post_duration_s > 0
            observed_RminusL = sum(tR > surrogate_latency_s) - sum(tL > surrogate_latency_s);
            expected_RminusL = post_duration_s * expected_RminusL_rate;
            T.post_surrogate_residual(i) = observed_RminusL - expected_RminusL;
        end
    else
        t = T.(nTc_col)(i) - T.stereoclick_time_s(i);
        
        nL = sum(tL > t);
        nR = sum(tR > t);
        T.RminusL_post_nTc(i) = nR-nL;
        
        nL = sum(tL <= t);
        nR = sum(tR <= t);
        T.RminusL_pre_nTc(i) = nR-nL;

        if ~isfinite(clicks_off_s)
            continue
        end

        Dt = clicks_off_s - T.(nTc_col)(i);
        if Dt <= 0
            assert(T.RminusL_post_nTc(i)==0)
        else
            s = Dt *40*tanh(Trials{j}.gamma(ind)/2);
            T.post_nTc_residual(i) = T.RminusL_post_nTc(i) - s;
        end

        Dt = min(T.(nTc_col)(i), clicks_off_s) - T.stereoclick_time_s(i);
        assert(Dt>=0)
        s = Dt *40*tanh(Trials{j}.gamma(ind)/2);
        T.pre_nTc_residual(i) = T.RminusL_pre_nTc(i) - s;
    end
end

sprintf('%s: nTc: N = %i trials; mock-nTc: N = %i trials', ...
        nTc_type, ...
        sum(~isnan(T.post_nTc_residual)), ...
        sum(~isnan(T.post_surrogate_residual)))
%
%---Residual psychometrics and logistic slopes---%

close all

residual_fields = {'post_nTc_residual', 'pre_nTc_residual', 'post_surrogate_residual'};
valid_choice = ismember(T.choice, [0, 1]);
% Compare detected pre- and post-nTc residuals on the same trials.
valid_detected = valid_choice & isfinite(T.pre_nTc_residual) & isfinite(T.post_nTc_residual);
valid_surrogate = valid_choice & isfinite(T.post_surrogate_residual);
valid_masks = [valid_detected, valid_detected, valid_surrogate];
condition_names = {'Post-nTc', 'Pre-nTc', 'Post-surrogate-nTc'};
condition_colors = [0.949019607843137 0.447058823529412 0;
                    0 0 0;
                    0.6 * [1 1 1]];
residual_edges = [-inf, -4:2:4, inf];
n_residual_bins = numel(residual_edges) - 1;
n_conditions = numel(residual_fields);
bootstrap_options = statset('UseParallel', true);
w = nan(1, n_conditions);
w_ci = nan(2, n_conditions);
psychometric_axes = gobjects(1, n_conditions);
x_extent = 0;
y_extent = 0;

figure('Color', 'w', 'Position', [100 100 1450 300])
for i = 1:n_conditions
    resid = T.(residual_fields{i});
    valid = valid_masks(:,i);
    x = resid(valid);
    y = T.choice(valid);
    residual_bin = discretize(x, residual_edges);
    mean_residual = nan(n_residual_bins, 1);
    frac_right_residual = nan(n_residual_bins, 1);
    residual_ci = nan(n_residual_bins, 2);
    for k = 1:n_residual_bins
        in_bin = residual_bin == k;
        if any(in_bin)
            mean_residual(k) = mean(x(in_bin));
            [frac_right_residual(k), residual_ci(k,:)] = binofit(sum(y(in_bin)), nnz(in_bin));
        end
    end

    x_extent = max([x_extent; abs(mean_residual)], [], 'omitnan');
    y_extent = max([y_extent; abs([frac_right_residual; residual_ci(:)] - 0.5)], [], 'omitnan');

    ax = subplot(1, 4, i);
    psychometric_axes(i) = ax;
    UBT.stylizeaxes(ax)
    xline(ax, 0, 'k--')
    yline(ax, 0.5, 'k--')
    plot(mean_residual, frac_right_residual, 'linewidth', 1,'Color', condition_colors(i,:))
    for j = 1:numel(mean_residual)
        plot(mean_residual(j)*[1,1], residual_ci(j,1:2), 'linewidth', 2, 'Color', condition_colors(i,:))
    end
    plot(mean_residual, frac_right_residual, 'o', 'linewidth', 1.5,'markerfaceColor', condition_colors(i,:), 'markeredgecolor', 'w')
    if i == 1
        ylabel(ax, 'Fraction chose \color[rgb]{0.552941176470588,0.0156862745098039,0.686274509803922}R', ...
            'Interpreter', 'tex')
        xlabel(ax, 'Residual (#R - #L clicks)')
    else
        ylabel(' ')
        xlabel(' ')
    end
    title(ax, condition_names{i}, 'color', condition_colors(i,:))

    w(i) = UBT.logit_slope(x, y);
    w_ci(:,i) = bootci(1e3, {@UBT.logit_slope, x, y}, 'Options', bootstrap_options);
end

% Share symmetric limits that cover all three panels' means and intervals.
x_half_span = max(1, ceil(1.05 * x_extent));
y_half_span = min(0.5, max(0.05, ceil(20 * y_extent) / 20));
x_limits = x_half_span * [-1 1];
y_limits = 0.5 + y_half_span * [-1 1];
for i = 1:n_conditions
    ax = psychometric_axes(i);
    xlim(ax, x_limits)
    xticks(ax, [x_limits(1), 0, x_limits(2)])
    ylim(ax, y_limits)
    yticks(ax, [y_limits(1), 0.5, y_limits(2)])
end

ax = subplot(1, 4, 4);
UBT.stylizeaxes
bars = bar(ax, 1:n_conditions, w, 0.6, 'FaceColor', 'flat', 'EdgeColor', 'none');
bars.CData = condition_colors;
yline(ax, 0, 'k:')
for i = 1:n_conditions
    % The white outline keeps the interval visible against dark bars.
    line(ax, [i; i], w_ci(:,i), 'Color', 'w', 'LineWidth', 3.5)
    line(ax, [i; i], w_ci(:,i), 'Color', 'k', 'LineWidth', 1.25)
end
xlim([0.5 3.5])
xticks([])
% xticklabels(ax, {'Post', 'Pre', 'Post-surrogate'})
ylabel(ax, 'Weight (log-odds/click)')

set(gcf, 'renderer', 'opengl')
for ext = ["pdf"]
    pause(1)
    exportgraphics(gcf, fullfile(folderpath, [scriptname '_', char(nTc_type) '.' char(ext)]), ...
            'PreserveAspectRatio', 'on', 'contenttype', 'vector')
end

end
