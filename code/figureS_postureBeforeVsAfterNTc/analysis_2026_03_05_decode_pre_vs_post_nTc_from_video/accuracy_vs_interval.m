clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);
%%
accuracy =[];
time_interval_ms = [];
k = 0;
k = k + 1;
SnTc = load(fullfile(analysispath, 'decode_nTc.mat'));
time_interval_ms(k) = 400;
accuracy(k) = testnet(SnTc.trainedNet,SnTc.imdsTest,"accuracy");

k = k + 1;
SnTc = load(fullfile(analysispath, 'nTc_300.mat'));
time_interval_ms(k) = 300;
accuracy(k) = testnet(SnTc.trainedNet,SnTc.imdsTest,"accuracy");

k = k + 1;
SnTc = load(fullfile(analysispath, 'nTc_200.mat'));
time_interval_ms(k) = 200;
accuracy(k) = testnet(SnTc.trainedNet,SnTc.imdsTest,"accuracy");

k = k + 1;
SnTc = load(fullfile(analysispath, 'nTc_150.mat'));
time_interval_ms(k) = 150;
accuracy(k) = testnet(SnTc.trainedNet,SnTc.imdsTest,"accuracy");

k = k + 1;
SnTc = load(fullfile(analysispath, 'nTc_100.mat'));
time_interval_ms(k) = 100;
accuracy(k) = testnet(SnTc.trainedNet,SnTc.imdsTest,"accuracy");


k = k + 1;
SnTc = load(fullfile(analysispath, 'nTc_50.mat'));
time_interval_ms(k) = 50;
accuracy(k) = testnet(SnTc.trainedNet,SnTc.imdsTest,"accuracy");

%%
close all
figure('Position',[ 1     1   616   561])
TZL.stylizeaxes
plot(time_interval_ms, accuracy, 'ko-', 'linewidth', 2)
ylabel('Image classification accuracy (%)')
xlabel('Time between pre- and post-nTc frames (ms)')
ylim([50 70])
saveas(gcf, fullfile(analysispath, [scriptname '.png']))
saveas(gcf, fullfile(analysispath, [scriptname '.svg']))