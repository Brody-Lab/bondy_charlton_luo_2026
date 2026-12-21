function folderpath = outputfolder(analysispath)
% RETURN the absolute path of the output folder based on the absolute path analysis script
[~, analysisname] = fileparts(analysispath);
if contains(analysispath, 'V:\Documents\tzluo')
    folderpath = fullfile(FS.locateanalysisoutput, analysisname);
elseif contains(analysispath, 'V:\Documents\tzl_state_dependent_encoding')
    folderpath = fullfile(M23a.locateanalysisoutput, analysisname);
else
    error('unknown')
end