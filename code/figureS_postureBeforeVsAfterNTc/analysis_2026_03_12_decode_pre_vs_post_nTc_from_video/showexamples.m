%% Image Comparison Script: Pre vs Post Trials
% Define base paths
close all
[analysispath, scriptname] = fileparts(matlab.desktop.editor.getActiveFilename);
[~, analysisname] = fileparts(analysispath);

pre_dir = '/Users/thomas/tzluo/data/analysis_2026_03_12_decode_pre_vs_post_nTc_from_video/400ms_deriv/A324_2023_07_20/nTc/pre/';
post_dir = '/Users/thomas/tzluo/data/analysis_2026_03_12_decode_pre_vs_post_nTc_from_video/400ms_deriv/A324_2023_07_20/nTc/post/';

% Parameters
num_trials = 8;
padding = 20; % Pixels between images
label_width = 100; % Space for the "Trial X" text
line_color = [242, 114, 0]; % Specified RGB
line_thickness = 20;

% Initialize a cell array to hold processed images
pre_stack = cell(num_trials, 1);
post_stack = cell(num_trials, 1);

for i = 1:num_trials
    % Construct filenames (using 3-digit padding)
    pre_file = fullfile(pre_dir, sprintf('trial_%03d_pre.png', i));
    post_file = fullfile(post_dir, sprintf('trial_%03d_post.png', i));
    
    % Read and extract Red channel
    % Note: Red channel is the first index in the 3rd dimension
    img_pre = imread(pre_file);
    img_post = imread(post_file);
    
    pre_stack{i} = img_pre(:,:,1);
    post_stack{i} = img_post(:,:,1);
end

% Determine dimensions (assuming all images are the same size)
[h, w] = size(pre_stack{1});
total_h = (h + padding) * num_trials;
total_w = (label_width + w) * 2 + line_thickness;

% Create blank canvas (Uint8 white background)
canvas = ones(total_h, total_w, 'uint8') * 255;

% Define the vertical line position
mid_line_x = label_width + w + floor(line_thickness/2);

for i = 1:num_trials
    y_offset = (i-1) * (h + padding) + 1;
    
    % 1. Insert Pre-Trial Image (Left Column)
    canvas(y_offset:y_offset+h-1, label_width+1:label_width+w) = pre_stack{i};
    
    % 2. Insert Post-Trial Image (Right Column)
    post_x_start = label_width + w + line_thickness + label_width + 1;
    canvas(y_offset:y_offset+h-1, post_x_start:post_x_start+w-1) = post_stack{i};
    
    % 3. Add Labels (Using insertText requires RGB, so we convert canvas temporarily or use text)
    % For a simple script, we'll use 'insertText' on the final canvas
end

% Convert canvas to RGB to support the colored line
canvas_rgb = repmat(canvas, [1, 1, 3]);

% Draw the Dividing Line
% canvas_rgb(:, mid_line_x:mid_line_x+line_thickness, 1) = line_color(1);
% canvas_rgb(:, mid_line_x:mid_line_x+line_thickness, 2) = line_color(2);
% canvas_rgb(:, mid_line_x:mid_line_x+line_thickness, 3) = line_color(3);

% Add Labels
for i = 1:num_trials
    y_offset = (i-1) * (h + padding) + floor(h/2);
    label_str = sprintf('Trial %d', i);
    
    % Left Column Label
    % canvas_rgb = insertText(canvas_rgb, [5, y_offset], label_str, 'BoxOpacity', 0, 'FontSize', 18);
    % Right Column Label (Optional, if you want it repeated)
    % canvas_rgb = insertText(canvas_rgb, [mid_line_x + line_thickness + 5, y_offset], label_str, 'BoxOpacity', 0, 'FontSize', 36);
end

% Display Result
imshow(canvas_rgb);
% title('nTc', 'color', line_color/255);
imwrite(canvas_rgb, fullfile(analysispath, [scriptname '.png']))