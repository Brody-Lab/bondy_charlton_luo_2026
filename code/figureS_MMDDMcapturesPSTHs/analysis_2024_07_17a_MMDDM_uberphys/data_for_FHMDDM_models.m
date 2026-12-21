%{
Process data to be fit using MMDDM and tabulate the list of models
%}
clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~, analysisname] = fileparts(analysispath);
%%
ntimesteps = 50;
SpkTr_settingsname = 'settings_2024_05_30';
settings = SpkTr.settings(SpkTr_settingsname);
brainareas = ["dmFC"
              "mPFC"
              "M1"
              "dStr"
              "vStr"]';
folder_data_for_FHMDDM = fullfile(TZL.analysis_data_path, analysisname, 'data_for_FHMDDM');
if ~isfolder(folder_data_for_FHMDDM)
    mkdir(folder_data_for_FHMDDM)
end
maxneurons = Inf;
min_selectivity = 0.05;
%%
sessions = UBT.tabulatesessions
sessions = sessions(sessions.perceptual==1 & ismember(sessions.rat, ["A324", "A327", "C211"]),:)
recording_ids = sessions.recording_id;
%%
models = struct;
k = 0;
for i = 1:numel(recording_ids)
    clear trials neurons
    load(fullfile(settings.folderpath, recording_ids{i}, 'allneurons.mat'))
    trials = struct2table(trials);
    neurons = struct2table(neurons);
    neurons.index_in_file = (1:size(neurons,1))';
    neurons.brainarea = UBT.standardize_region_names(neurons.brainarea);
    % remove non-frontal neurons
    indices = contains(neurons.brainarea, brainareas);
    neurons = neurons(indices,:);
    trials.spiketrains = cellfun(@(spiketrains) spiketrains(indices,:), trials.spiketrains, ...
        'uni', 0);
    leftindices = trials.ntimesteps >= ntimesteps & ~trials.choice;
    rightindices = trials.ntimesteps >= ntimesteps & trials.choice;
    neurons.sel = nan(size(neurons,1),1);
    for n = 1:size(neurons,1)
        spkctL = cellfun(@(spiketrain) double(sum(spiketrain(n,1:ntimesteps))), ...
            trials.spiketrains(leftindices));
        spkctR = cellfun(@(spiketrain) double(sum(spiketrain(n,1:ntimesteps))), ...
            trials.spiketrains(rightindices));
        scores = [spkctL;spkctR];
        labels = [false(size(spkctL)); true(size(spkctR))];
        [~,~,~,AUC] = perfcurve(labels, scores, true);
        neurons.sel(n) = abs(AUC-0.5);
    end
    indices = neurons.sel > min_selectivity;
    neurons = neurons(indices,:);
    trials.spiketrains = cellfun(@(spiketrains) spiketrains(indices,:), trials.spiketrains, ...
        'uni', 0);
    nneurons = size(neurons,1);
    fprintf('\n session %i %s\n', i, recording_ids{i})
    tabulate(neurons.brainarea)
    for brainregion = ["ALL", brainareas]
        k = k + 1;
        if brainregion ~= "ALL"
            neuronindices = neurons.index_in_file(contains(neurons.brainarea, brainregion));
        else
            neuronindices = neurons.index_in_file;
        end
        dataname = [recording_ids{i} '_' char(brainregion)];
        datapath = fullfile(folder_data_for_FHMDDM, [dataname '.mat']);
        UBT.prepare_data_for_FHMDDM_from_SpkTr(datapath, char(recording_ids(i)), ...
            SpkTr_settingsname, ...
            'neuronindices', neuronindices);
        models.recording_id(k,1) = recording_ids(i);
        models.brainregion(k,1) = brainregion;
        models.datapath{k,1} = UBT.windows2cup(datapath);
        modelname = dataname;
        outputpath = fullfile(TZL.analysis_data_path, analysisname, modelname);
        models.outputpath{k,1} = UBT.windows2cup(outputpath);
        models.tbf_postspike_hz(k,1) = NaN;
    end
end
models = struct2table(models);
[~, sortindices] = sort(models.brainregion);
models = models(sortindices,:);
writetable(models, fullfile(analysispath, 'models.csv'), 'encoding', 'UTF-8')