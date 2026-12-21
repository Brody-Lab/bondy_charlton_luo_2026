clc; clear;

%% Configuration & Paths
window_sizes = [0.2, 0.4, 0.1, 0.05]; % Iterating through these values
datafolder = '/Users/thomas/data/Video';
base_out = '/Users/thomas/tzluo/data/';

% Get analysis name from current file path
[analysispath, ~] = fileparts(matlab.desktop.editor.getActiveFilename);
[~, analysisname] = fileparts(analysispath);

%% Load Metadata
Tbl = readtable(fullfile(datafolder, 'videos.csv'));
nTcAll = readtable(fullfile('/Users/thomas/data', 'nTc_augmented.csv'));
nTcAll.recording_id = string(nTcAll.recording_id);

% Define event structure
events = ["nTc", "nTc_shuffled", "movement"];
phases = ["pre", "post"];

% ROI for cropping: [row_start:row_end, col_start:col_end]
crop_rows = 14:468;
crop_cols = 31:484;

%% Iterate through Window Sizes
rng(42); 
for window_s = window_sizes
    % Define output directory for this specific window size
    outdir = fullfile(base_out, analysisname, sprintf('%dms_deriv', round(window_s * 1000)));
    fprintf('\n=== Starting processing for window: %dms ===\n', round(window_s * 1000));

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
        nTc = nTcAll(nTcAll.recording_id == Tbl.recording_id{i}, :);
        % Ensure the trial has enough buffer for the current window size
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

        all_latencies = nTc.committime_s_M1 - nTc.stereoclick_time_s;
        
        for t = 1:nTrials
            %% 1. Process movement
            save_event_frames(v, frame_times, nTc.movementtime_s(t), window_s, ...
                fullfile(outdir_i, 'movement'), t, crop_rows, crop_cols);
            
            %% 2. Process Commit (nTc)
            save_event_frames(v, frame_times, nTc.committime_s_M1(t), window_s, ...
                fullfile(outdir_i, 'nTc'), t, crop_rows, crop_cols);
            
            % Identify valid donor latencies
            % A donor is valid if: (Recipient Click + Donor Latency) < Recipient Movement
            current_click = nTc.stereoclick_time_s(t);
            current_move  = nTc.movementtime_s(t);
            
            other_indices = setdiff(1:nTrials, t);
            potential_times = current_click + all_latencies(other_indices);
            
            % Filter for times that stay within the movement bound (with window buffer)
            valid_mask = potential_times < (current_move - window_s);
            valid_indices = other_indices(valid_mask);
            
            if ~isempty(valid_indices)
                donor_idx = datasample(valid_indices, 1);
                shuffled_time = current_click + all_latencies(donor_idx);
            else
                fprintf('Trial %d: No donor latency fits. Using actual nTc time.\n', t);
                shuffled_time = nTc.committime_s_M1(t);
            end
            
            save_event_frames(v, frame_times, shuffled_time, window_s, ...
                fullfile(outdir_i, 'nTc_shuffled'), t, crop_rows, crop_cols);
                
            if mod(t, 20) == 0, fprintf('..Trial %d/%d\n', t, nTrials); end
        end
    end
end

%% Helper Functions

function save_event_frames(v_obj, times, target_time, win, event_path, t_idx, r_roi, c_roi)
    % Find indices for the primary frames
    [~, idxPre]  = min(abs(times - (target_time - win)));
    [~, idxPost] = min(abs(times - (target_time + win)));
    
    % Force secondary frames to be exactly one frame index apart
    idxPre2 = min(idxPre + 1, v_obj.NumFrames);
    idxPost2 = max(idxPost - 1, 1);
    
    % Generate 3-channel images
    imgPreFinal  = make_deriv_im(v_obj, idxPre, idxPre2, r_roi, c_roi);
    imgPostFinal = make_deriv_im(v_obj, idxPost, idxPost2, r_roi, c_roi);
    
    % Save
    imwrite(imgPreFinal,  fullfile(event_path, 'pre',  sprintf('trial_%03d_pre.png', t_idx)));
    imwrite(imgPostFinal, fullfile(event_path, 'post', sprintf('trial_%03d_post.png', t_idx)));
end

function out_im = make_deriv_im(v_obj, i1, i2, r_roi, c_roi)
    % Read frames
    raw1 = read(v_obj, i1);
    raw2 = read(v_obj, i2);
    
    % Convert to grayscale
    gray1 = rgb2gray(raw1);
    gray2 = rgb2gray(raw2);
    
    % Apply ROI cropping
    img1 = gray1(r_roi, c_roi);
    img2 = gray2(r_roi, c_roi);
    
    % Calculate the absolute time derivative
    img_diff = imabsdiff(img2, img1);
    
    % Concatenate into a single 3-channel image [Frame1, Frame2, |Diff|]
    out_im = cat(3, img1, img2, img_diff);
end