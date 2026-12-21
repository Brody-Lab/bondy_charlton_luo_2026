%% preliminaries
clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);
S = load(fullfile(analysispath, '/analysis_2024_07_17a_MMDDM_uberphys/analysis_data/A324_2023_07_21_ALL/pethsets_stereoclick.mat'));
load(fullfile(analysispath, 'analysis_2024_07_17a_MMDDM_uberphys/pethR2.mat'), 'pethR2');

neuronindices = [112, 58, 110]
figure('position', [100 1e3 1400 250])
for m = 1:numel(neuronindices)
    n = neuronindices(m);
    subplot(1,numel(neuronindices)+1, m)
    TZL.stylizeaxes
    % set(gca, 'position',[0.15, 0.27, 0.4, 0.65])
    colors = UBT.colors;
    conditions = ["leftchoice", "rightchoice"]
    h  =[];
    for c = conditions
        h(1) = UBT.shadeplot(S.time_s, S.pethsets{1}{n}.(c).lowerconfidencelimit, ...
            S.pethsets{1}{n}.(c).upperconfidencelimit, 'facecolor', colors.(c));
        h(2) = plot(S.time_s, S.pethsets{1}{n}.(c).predicted, 'linewidth', 2, 'color', colors.(c));
        
    end
    xlim([0 1])
    xticks(xlim)
    ylim([0 ceil(max(ylim))])
    yticks(ylim)
    if m == 1
        xlabel('time from first click (s)')
        ylabel('spikes/s')
        hlegend = legend(h, ["95% CI observed", "predicted"])
    else
        xlabel(' ')
        ylabel(' ')
    end
    
end
%
subplot(1,numel(neuronindices)+1, numel(neuronindices)+1)
TZL.stylizeaxes
set(gca, 'position', [0.78 0.21    0.15, 0.715])
pethR2(pethR2<0) = -0.05;
histogram(pethR2, -0.1:0.1:1, 'facecolor', 'k', 'facealpha', 0.2, 'linewidth', 1);
xlabel('PSTH R2')
ylabel('neurons')
xticks([0 1])
yticks(ylim)
for m = 1:numel(neuronindices)
    n = neuronindices(m);
    obsv_L = S.pethsets{1}{n}.leftchoice.observed;
    obsv_R = S.pethsets{1}{n}.rightchoice.observed; 
    pred_L = S.pethsets{1}{n}.leftchoice.predicted; 
    pred_R = S.pethsets{1}{n}.rightchoice.predicted; 
    R2_L = UBT.coefficient_of_determination(obsv_L, pred_L);
    R2_R = UBT.coefficient_of_determination(obsv_R, pred_R);
    R2 = (R2_L+R2_R)/2;
    plot(R2,max(ylim), 'kv', 'markerfacecolor', 'k', 'markersize', 10)
end
xlim([-0.1 1])
saveas(gcf, fullfile(analysispath, [scriptname '.svg']))