function [bestOriIndex, bestContrastIndex] = getBestResp(meanRates, overContrast)
% return bestContrastIndex, which is the index of the contrast that
% produced the strongest overall response; and return the bestOriIndex
% which is the orientation that has the strongest overall response
if (overContrast)
    meanRates = meanRates(:, :, 1:end-1);
end
[bestRatesByContrast, bestRatesOriIndices] = max(max(meanRates, [], 1));
[maxRate bestContrastIndex] = max(bestRatesByContrast);
bestOriIndex = bestRatesOriIndices(bestContrastIndex);