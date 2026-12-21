The videos were processed using FFmpeg so that it could loaded in MATLAB using [convert_videos.sh](/convert_videos.sh)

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