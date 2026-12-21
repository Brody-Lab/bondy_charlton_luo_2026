clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);
%%
SnTc = load(fullfile(analysispath, 'decode_nTc.mat'));
SnTc.accuracy = testnet(SnTc.trainedNet,SnTc.imdsTest,"accuracy")
Sshuff = load(fullfile(analysispath, 'decode_nTc_shuffled.mat'));
Sshuff.accuracy = testnet(Sshuff.trainedNet,Sshuff.imdsTest,"accuracy")
Stime = load(fullfile(analysispath, 'decode_nTc_time_matched_shuffled.mat'));
Stime.accuracy = testnet(Stime.trainedNet,Stime.imdsTest,"accuracy")
Sfix = load(fullfile(analysispath, 'decode_fixation.mat'));
Sfix.accuracy = testnet(Sfix.trainedNet,Sfix.imdsTest,"accuracy")

%%
close all
figure('Position',[ 1     1   616   561])
TZL.stylizeaxes
colors = colororder;
bar(1, SnTc.accuracy)
bar(2, Sshuff.accuracy)
bar(3, Stime.accuracy)
bar(4, Sfix.accuracy)
ylim([40 100])
xlim([0.5 4.5])
plot(xlim, 50*[1,1], 'k--', 'linewidth', 2)
xticks(1:5)
xticklabels({['nTc (Pre vs. Pos)'], ...
             ['Within-trial shuffle'], ...
             ['Cross-trial shuffle'], ...
             ['Fixation (Pre vs. Post)']})
ylabel('Image classification accuracy (%)')
saveas(gcf, fullfile(analysispath, [scriptname '.png']))