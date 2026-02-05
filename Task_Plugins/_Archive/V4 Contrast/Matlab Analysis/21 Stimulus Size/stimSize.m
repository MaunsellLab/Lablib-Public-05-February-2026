function stimSize 

% Plot population average tuning curves for contrast and orientation

global allowedOris;
global allowedContrastFactor;
global allowedConts;
global plotSpecs;
global countStartMS;
global countStopMS;
global overContrast;
global plotPreTimeMS;
global plotPostTimeMS;
global stimulusMS;

global requiredContrastFactor;
global testData;

setDefaultValues;

load([getDataFilePath(testData) 'Summary Data/Summary.mat'], 'fileSummary');
[validSummary] = getValid(fileSummary);
files = length(validSummary);
sigmaDeg = zeros(1, files);
azimuthDeg = zeros(1, files);
elevationDeg = zeros(1, files);
eccDeg = zeros(1, files);
for f = 1:files
    load([getDataFilePath(testData) validSummary(f).name], 'file');
    sigmaDeg(f) = file.gabor.sigmaDeg;
    azimuthDeg(f) = abs(file.gabor.azimuthDeg);
    elevationDeg(f) = abs(file.gabor.elevationDeg);
    eccDeg(f) = sqrt(azimuthDeg(f)^2 + elevationDeg(f)^2);
end
mean(sigmaDeg);
