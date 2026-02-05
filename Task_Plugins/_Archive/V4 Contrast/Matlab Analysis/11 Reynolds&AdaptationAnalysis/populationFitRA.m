function populationFitRA(pEntry, ori, funcName, yText)
% Given arrays containing the results from the different cells,
% fit functions to the population response

oriRate = reshape(nanmean(ori), 2, pEntry.conts);     % get the mean responses, shaped for Attend X Cont
for (a = 1:2)           % get the SDs and SEs
    for (c = 1:pEntry.conts)
		oriSD(a, c) = nanstd(ori(:, a, c));
		
% For reasons I haven't explored, the fit won't work if the SD is
% extremely small (e.g., <e-10).  This happens only when testing
% with a bunch of identical values (for other reasons I don't understand).

        if (oriSD(a, c) < 1e-10)
            oriSD(a, c) = 0.0;
        end        
    end
end
oriSE = oriSD / sqrt(pEntry.files);

% Do the fits, weighting each point equally

[fitOri, fit2Ori] = doAllFitsRA(pEntry, oriRate, oriSD);

% Plot the results

maxValue = max((max(max(oriRate))) * 1.1);	
plotOneStatesRA(pEntry, maxValue, oriRate, oriSE, fitOri);

for f = 1:3
	plotTwoStatesRA(pEntry, maxValue, f, oriRate, oriSE, fit2Ori(f,:), funcName{f}, yText{f});
end
drawnow;