function validFit;
%compile a list of all the valid files in fitSummary

global testData;

setDefaultValues;


% load the two summaries we will be drawing data from

load([getDataFilePath(testData) 'Summary Data/FitSummary.mat'], 'fitSummary');
load([getDataFilePath(testData) 'Summary Data/Summary.mat'], 'fileSummary');

% use fileSummary to get a list of all the valid data files as defined by
% the default values

[validSummary] = getValid(fileSummary);
validFiles = length(validSummary);
files = length(fitSummary);

% loop through fitSummary until it finds a file corresponding to the (f
% (first through last files)) in the valid summary.  And then create a
% validFitSummary file containing the 4 variables in fit summary (name,
% AllOri, BestOri, NullOri).

for validFile = 1:validFiles
    for (file = 1:files) 
        if (strcmp(validSummary(validFile).name, fitSummary(file).name))
            validFitSummary(validFile).name = (fitSummary(file).name);
            validFitSummary(validFile).AllOri = (fitSummary(file).AllOri);
            validFitSummary(validFile).BestOri = (fitSummary(file).BestOri);
            validFitSummary(validFile).NullOri = (fitSummary(file).NullOri);
            break;
        end
    end
    if (validFile > 1 & strncmp(validSummary(validFile).name, validSummary(validFile - 1).name, 5)) 
        error('validFit: Two files from the same unit: %s %s', ...
                validSummary(validFile).name, validSummary(validFile - 1).name);
    end
    if (file == files)
        if (~strcmp(validSummary(validFile).name, fitSummary(file).name))
            error('validFit: entry in validSummary (%s), not found in fitSummary',...
                        validSummary(validFile).name);
        end
    end
end
save ([getDataFilePath(testData) 'Summary Data/validFitSummary.mat'], 'validFitSummary');