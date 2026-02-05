function validFitSummary = validFit;
%compile a list of all the valid files in fitSummary

global testData;

setDefaultValues;

% load the two summaries we will be drawing data from

load([getDataFilePath(testData) 'Summary Data/FitSummary.mat'], 'fitSummary');
load([getDataFilePath(testData) 'Summary Data/Summary.mat'], 'fileSummary');

% use fileSummary to get a list of all the valid data files as defined by
% the default values

[validSummary] = getValid(fileSummary);
files = length(validSummary);

% loop through fitSummary until it finds a file corresponding to the (f
% (first through last files)) in the valid summary.  And then create a
% validFitSummary file containing the 4 variables in fit summary (name,
% AllOri, BestOri, NullOri).

for fileCount = 1:length(fitSummary)
    for (f = 1:files) 
        if (strcmp(validSummary(f).name, fitSummary(fileCount).name))
            validFitSummary(f).name = (fitSummary(fileCount).name);
            validFitSummary(f).AllOri = (fitSummary(fileCount).AllOri);
            validFitSummary(f).BestOri = (fitSummary(fileCount).BestOri);
            validFitSummary(f).NullOri = (fitSummary(fileCount).NullOri);
        end
        if (fileCount == length(fitSummary) & strcmp(validSummary(f).name, validFitSummary(f).name) == 0)
           error('validFit: entry in validSummary (%s), not found in fitSummary',...
                        validSummary(f).name) 
        end
    end
end
save ([getDataFilePath(testData) 'Summary Data/validFitSummary.mat'], 'validFitSummary');
