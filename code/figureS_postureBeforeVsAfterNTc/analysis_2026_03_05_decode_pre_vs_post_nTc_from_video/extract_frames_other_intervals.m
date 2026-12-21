clc
clear
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~,analysisname] = fileparts(analysispath);
%%
S = load(fullfile('/Users/thomas/data', ...
    'Video', ...
    'video_@PBups_Adrian_A324_230721a_sync.mat'));
Bcontrol_frame_times = S.output.Bcontrol_frame_times;
%%
window_s = 0.025; 

videopath = fullfile('/Users/thomas/data', ...
    'Video', ...
    'video_@PBups_Adrian_A324_230721a.mp4');
nTc = readtable(fullfile('/Users/thomas/data', 'nTc_augmented.csv'));
nTc.recording_id = string(nTc.recording_id);
nTc = nTc(nTc.recording_id=="A324_2023_07_21",:);
nTc = nTc((nTc.committime_s_M1-nTc.cpoke_in_s > window_s) & (nTc.movementtime_s - nTc.committime_s_M1 > window_s),:);

n = numel(dir('/Users/thomas/tzluo/data/analysis_2026_02_23_decode_pre_vs_post_nTc_from_video/nTc/pre_nTc/*.png'));
if size(nTc,1)>n
    idx = randperm(size(nTc,1),n);
    idx = sort(idx);
    nTc = nTc(idx,:);
end

%% Paths and Setup
videoPath = fullfile('/Users/thomas/data', 'Video', 'video_@PBups_Adrian_A324_230721a_fixed.mp4');
outDir_prenTc = ['/Users/thomas/tzluo/data/analysis_2026_02_23_decode_pre_vs_post_nTc_from_video/nTc_' num2str(window_s*2000) '/pre_nTc'];
outDir_postnTc = ['/Users/thomas/tzluo/data/analysis_2026_02_23_decode_pre_vs_post_nTc_from_video/nTc_' num2str(window_s*2000) '/post_nTc'];

% Create output directories if they don't exist
if ~exist(outDir_prenTc, 'dir'), mkdir(outDir_prenTc); end
if ~exist(outDir_postnTc, 'dir'), mkdir(outDir_postnTc); end

% Initialize Video Reader
v = VideoReader(videoPath);

%% Logic: Find Frame Indices
% We need to find the frame closest to (Fixation - 100ms) and (Fixation + 100ms)
% Note: Using 0.1 seconds for 100ms.

nTrials = size(nTc,1);

fprintf('Processing %d trials...\n', nTrials);

for t = 1:nTrials

    %--------------
    commitTime = nTc.committime_s_M1(t);
    
    % Find index of frame closest to 100ms before and after
    [~, idxPre]  = min(abs(Bcontrol_frame_times - (commitTime - window_s)));
    [~, idxPost] = min(abs(Bcontrol_frame_times - (commitTime + window_s)));
    
    % Read frames
    % Note: read(v, index) can be slow for very long videos. 
    % For better performance in massive files, consider v.CurrentTime.
    imgPre  = read(v, idxPre);
    imgPost = read(v, idxPost);
    
    % Save Frames
    preFileName  = fullfile(outDir_prenTc,  sprintf('trial_%03d_pre.png', t));
    postFileName = fullfile(outDir_postnTc, sprintf('trial_%03d_post.png', t));

    imwrite(imgPre(14:468, 31:484, :), preFileName);
    imwrite(imgPost(14:468, 31:484, :), postFileName);

    
    if mod(t, 10) == 0
        fprintf('Completed trial %d/%d\n', t, nTrials);
    end
end

fprintf('Done! Frames saved to analysis folders.\n');