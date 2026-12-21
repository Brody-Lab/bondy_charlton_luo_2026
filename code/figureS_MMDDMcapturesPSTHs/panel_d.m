clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~, analysisname] = fileparts(analysispath);
load(fullfile(analysispath, 'analysis_2024_08_12a_MMDDM/psthR2.mat'))

uniqueareas = ["dmFC", "M1", "ADS",  "S1", "mPFC", "HPC", "NAc", "TS",  "MGB", "BLA"];
DeltaR2 = struct;
nrecordings = numel(psthR2.multimode);
for i = 1:nrecordings
    deltaR2 = max(psthR2.multimode{i},0) - max(psthR2.singlemode{i},0);
    for j = 1:numel(uniqueareas)
        DeltaR2.(uniqueareas(j))(i,1) = nanmean(deltaR2(brainarea{i}==uniqueareas(j)));
    end
end
%
nareas = numel(uniqueareas);
deltaR2_mean = nan(nareas,1);
deltaR2_std = nan(nareas,1);
for i = 1:nareas
    R2 = DeltaR2.(uniqueareas(i));
    R2 = R2(~isnan(R2));
    deltaR2_mean(i) = mean(R2);
    deltaR2_std(i) = std(bootstrp(1e3, @mean, R2));
end
%
[deltaR2_mean, sortindex] = sort(deltaR2_mean, 'descend')
deltaR2_std = deltaR2_std(sortindex);
uniqueareas = uniqueareas(sortindex);
close all
figure('Position',[100 100 400 300])
UBT.stylizeaxes
colors = UBT.brain_region_colors;
for i = 1:numel(uniqueareas)
    plot(i*[1,1], deltaR2_mean(i) + [-1,1]*deltaR2_std(i), 'linewidth', 2, 'color', colors.(uniqueareas(i)))
    plot(i, deltaR2_mean(i), 'o', 'markeredgecolor', 'w', 'markerfacecolor', colors.(uniqueareas(i)))
end
ylabel('Delta PSTH R2')
set(gca, 'XTick', 1:nareas, 'xticklabel', uniqueareas, 'XTickLabelRotation', 90)
xlim([0 nareas])
saveas(gcf, fullfile(analysispath, [scriptname '.svg']))