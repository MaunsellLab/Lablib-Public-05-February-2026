function [bestOriIndex, bestContrastIndex] = getBestResp(meanRates)

[bestRatesByContrast, bestRatesOriIndices] = max(max(meanRates, [], 1));
[maxRate bestContrastIndex] = max(bestRatesByContrast);
bestOriIndex = bestRatesOriIndices(bestContrastIndex);