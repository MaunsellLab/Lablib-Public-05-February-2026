function [pHist, n] = sumPopHist(pHist, n, pFactor, pOverContrast, ...
        fHist, fFactor, fOverContrast, fBestOriIndex)
%
% This function solve the problem of compiling population histograms
% when some files have only a few (5) contrasts, and others have more (12)
% As long as the same values are tested in each (e.g., 100, 50, 25),
% this function will sum the values into the appropriate locations
% The overContrast argument specifies whether this set of contrasts
% includes an overContrast stimulus

% This function sums into a hist, whereas loadpHist writes into a hist

global allowedConts;
global allowedOris;

pOris = size(pHist, 1);
pConts = size(pHist, 3);
pValues = contrastValues(pConts, pFactor, pOverContrast);
fOris = size(fHist, 2);
fConts = size(fHist, 3);
fValues = contrastValues(fConts, fFactor, fOverContrast);

% We have to load the matrix in a piecemeal way because the orientation
% index is relative to the best index

for (a = 1:2)
    for (o = 1:fOris)
        pO = popOriForFileOri(o, fOris, fBestOriIndex, pOris);
        for (c = 1:fConts)
            pC = popContrastForFileContrast(c, fConts, fFactor, ...
                    fOverContrast, pConts, pFactor, pOverContrast);
            pHist(:, pO, a, pC) = pHist(:, pO, a, pC) + ...
                        fHist(:, o, a, c);
            n(pO, a, pC) = n(pO, a, pC) + 1;
        end
    end
end