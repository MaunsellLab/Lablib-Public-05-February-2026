function [contCor actCor respCor] = compileCorrelation(validFitSummary)

% compile a list of the correlations for the activity gain and the contrast gain on all valid files 
% for best, worst, and null parameters

% global testData;
% global contCor;
% global actCor;
% global respCor;

% setDefaultValues;
% validFit;
% 
% load ([getDataFilePath(testData) 'Summary Data/validFitSummary.mat'], 'validFitSummary');
files = length(validFitSummary);

startFile = 1;
endFile = files;

clear [contCor actCor respCor];

for fileCount = startFile:endFile;
    disp(sprintf('%3.0f of %.0f %s', fileCount, files, validFitSummary(fileCount).name));
    
    contCor.all(fileCount) = validFitSummary(fileCount).AllOri.ContGain(7);
    contCor.best(fileCount) = validFitSummary(fileCount).BestOri.ContGain(7);
    contCor.null(fileCount) = validFitSummary(fileCount).NullOri.ContGain(7);
    
    actCor.all(fileCount) = validFitSummary(fileCount).AllOri.ActGain(7);
    actCor.best(fileCount) = validFitSummary(fileCount).BestOri.ActGain(7);
    actCor.null(fileCount) = validFitSummary(fileCount).NullOri.ActGain(7);
    
    respCor.all(fileCount) = validFitSummary(fileCount).AllOri.RespGain(7);
    respCor.best(fileCount) = validFitSummary(fileCount).BestOri.RespGain(7);
    respCor.null(fileCount) = validFitSummary(fileCount).NullOri.RespGain(7);
end