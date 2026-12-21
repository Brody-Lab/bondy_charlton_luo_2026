% 1. Data Preparation (Example of how to reconstruct your table)
% Assuming Tacc is already in your workspace. If not, here is a snippet:
% Tacc = table(recording_id, event, accuracy, ...);
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);

Tacc = readtable(fullfile(analysispath, 'accuracy.csv'))

% Define the order of the events for the X-axis
event_order = {'nTc', 'nTc_shuffled', 'fixation'};
unique_sessions = unique(Tacc.recording_id, 'stable');

% Initialize a matrix to hold accuracy values (Sessions x Events)
acc_matrix = nan(length(unique_sessions), length(event_order));

% Fill the matrix
for i = 1:length(unique_sessions)
    for j = 1:length(event_order)
        idx = strcmp(Tacc.recording_id, unique_sessions{i}) & ...
              strcmp(Tacc.event, event_order{j});
        if any(idx)
            acc_matrix(i, j) = Tacc.accuracy(idx);
        end
    end
end

% 2. Calculate Statistics
group_medians = nanmedian(acc_matrix, 1);
group_sems = nanstd(acc_matrix, 0, 1) ./ sqrt(sum(~isnan(acc_matrix), 1));

% 3. Plotting
figure('Color', 'w', 'Name', 'Accuracy by Condition');
hold on;

% Plot Individual Session Lines
% We plot these first so they appear behind the bars/error bars
x_coords = 1:length(event_order);
p_lines = plot(x_coords, acc_matrix', 'Color', [0.7 0.7 0.7 0.5], 'LineWidth', 1); 

% Plot Bar Chart for Medians
b = bar(x_coords, group_medians, 'FaceColor', 'flat', 'EdgeColor', 'none', 'FaceAlpha', 0.4);
b.CData(1,:) = [0.2 0.6 0.8]; % Blue-ish
b.CData(2,:) = [0.8 0.4 0.4]; % Red-ish
b.CData(3,:) = [0.4 0.8 0.4]; % Green-ish

% Add Error Bars (SEM)
errorbar(x_coords, group_medians, group_sems, 'k', 'LineStyle', 'none', 'LineWidth', 1.5);

% Plot individual points for better visibility
scatter_colors = [0.2 0.6 0.8; 0.8 0.4 0.4; 0.4 0.8 0.4];
for j = 1:length(event_order)
    scatter(repmat(j, size(acc_matrix,1), 1), acc_matrix(:,j), 30, ...
            'MarkerFaceColor', scatter_colors(j,:), 'MarkerEdgeColor', 'k', ...
            'MarkerFaceAlpha', 0.6);
end

% 4. Formatting
TZL.stylizeaxes
set(gca, 'XTick', 1:3, 'XTickLabel', cellfun(@(x) string(strrep(x, '_', ' ')), event_order));
ylabel('Accuracy (%)');
title('Accuracy across sessions');
ylim([0 110]); % Accuracy usually capped near 100
grid on;
set(gca, 'TickDir', 'out', 'Box', 'off');
ylim([0 100])
saveas(gcf, fullfile(analysispath, [scriptname '.svg']))
saveas(gcf, fullfile(analysispath, [scriptname '.png']))