function [fitAvg] = doAllFits(contrastValues, avgRate, avgSD);
global funcName;

fitName = {'contrastGain', 'activityGain', 'responseGain'};

%     for c = 1:entry.conts;
%         contValues(c) = contrastFromIndex(c, entry.conts, ...
%                     entry.contrastFactor, entry.overContrast);
% 	end

% Do the fits for the two attention states treated independently

% fitAvg = zeros(1, 7);              % 2 attentions, 4 parameters
% fitBest = zeros(2, 7);
% fitWorst = zeros(2, 7);
% for a = 1:2    
% a = 1;

    fitAvg = fitOneState(contrastValues, avgRate, avgSD);
%     varExplained = varianceExplained(entry, avgRate, x);
%     fitCorr = fitCorrelation(entry, avgRate, x);
%     fitAvg = [x varExplained fitCorr];
%     x = fitOneState(contValues, avgRate(a,:), avgSD(a,:));
%     varExplained = varianceExplained(entry, avgRate(a,:), x);
%     fitCorr = fitCorrelation(entry, avgRate(a,:), x);
%     fitAvg(a,:) = [x varExplained fitCorr];
%     x = fitOneState(contValues, bestRate(a,:), bestSD(a,:));
%     varExplained = varianceExplained(entry, bestRate(a,:), x);
%     fitCorr = fitCorrelation(entry, bestRate(a,:), x);
%     fitBest(a,:) = [x varExplained fitCorr];
%     x = fitOneState(contValues, worstRate(a,:), worstSD(a,:));
%     varExplained = varianceExplained(entry, worstRate(a,:), x);
%     fitCorr = fitCorrelation(entry, worstRate(a,:), x);
%     fitWorst(a,:) = [x varExplained fitCorr];
% end
% 
% % Do the different fits for the two attention states treated together
% 
% fit2Avg = zeros(3, 7);              % 3 fit types, 5 parameters (attention gain added)
% fit2Best = zeros(3, 7);
% fit2Worst = zeros(3, 7);
% avgCoef = zeros(3, 5);
% bestCoef = zeros(3, 5);
% worstCoef = zeros(3, 5);
% 
% values = zeros(2 * entry.conts, 4);	% predicted y values; data and 3 model types
% 
% for f = 1:3
%     avgCoef(f,:) = fitTwoStates(contValues, avgRate, avgSD, fitName{f});
%     varExplained = twoVarianceExplained(entry, avgRate, avgCoef(f,:), funcName{f});
%     fitCorr = twoFitCorrelation(entry, avgRate, avgCoef(f,:), funcName{f});
%     fit2Avg(f,:) = [avgCoef(f,:) varExplained fitCorr];
% 
%     bestCoef(f,:) = fitTwoStates(contValues, bestRate, bestSD, fitName{f});
%     varExplained = twoVarianceExplained(entry, bestRate, bestCoef(f,:), funcName{f});
%     fitCorr = twoFitCorrelation(entry, bestRate, bestCoef(f,:), funcName{f});
%     fit2Best(f,:) = [bestCoef(f,:) varExplained fitCorr]; 
% 
%     worstCoef(f,:) = fitTwoStates(contValues, worstRate, worstSD, fitName{f});
%     varExplained = twoVarianceExplained(entry, worstRate, worstCoef(f,:), funcName{f});
%     fitCorr = twoFitCorrelation(entry, worstRate, worstCoef(f,:), funcName{f});
%     fit2Worst(f,:) = [worstCoef(f,:) varExplained fitCorr];
% end
% 
% % Make a correlation matrix with entries: Data ContrastGain ActivityGain
% % ResponseGain.  The correlation is points at the actual contrast values.
% % For the data versus model it is simply the correlations (each data point
% % matched to the appropriate model prediction (attention taken into
% % account).  For the others, it is the correlation between models.  These
% % correlations are needed for computing the partial correlations of the
% % data to the models.
% 
% avgCorr = doFitCorrelations(entry, contValues, avgRate, avgCoef);
% bestCorr = doFitCorrelations(entry, contValues, bestRate, bestCoef);
% worstCorr = doFitCorrelations(entry, contValues, worstRate, worstCoef);



function correlation = doFitCorrelations(entry, contValues, responses, coef);

% load the data points and model predictions

for c = 1:entry.conts                     
    for (a = 1:2)
        values(c + (a - 1) * entry.conts, 1) = responses(a, c);  % responses
        values(c + (a - 1) * entry.conts, 2) = responseCGain(contValues(c), a, coef(1, :));
        values(c + (a - 1) * entry.conts, 3) = responseAGain(contValues(c), a, coef(2, :));
        values(c + (a - 1) * entry.conts, 4) = responseRGain(contValues(c), a, coef(3, :));
    end
end
correlation = corr(values);
