function pC = popContrastForFileContrast(fIndex, fConts, fFactor, ...
            fOverContrast, pConts, pFactor, pOverContrast);
%
% Returns the correct index for mapping a file contrast index into a 
% population contrast index


pValues = contrastValues(pConts, pFactor, pOverContrast);
fContrast = contrastFromIndex(fIndex, fConts, fFactor, fOverContrast);
[y, pC] = min(abs(pValues - fContrast));