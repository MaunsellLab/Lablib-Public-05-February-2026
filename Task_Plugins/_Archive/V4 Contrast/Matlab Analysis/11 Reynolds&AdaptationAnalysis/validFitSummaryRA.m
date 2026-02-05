function validFitSummaryRA;
%compile a list of all the valid files in fitSummary

global testData;

setDefaultValues;


% load the two summaries we will be drawing data from

load([getDataFilePath(testData) 'Summary Data/reyAdapt.mat'], 'reynoldsAndAdaptSummary');
load([getDataFilePath(testData) 'Summary Data/Summary.mat'], 'fileSummary');

% use fileSummary to get a list of all the valid data files as defined by
% the default values

[validSummary] = getValid(fileSummary);
files = length(validSummary);

try
    load([getDataFilePath(testData) 'Summary Data/validFitSummaryRA.mat'], 'validFitSummaryRA');
catch
    validFitSummaryRA = [];
end


% loop through fitSummary until it finds a file corresponding to the (f
% (first through last files)) in the valid summary.  And then create a
% validFitSummary file containing the 4 variables in fit summary (name,
% AllOri, BestOri, NullOri).

for fileCount = 1:length(reynoldsAndAdaptSummary)
    for (f = 1:files) 
        if (strcmp(validSummary(f).name, reynoldsAndAdaptSummary(fileCount).name))
            validFitSummaryRA(f).name = (reynoldsAndAdaptSummary(fileCount).name);
            validFitSummaryRA(f).AllOri = (reynoldsAndAdaptSummary(fileCount).AllOri);
            validFitSummaryRA(f).BestOri = (reynoldsAndAdaptSummary(fileCount).BestOri);
            validFitSummaryRA(f).NullOri = (reynoldsAndAdaptSummary(fileCount).NullOri);
        end
        if (fileCount == length(reynoldsAndAdaptSummary) & strcmp(validSummary(f).name, validFitSummaryRA(f).name) == 0)
           error('validFitSummaryRA: entry in validSummary (%s), not found in reynoldsAndAdaptSummary',...
                        validSummary(f).name) 
        end
    end
end
save ([getDataFilePath(testData) 'Summary Data/validFitSummaryRA.mat'], 'validFitSummaryRA');
