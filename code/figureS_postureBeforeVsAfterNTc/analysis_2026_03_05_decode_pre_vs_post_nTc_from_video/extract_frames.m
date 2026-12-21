clc; clear;

%% Configuration & Paths
window_s = 0.4;
datafolder = '/Users/thomas/data/Video';
base_out = '/Users/thomas/tzluo/data/';

% Get analysis name from current file path
[analysispath, ~] = fileparts(matlab.desktop.editor.getActiveFilename);
[~, analysisname] = fileparts(analysispath);

% Define output directory
outdir = fullfile(base_out, analysisname, sprintf('%dms', window_s * 1000));

%% Load Metadata
Tbl = readtable(fullfile(datafolder, 'videos.csv'));
nTcAll = readtable(fullfile('/Users/thomas/data', 'nTc_augmented.csv'));
nTcAll.recording_id = string(nTcAll.recording_id);

% Define event structure for directory creation
events = ["nTc", "nTc_shuffled", "fixation"];
phases = ["pre", "post"];

% ROI for cropping: [row_start:row_end, col_start:col_end]
crop_rows = 14:468;
crop_cols = 31:484;
%% Main Processing Loop
for i = 1:size(Tbl, 1)
    % Setup paths for this video
    syncfile  = fullfile(datafolder, [Tbl.videoname{i} '_sync.mat']);
    videopath = fullfile(datafolder, [Tbl.videoname{i} '_fixed.mp4']);
    
    % Load sync data and video
    S = load(syncfile);
    frame_times = S.output.Bcontrol_frame_times;
    v = VideoReader(videopath);
    
    % Filter trials for this recording
    nTc = nTcAll(nTcAll.recording_id == Tbl.recording_id{i}, :); % Use videoname for matching
    nTc = nTc((nTc.committime_s_M1 - nTc.cpoke_in_s > window_s) & ...
              (nTc.movementtime_s - nTc.committime_s_M1 > window_s), :);
    
    nTrials = size(nTc, 1);
    
    % Ensure directory structure exists
    outdir_i = fullfile(outdir, Tbl.recording_id{i});
    for ev = events
        for ph = phases
            if ~exist(fullfile(outdir_i, ev, ph), 'dir')
                mkdir(fullfile(outdir_i, ev, ph));
            end
        end
    end

    fprintf('Processing %s: %d trials found.\n', Tbl.videoname{i}, nTrials);

    for t = 1:nTrials
        %% 1. Process Fixation
        save_event_frames(v, frame_times, nTc.cpoke_in_s(t), window_s, ...
            fullfile(outdir_i, 'fixation'), t, crop_rows, crop_cols);
        
        %% 2. Process Commit (nTc)
        save_event_frames(v, frame_times, nTc.committime_s_M1(t), window_s, ...
            fullfile(outdir_i, 'nTc'), t, crop_rows, crop_cols);
        
        %% 3. Process Shuffled (Null)
        rng(42 + t); % Seed per trial for reproducible randomness
        donor_idx = datasample(setdiff(1:nTrials, t), 1);
        donor_time = nTc.committime_s_M1(donor_idx);
        
        save_event_frames(v, frame_times, donor_time, window_s, ...
            fullfile(outdir_i, 'nTc_shuffled'), t, crop_rows, crop_cols);

        if mod(t, 10) == 0, fprintf('..Trial %d/%d\n', t, nTrials); end
    end
end

%% Helper Function
function save_event_frames(v_obj, times, target_time, win, event_path, t_idx, r_roi, c_roi)
    % Find indices
    [~, idxPre]  = min(abs(times - (target_time - win)));
    [~, idxPost] = min(abs(times - (target_time + win)));
    
    % Extract and crop frames
    imgPre  = read(v_obj, idxPre);
    imgPost = read(v_obj, idxPost);
    
    % Save
    imwrite(imgPre(r_roi, c_roi, :),  fullfile(event_path, 'pre',  sprintf('trial_%03d_pre.png', t_idx)));
    imwrite(imgPost(r_roi, c_roi, :), fullfile(event_path, 'post', sprintf('trial_%03d_post.png', t_idx)));
end