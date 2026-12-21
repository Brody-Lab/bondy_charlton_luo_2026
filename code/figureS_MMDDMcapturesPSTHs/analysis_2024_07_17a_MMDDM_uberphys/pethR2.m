%% preliminaries
clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);
%% read options
models = UBT.tabulateoptions(analysispath);
models = models(strcmp(models.brainregion, "ALL"),:)
R2 = cell(numel(models),1);
for i = 1:size(models,1)
    S = load(fullfile(models.outputpath{i}, 'initialization/pethsets_stereoclick.mat'));
    nneurons = size(S.pethsets{1},1);
    indices = 1:numel(S.time_s);
    R2{i} = nan(nneurons,1);
    for n = 1:nneurons
        R2{i,1}(n,1) = FHMDDM.coefficient_of_determination(["leftchoice", "rightchoice"], ...
            indices, S.pethsets{1}{n});
    end
    i
end
pethR2 = cell2mat(R2);
save(fullfile(analysispath, [scriptname, '.mat']), 'pethR2')
%%
figure('position', [1e3 1e3 300 200])
TZL.stylizeaxes
R2all = cell2mat(R2);
R2all(R2all<0) = -0.05
histogram(R2all, -0.1:0.1:1, 'facecolor', 'k', 'facealpha', 0.2, 'linewidth', 1);
xlabel('PSTH R2')
ylabel('neurons')
xticks([0 1])
saveas(gcf, fullfile(analysispath, [scriptname '.svg']))