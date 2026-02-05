function [avgContRates, avgContSD, avgContSE] = contrastAvg(meanRates, sdRates, seRates);
%Return the responses to contrasts averages over all orientations 

if (length(size(meanRates)) < 3)
    avgContRates = [];
    avgContSD = [];
    avgContSE = [];
else
    temp = size(meanRates);
	avgContRates = reshape(mean(meanRates, 2), temp(1), temp(3));
	temp = size(sdRates);
	avgContSD = reshape(mean(sdRates, 2), temp(1), temp(3));
	temp = size(seRates);
	avgContSE = reshape(mean(seRates, 2), temp(1), temp(3));
end