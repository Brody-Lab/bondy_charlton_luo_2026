clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~, analysisname] = fileparts(analysispath);
%%
models = readtable(fullfile(analysispath, "models.csv"), 'delimiter', ',');
models.datapath = TZL.cup2windows(string(models.datapath));
models.outputpath = TZL.cup2windows(string(models.outputpath));
models.recording_id = string(models.recording_id);
models
%%
modelindex = 21;
M23a.load_and_plot_psychometric(models.datapath{modelindex}, ...
    fullfile(models.outputpath{modelindex}, 'results', 'expectedemissions.mat'))