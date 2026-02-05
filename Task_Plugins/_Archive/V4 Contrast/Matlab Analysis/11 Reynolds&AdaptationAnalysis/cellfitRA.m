function [validSummary] = cellfitRA(summaryRA)
% Fit a function to the contrast response at the best orientation 

global allowedConts;
global allowedContrastFactor;
global allowedOris;
global allowOverContrasts;
global plotSpecs;
global plotPreTimeMS;
global plotPostTimeMS;
global requiredN;
global requiredContrastFactor;
global requiredStimulusMS;
global requiredMaxResponse;
global requiredMinResponse;
global requiredMaxC50;
global requiredMinC50;
global requiredCountStartMS;
global requiredCountStopMS;
global requiredSPhase;
global maxPAttend;
global testData;
global funcName;

setDefaultValues;

funcName = {'responseCGain', 'responseAGain', 'responseRGain'};
yText = {'Contrast Gain', 'Activity Gain', 'Response Gain'};

doPlots = 1;                    % set to 1 make plots
doPrints = 0;				% set to 1 make prints
firstPrintFigure = 1;
lastPrintFigure = 1;

plotSpecs.rowGap = 0.025;
plotSpecs.colGap = 0.050;
plotSpecs.leftMargin = 0.10;
plotSpecs.topMargin = 0.15;
plotSpecs.rightMargin = 0.05;
plotSpecs.bottomMargin = 0.05;
plotSpecs.cols = 1;
plotSpecs.rows = 4;

plotPreTimeMS = 50;
plotPostTimeMS = 225;

% Get a list of all the valid data files

try
    load([getDataFilePath(testData) 'Summary Data/FitSummaryRA.mat'],...
                'fitSummaryRA');
    for (f = 1:length(fitSummaryRA))
        c50(f) = fitSummaryRA(f).Ori.Attend(4);
    end
%     requiredMaxC50 = median(c50);
catch
    fitSummaryRA = [];
end

load([getDataFilePath(testData) 'Summary Data/SummaryRA.mat'], 'summaryRA');
[validSummary] = getValidRA(summaryRA);

files = length(validSummary);

pConts = max(allowedConts); 
pContrastFactor = allowedContrastFactor(max(find(allowedConts == pConts)));
if (pConts == 12)
    pConts = pConts - 1;
end
pEntry.conts = pConts;
pEntry.contrastFactor = pContrastFactor;
pEntry.overContrast = false;
pEntry.files = files;
startFile = 1;
endFile = files;

% Allocate memory for population responses.  We will strip any overContrast
% values from the data, so we reduce the maximum number by 1 if there is 
% overContrast

popOriRate = zeros(files, 2, pConts);
popOriSD = zeros(files, 2, pConts);

popOriNormRate = zeros(files, 2, pConts);
popOriNormSD = zeros(files, 2, pConts);

for fileCount = startFile:endFile;
	file = [];
	trials = [];
    entry = validSummary(fileCount);
    if (abs(entry.contrastFactor - summaryRA(fileCount).contrastFactor) ...
				 / summaryRA(fileCount).contrastFactor < 0.01)
        entry.contrastFactor = summaryRA(fileCount).contrastFactor;
    end
	disp(sprintf('%3.0f of %.0f %s', fileCount, files, entry.name));
	load([getDataFilePath(testData) entry.name]);
    baseOri = file.gabor.orientationDeg;
    [bestOriIndex bestContrastIndex] = getBestResp(entry.meanRates);
 
% Compile the spike counts for this file

	[hists, n, countSum, countSumsq] = compileResponses(file, trials);
    if (entry.overContrast)
        [a, o, c] = size(n);
        n = n(1:a, 1:o, 1:c - 1);
        countSum = countSum(1:a, 1:o, 1:c - 1);
        countSumsq = countSumsq(1:a, 1:o, 1:c - 1);
        entry.conts = entry.conts - 1;
        entry.overContrast = false;
    end
	factor = ((requiredCountStopMS - requiredCountStartMS) / 1000.0);
	meanRates = (countSum ./ n) / factor;
	if  (min(min(n)) > 1)
		sdRates = sqrt((countSumsq - countSum .* countSum ./ n) ./ (n - 1.0)) / factor;
		seRates = sdRates ./ sqrt(n);
	else
		sdRates = zeros(entry.oris, 2, entry.conts);
		seRates = zeros(entry.oris, 2, entry.conts);
    end


 [oriRate, oriSD, oriSE] = contrastAvg(meanRates, sdRates, seRates);        
    

% Sum into the population average responses
% We are making a concession: only 11 or 5 contrasts.  This could be
% generalized in the future, but there seems little reason to be general
% now

    if (entry.conts <= pConts)
        f = fileCount - startFile + 1;              % in case we are testing and not starting at file 1
        popOriRate(f, :, :) = loadPopHistRA(pEntry, entry, oriRate);
        popOriSD(f, :, :) = loadPopHistRA(pEntry, entry, oriSD);
        popOriNormRate(f, :, :) = loadPopHistRA(pEntry, entry, (oriSD(:, :) / (max(max(oriRate)))));
        maxValue = (max(max(oriSD)));
        if (maxValue > 0)
            popOriNormSD(f, :, :) = loadPopHistRA(pEntry, entry, (oriRate(:, :) / maxValue));
        end
    end

    % Do the fits for all methods

[fitOri, fit2Ori] = doAllFitsRA(entry, oriRate, oriSD);
fitSummaryRA = loadFitSummaryRA(fitSummaryRA, entry.name, ...
            fitOri, fit2Ori);
   
% Plot the results

    if (doPlots)
        setUpCellFigure(1, file, n);
        maxValue = max(max(max(meanRates))) * 1.1;
        maxValue = max([maxValue 1]);	
        plotOneStatesRA(entry, maxValue, oriRate, oriSE, fitOri);
        for f = 1:3
     		plotTwoStatesRA(entry, maxValue, f, oriRate, oriSE, fit2Ori(f,:), funcName{f}, yText{f});
        end
	    drawnow;
		if (doPrints)
			printFigures(firstPrintFigure, lastPrintFigure);
		end
    end
end

% % Do the following if you want the fits to be based only on the 5 data
% % points
% 
% onlyFive = false;
% if (onlyFive) 
%     entry.conts = 5;
%     entry.contrastFactor = 4;
%     popOriRate = popOriRate(:,:,[1 2 5 8 11]); 
% end
% 
% 
% % Do the population fits
% 
% if (doPlots & (files > 1))
% 	setUpPopFigure(2, files);
%     populationFitRA(pEntry, popOriRate, funcName, yText);
% 	
% 	% Do sample plots with each cell normalized to its best
% 	
% 	setUpPopFigure(3, files);
% 	for f = 1:files
%         popOriRate(f,:,:) = popOriRate(f,:,:) / max(max(popOriRate(f, :, :)));
% 	end
% 	populationFitRA(pEntry, popOriRate, funcName, yText);
% end
% 
% if (doPrints)
% 	printFigures(firstPrintFigure, lastPrintFigure);
% end
	
save([getDataFilePath(testData) 'Summary Data/FitSummaryRA.mat'], 'fitSummaryRA');