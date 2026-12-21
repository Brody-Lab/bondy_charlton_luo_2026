%% preliminaries
clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);
%% read options
models = UBT.tabulateoptions(analysispath);
models = models(strcmp(models.brainregion, "ALL"),:)
i = 3;
S = load(fullfile(models.outputpath{i}, 'initialization/pethsets_stereoclick.mat'));
load(fullfile(analysispath, 'pethR2.mat'), 'pethR2');
%%
neuronindices = [112, 58, 110]
figure('position', [100 1e3 1400 300])
for m = 1:numel(neuronindices)
    n = neuronindices(m);
    subplot(1,numel(neuronindices)+1, m)
    TZL.stylizeaxes
    % set(gca, 'position',[0.15, 0.27, 0.4, 0.65])
    colors = M23a.colors;
    conditions = ["leftchoice", "rightchoice"]
    h  =[];
    for c = conditions
        h(1) = M23a.shadeplot(S.time_s, S.pethsets{1}{n}.(c).lowerconfidencelimit, ...
            S.pethsets{1}{n}.(c).upperconfidencelimit, 'facecolor', colors.(c));
        h(2) = plot(S.time_s, S.pethsets{1}{n}.(c).predicted, 'linewidth', 2, 'color', colors.(c));
        
    end
    title(sprintf('%R2 = %0.2f', n, R2))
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
    R2 = FHMDDM.coefficient_of_determination(conditions, ...
                1:numel(S.time_s), S.pethsets{1}{n});
    plot(R2,max(ylim), 'kv', 'markerfacecolor', 'k', 'markersize', 10)
end
saveas(gcf, fullfile(analysispath, [scriptname '.svg']))
%%
n = n + 1
clf
TZL.stylizeaxes
    % set(gca, 'position',[0.15, 0.27, 0.4, 0.65])
    colors = M23a.colors;
    conditions = ["leftchoice", "rightchoice"]
    h  =[];
    for c = conditions
        h(1) = M23a.shadeplot(S.time_s, S.pethsets{1}{n}.(c).lowerconfidencelimit, ...
            S.pethsets{1}{n}.(c).upperconfidencelimit, 'facecolor', colors.(c));
        h(2) = plot(S.time_s, S.pethsets{1}{n}.(c).predicted, 'linewidth', 2, 'color', colors.(c));
        
    end
    R2 = FHMDDM.coefficient_of_determination(conditions, ...
                1:numel(S.time_s), S.pethsets{1}{n});
    title(sprintf('%i: R2 = %0.2f', n, R2))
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