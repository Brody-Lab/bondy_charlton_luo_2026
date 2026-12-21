
<img src="figure.svg">

# Figure legend

A) Representative video frames captured 400 ms before (left) and 400 ms after (right) the neurally-inferred time of commitment (nTc) across eight example trials. Only trials where the animal’s nose-out movement response occurred $>400$ ms after nTc were included.

B) Decoding accuracy of nTc-centered frames. A convolutional neural network (SqueezeNet) was trained to classify frames as "pre-nTc" or "post-nTc." Bar heights represent the median accuracy across $n=17$ sessions. "Shuffled nTc" serves as a negative control, while "Motor response" (classifying frames around the rat's exit from the center port) serves as a positive control.

C) Effect of temporal window on classification.


# Analysis Pipeline

1. Source data: raw behavioral videos and the synchronization data are stored at `/mnt/cup/brody/tzluo/analysis_data/analysis_2024_11_04a_behavioral_videos/raw_videos`
1. Videos were processed using FFMEG (see below) and stored at `/mnt/cup/brody/tzluo/analysis_data/analysis_2026_02_23_decode_pre_vs_post_nTc_from_video`

1. Frame extraction and temporal alignment relative to nTc were handled by [extract_frames.m](./extract_frames.m) script. Extracted video frames are located at `/mnt/cup/brody/tzluo/analysis_data/analysis_2026_02_23_decode_pre_vs_post_nTc_from_video/
1. Binary classification (Pre vs. Post) was performed using a SqueezeNet CNN architecture via was done using the [decode.m](./decode.m) script, with the results saved in the [accuracy_combined.csv](./accuracy_combined.csv).

# Visualization Scripts

1. Panel A was plotted using [showexamples.m](./showexamples.m)
1. Panels B and C were plotted using [plot_summary.m](./plot_summary.m)


# Video processing
The videos were processed using FFmpeg so that it could loaded in MATLAB using [convert_videos.sh](/convert_videos.sh) and are saved in `/mnt/cup/brody/tzluo/analysis_data/analysis_2026_02_23_decode_pre_vs_post_nTc_from_video`

```bash
ffmpeg -i "/Users/thomas/data/Video/video_@PBups_Adrian_A324_230721a.mp4" \
       -c:v libx264 -crf 18 -pix_fmt yuv420p \
       -vsync 0 -copyts -sws_flags neighbor \
       "/Users/thomas/data/Video/video_@PBups_Adrian_A324_230721a_fixed.mp4"
```

What these specific flags do:
* vsync 0: Tells FFmpeg not drop or duplicate frames. Even if the timestamps are weird, the raw frames are given in the order they appear.

* copyts: Try to keep the original timestamps even if they are non-monotonous, rather than starting the video over at time zero.

* sws_flags neighbor: If any color-space scaling happens, this uses "Nearest Neighbor" interpolation, which is better for scientific image analysis as it doesn't "blur" pixels between frames.

Once the conversion finished, I ran the following in MATLAB to make sure that the processing does not change the alignment

```Matlab
v = VideoReader('/Users/thomas/data/Video/video_fixed.mp4');
if v.NumFrames == length(Bcontrol_frame_times)
    fprintf('Success! Alignment preserved (%d frames).\n', v.NumFrames);
else
    fprintf('Mismatch! Video has %d frames, but Bcontrol has %d.\n', ...
        v.NumFrames, length(Bcontrol_frame_times));
end
```