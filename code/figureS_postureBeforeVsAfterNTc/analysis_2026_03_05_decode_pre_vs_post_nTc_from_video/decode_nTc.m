clc
clear

% Setup paths based on active script and TZL structure
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);
% 1. Path Configuration
folder = 'nTc_150';
baseDir = fullfile('/Users/thomas/tzluo/data/analysis_2026_02_23_decode_pre_vs_post_nTc_from_video', folder)
% 2. Create and Balance Datastore
imds = imageDatastore(baseDir, ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'foldernames');

% Equalize the number of images per class to prevent bias
tbl = countEachLabel(imds);
minCount = min(tbl.Count);
imds = splitEachLabel(imds, minCount, 'randomized');

% Split into Training (80%) and Validation (20%)
[imdsTrain, imdsValidation, imdsTest] = splitEachLabel(imds, 0.7, 0.15, 'randomized')


% 3. Network Architecture (Transfer Learning)


classNames = categories(imds.Labels);
numClasses = numel(classNames);
net = imagePretrainedNetwork(NumClasses=numClasses);
inputSize = net.Layers(1).InputSize;
net = setLearnRateFactor(net,"conv10/Weights",10);
net = setLearnRateFactor(net,"conv10/Bias",10);

% 4. Training Options
options = trainingOptions("adam", ...
    InitialLearnRate=0.0001, ...
    ValidationData=imdsValidation, ...
    MaxEpochs=25,...
    ValidationFrequency=5, ...
    Plots="training-progress", ...
    Metrics="accuracy", ...
    Verbose=false);

% Train the network
[trainedNet, trainInfo] = trainnet(imdsTrain, net, "crossentropy", options);
%
accuracy = testnet(trainedNet,imdsTest,"accuracy")
save(fullfile(analysispath, [folder '.mat']))