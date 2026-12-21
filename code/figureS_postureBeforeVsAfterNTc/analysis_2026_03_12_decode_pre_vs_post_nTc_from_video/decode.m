clear
% Setup paths based on active script and TZL structure
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);

% Parameters
videofolder = '/Users/thomas/data/Video';
Tbl = readtable(fullfile(videofolder, 'videos.csv'));
events = ["nTc", "nTc_shuffled", "movement"];
timeWindows = {'200ms_deriv', '400ms_deriv', '100ms_deriv', '50ms_deriv'}; % Added the 400ms condition here

Tacc = struct;
k = 0;

% --- NEW OUTER LOOP FOR TIME WINDOWS ---
for tw = 1:numel(timeWindows)
    currentTimeWindow = timeWindows{tw};
    framesfolder = fullfile('/Users/thomas/tzluo/data/', analysisname, currentTimeWindow);
    for i = 1:size(Tbl,1)
        
        for ev = events
            clear trainedNet trainInfo net imds imdsTrain imdsValidation imdsTest
            baseDir = fullfile(framesfolder, Tbl.recording_id{i}, ev);
            
            % Check if directory exists to avoid errors
            if ~exist(baseDir, 'dir')
                warning('Directory not found: %s', baseDir);
                continue;
            end
            
            imds = imageDatastore(baseDir, ...
                'IncludeSubfolders', true, ...
                'LabelSource', 'foldernames');
            
            % Equalize the number of images per class to prevent bias
            tbl = countEachLabel(imds);
            if height(tbl) < 2 || any(tbl.Count < 3)
                warning('Not enough images in %s', baseDir);
                continue;
            end
            minCount = min(tbl.Count);
            
            % Split into Training (70%), Validation (15%), Test (15%)
            [imdsTrain, tmpDS] = splitEachLabel(imds, 0.7, 'randomized');
            [imdsValidation, imdsTest] = splitEachLabel(tmpDS, 0.5, 'randomized');
            
            % Network Architecture (Transfer Learning)
            classNames = categories(imds.Labels);
            numClasses = numel(classNames);
            net = imagePretrainedNetwork(NumClasses=numClasses);
            
            % Training Options
            options = trainingOptions("adam", ...
                InitialLearnRate=1e-4, ...
                ValidationData=imdsValidation, ...
                MaxEpochs=25,...
                ValidationFrequency=5, ...
                Plots="none", ... 
                Metrics="accuracy", ...
                Verbose=false);
            
            % Train and Test
            [trainedNet, trainInfo] = trainnet(imdsTrain, net, "crossentropy", options);
            accuracy = testnet(trainedNet, imdsTest, "accuracy");
            
            % Save output - updated filename to include time window
            saveName = sprintf('%s_%s_%s.mat', Tbl.recording_id{i}, char(ev), currentTimeWindow);
            save(fullfile(analysispath, saveName), 'trainedNet', 'trainInfo', 'accuracy')
            
            % Store results
            k = k + 1;
            Tacc.recording_id(k,1) = string(Tbl.recording_id{i});
            Tacc.event(k,1) = ev;
            Tacc.time_window(k,1) = string(currentTimeWindow); % New column
            Tacc.accuracy(k,1) = accuracy;
            Tacc.ntrials(k,1) = minCount;

            % Print result for this session/window/event
            fprintf('Session %s | Window %s | Event %s | Accuracy = %.4f\n', ...
                Tbl.recording_id{i}, currentTimeWindow, char(ev), accuracy);
        end
        fprintf('Session %i/%i completed for %s\n', i, size(Tbl,1), currentTimeWindow)
    end
end

Tacc = struct2table(Tacc);
writetable(Tacc, fullfile(analysispath, 'accuracy_combined.csv'))