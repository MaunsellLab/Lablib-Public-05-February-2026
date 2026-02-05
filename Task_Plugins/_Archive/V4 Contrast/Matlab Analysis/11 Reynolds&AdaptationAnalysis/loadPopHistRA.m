function popHistRA = loadPopHistRA(pEntry, entry, fileHist)
%
% This function solve the problem of compiling population  histograms
% when some files have only a few (5) contrasts, and others have more (12)
% As long as the same values are tested in each (e.g., 100, 50, 25),
% this function will load the values into the appropriate locations
% The overContrast argument specifies whether this set of contrasts
% includes an overContrast stimulus.

% This function loads into a hist, whereas sumPopHist loads into a hist

popContValues = contrastValues(pEntry.conts, pEntry.contrastFactor, ...
        pEntry.overContrast);
fileContValues = contrastValues(entry.conts, entry.contrastFactor, ...
        entry.overContrast);
popHistRA = zeros(2, pEntry.conts);
popHistRA(:, :) = nan;
for fIndex = 1:entry.conts
    [y, pIndex] = min(abs(popContValues - fileContValues(fIndex)));
    popHistRA(:, pIndex) = fileHist(:, fIndex);
end