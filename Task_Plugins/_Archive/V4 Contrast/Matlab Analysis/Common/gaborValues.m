function gaborValues
% Fit a function to the contrast response at the best orientation 


fakeData = false;

setDefaultValues;
load([getDataFilePath(fakeData) 'Summary Data/Summary.mat'], 'fileSummary');
[validSummary] = getValid(fileSummary);
files = length(validSummary);

gabors = cell(1, files);
for f = 1:files
    fileSummary(f).name
    load([getDataFilePath(fakeData) fileSummary(f).name]);
    gabors{f} = file.gabor;
    sf(f) = file.gabor.sf;
    eccentricity(f) = sqrt(file.gabor.azimuthDeg^2 + file.gabor.elevationDeg^2);
    sigmaDeg(f) = file.gabor.sigmaDeg;
end
save([getDataFilePath(fakeData) 'Summary Data/Gabors.mat'], 'gabors');

median(sf)
median(eccentricity)
median(sigmaDeg)