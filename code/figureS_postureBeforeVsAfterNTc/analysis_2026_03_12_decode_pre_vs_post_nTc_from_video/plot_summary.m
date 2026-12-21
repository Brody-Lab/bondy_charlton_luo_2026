% 1. Data Preparation (Example of how to reconstruct your table)
% Assuming Tacc is already in your workspace. If not, here is a snippet:
% Tacc = table(recording_id, event, accuracy, ...);
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);

Tacc = readtable(fullfile(analysispath, 'accuracy_combined.csv'))
Tacc.time_window = string(Tacc.time_window);
Tacc.event = string(Tacc.event);
Tacc.recording_id = string(Tacc.recording_id);
Tacc = Tacc((Tacc.recording_id ~= "C211_2024_01_01") & (Tacc.recording_id ~= "C211_2024_01_02"),:)

time_windows = ["50ms_deriv", "100ms_deriv", "200ms_deriv", "400ms_deriv"];
events = ["nTc", "nTc_shuffled", "movement"]; 

ci = {};
stat = [];
for i =1:numel(time_windows)
    for j = 1:numel(events)
        indices = Tacc.time_window == time_windows(i) & Tacc.event == events(j);
        x = Tacc.accuracy(indices);
        stat(i,j) = median(x);
        bootstat = bootstrp(1e3, @median, x);
        ci{j}(:,i) = [quantile(bootstat,0.025), quantile(bootstat, 0.975)] ;
    end
end
%
figure('pos', [1000 1000 400 1000])
colors = colororder;
% colors(3:4,:)=[];

colors = [[242, 114, 0]/255; colors(1,:); colors(5,:)]
subplot(2,1,1)
TZL.stylizeaxes
for i = 1:numel(events)
    y = Tacc.accuracy(Tacc.time_window=="400ms_deriv" & Tacc.event==events(i));
    bar(i, median(y), 'facecolor', colors(i,:), 'EdgeColor', 'none', 'facealpha', 0.3)
    plot(i*ones(numel(y),1),y, 'o', 'linewidth', 1, 'markeredgecolor', 'w', 'markerfacecolor', colors(i,:))
end
recording_ids = unique(Tacc.recording_id);
for j = 1:numel(recording_ids)
    x = arrayfun(@(k) Tacc.accuracy((Tacc.recording_id == recording_ids(j)) & (Tacc.time_window =="400ms_deriv") & (Tacc.event == events(k))), 1:3);
    plot(1:3, x, '-', 'color', 0.5*ones(1,3))
end
xticks(1:3)
xticklabels(["nTc", "Shuffled nTc", "Motor response"])
ylabel('Classification accuracy (%)')
subplot(2,1,2)
TZL.stylizeaxes
t = [50, 100, 200 400];
xlim([0 450])
plot(xlim, 50*[1,1] ,'k--')

for j = 1:numel(events)
    % TZL.shadeplot(t, ci{j}(1,:), ci{j}(2,:), 'FaceColor', colors(j,:))
    plot(t, stat(:,j), 'o-', 'color', colors(j,:), 'markeredgecolor', 'w', 'markerfacecolor', colors(j,:), 'linewidth', 2, 'Markersize', 10)
end
xticks(0:200:400)
xticklabels(["0", arrayfun(@(x) string(['+/-' num2str(x)]), [200 400])])
xlabel('Time interval (ms)')
ylabel('Classification accuracy (%)')
ylim([45 100])
saveas(gcf, fullfile(analysispath, [scriptname '.svg']))