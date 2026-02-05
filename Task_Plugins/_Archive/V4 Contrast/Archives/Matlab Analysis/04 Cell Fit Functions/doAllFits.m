function [fitAvg, fitBest, fitWorst, fit2Avg, fit2Best, fit2Worst] = ...
            doAllFits(entry, avgRate, avgSD, ...
                            bestRate, bestSD, worstRate, worstSD);
global funcName;

fitName = {'contrastGain', 'activityGain', 'responseGain'};

    for c = 1:entry.conts;
        contValues(c) = contrastFromIndex(c, entry.conts, ...
                    entry.contrastFactor, entry.overContrast);
	end

% Do the fits for the two attention states treated independently

    fitAvg = zeros(2, 6);              % 2 attentions, 4 parameters
    fitBest = zeros(2, 6);
    fitWorst = zeros(2, 6);
    for a = 1:2    
        x = fitOneState(contValues, avgRate(a,:), avgSD(a,:));
        varExplained = varianceExplained(entry, avgRate(a,:), x);
        fitAvg(a,:) = [x varExplained];
        x = fitOneState(contValues, bestRate(a,:), bestSD(a,:));
        varExplained = varianceExplained(entry, bestRate(a,:), x);
        fitBest(a,:) = [x varExplained];
        x = fitOneState(contValues, worstRate(a,:), worstSD(a,:));
        varExplained = varianceExplained(entry, worstRate(a,:), x);
        fitWorst(a,:) = [x varExplained];
    end

% Do the different fits for the two attention states treated together

    fit2Avg = zeros(3, 6);              % 3 fit types, 5 parameters (attention gain added)
    fit2Best = zeros(3, 6);
    fit2Worst = zeros(3, 6);
    for f = 1:3
        x = fitTwoStates(contValues, avgRate, avgSD, fitName{f});
        varExplained = twoVarianceExplained(entry, avgRate, x, funcName{f});
        fit2Avg(f,:) = [x varExplained];
        x = fitTwoStates(contValues, bestRate, bestSD, fitName{f});
        varExplained = twoVarianceExplained(entry, bestRate, x, funcName{f});
        fit2Best(f,:) = [x varExplained]; 
        x = fitTwoStates(contValues, worstRate, worstSD, fitName{f});
        varExplained = twoVarianceExplained(entry, worstRate, x, funcName{f});
        fit2Worst(f,:) = [x varExplained];
   end
