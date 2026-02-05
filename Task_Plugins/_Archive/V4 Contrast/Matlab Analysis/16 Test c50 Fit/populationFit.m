function populationFit(pEntry, avg, best, worst, funcName, yText)
% Given arrays containing the results from the different cells,
% fit functions to the population response

avgRate = reshape(nanmean(avg), 2, pEntry.conts);     % get the mean responses, shaped for Attend X Cont
bestRate = reshape(nanmean(best), 2, pEntry.conts);
worstRate = reshape(nanmean(worst), 2, pEntry.conts);
for (a = 1:2)           % get the SDs and SEs
    for (c = 1:pEntry.conts)
		avgSD(a, c) = nanstd(avg(:, a, c));
		bestSD(a, c) = nanstd(best(:, a, c));
		worstSD(a, c) = nanstd(worst(:, a, c));

% For reasons I haven't explored, the fit won't work if the SD is
% extremely small (e.g., <e-10).  This happens only when testing
% with a bunch of identical values (for other reasons I don't understand).

        if (avgSD(a, c) < 1e-10)
            avgSD(a, c) = 0.0;
        end        
        if (bestSD(a, c) < 1e-10)
            bestSD(a, c) = 0.0;
        end        
        if (worstSD(a, c) < 1e-10)
            worstSD(a, c) = 0.0;
        end
        
    end
end
avgSE = avgSD / sqrt(pEntry.files);
bestSE = bestSD / sqrt(pEntry.files);
worstSE = worstSD / sqrt(pEntry.files);

% Do the fits, weighting each point equally

[fitAvg, fitBest, fitWorst, fit2Avg, fit2Best, fit2Worst] = ...
        doAllFits(pEntry, avgRate, avgSD, bestRate, bestSD, worstRate, worstSD);
 
% Plot the results

maxValue = max([((max(max(avgRate))) * 1.1) ((max(max(bestRate))) * 1.1) ...
            ((max(max(worstRate))) * 1.1) 1]);	
plotOneStates(pEntry, maxValue, avgRate, avgSE, bestRate, bestSE,...
        worstRate, worstSE, fitAvg, fitBest, fitWorst);
for f = 1:3
	plotTwoStates(pEntry, maxValue, f,  ...
            avgRate, avgSE, bestRate, bestSE, worstRate, worstSE, ...
            fit2Avg(f,:), fit2Best(f,:), fit2Worst(f,:), funcName{f}, yText{f});
end
drawnow;

