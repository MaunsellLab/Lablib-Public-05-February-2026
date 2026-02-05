function [fitOri, fit2Ori] = doAllFits(entry, oriRate, oriSD);
global funcName;

fitName = {'contrastGain', 'activityGain', 'responseGain'};

    for c = 1:entry.conts;
        contValues(c) = contrastFromIndex(c, entry.conts, ...
                    entry.contrastFactor, entry.overContrast);
	end

% Do the fits for the two attention states treated independently

    fitOri = zeros(2, 4);              % 2 attentions, 4 parameters
    for a = 1:2    
        x = fitOneStateRA(contValues, oriRate(a, :), oriSD(a, :));
        fitOri(a, :) = [x];
%         if x(2) > 0
%             varExplained = varianceExplained(entry, avgRate(a,:), x);
%             fitCorr = fitCorrelation(entry, avgRate(a,:), x);
%             
%         else
%             varExplained = 0;
%             fitCorr = 0;
%             fitAvg(a,:) = [x varExplained fitCorr];
%         end
    end

% Do the different fits for the two attention states treated together

    fit2Ori = zeros(3, 5);              % 3 fit types, 5 parameters (attention gain added)
    for f = 1:3
        x = fitTwoStatesRA(contValues, oriRate, oriSD, fitName{f});
        fit2Ori(f,:) = [x];

%         if x(2) > 0
%             varExplained = twoVarianceExplained(entry, avgRate, x, funcName{f});
%             fitCorr = twoFitCorrelation(entry, avgRate, x, funcName{f});
%         else 
%             varExplained = 0;
%             fitCorr = 0;
%             fit2Avg(f,:) = [x varExplained fitCorr];
%         end
   end
