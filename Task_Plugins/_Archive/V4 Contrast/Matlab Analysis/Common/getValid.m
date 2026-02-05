function [validSummary] = getValid(summary)

global allowedOris;
global allowedConts;
global allowedContrastFactor;
global allowedOverContrasts;
global firstFileName;
global lastFileName;
global requiredN;
global requiredOris;
global requiredConts;
global requiredStimulusMS;
global requiredMaxResponse;
global requiredMinResponse;
global maxPAttend;
global requiredMaxPModulation;
global requiredMinBootPAny;                     % check whether a cell pass for any parameter
global requiredMinBootPNone;
global requiredMinModulation;
global requiredMaxModulation;
global requiredMaxRankSum;
global requiredMinRankSum;
global requiredRankSign;
global requiredMaxC50;
global requiredMinC50;
global requiredCountStartMS;
global requiredCountStopMS;
global testData;

validSummary = [];

if (requiredMaxC50 > 0 | requiredMinC50 > 0 | ...
                    sum(requiredMinBootPNone) > 0 | sum(requiredMinBootPAny) > 0) 
    load([getDataFilePath(testData) 'Summary Data/fitSummary.mat'], 'fitSummary');
    getFits = true;
else
    getFits = false;
end

for (index = 1:length(summary))
    valid = 0;
    entry = summary(index);
    
    if (getFits)
        clear fits
        for f = 1:length(fitSummary)
            if (strcmp(fitSummary(f).name, entry.name) == 1)
                fits = fitSummary(f);
                break;
            end
        end
    end
    for (i = 1:length(allowedConts))
        if (allowedConts(i) == entry.conts & ...
            allowedOris(i) == entry.oris & ...
            allowedOverContrasts(i) == entry.overContrast & ...
            min(min(min(entry.n))) >= requiredN(i) & ...
            (abs(allowedContrastFactor(i) - entry.contrastFactor) / ...
                                entry.contrastFactor) < 0.01);
            valid = 1;
        end
    end
    if (valid == 0)
        continue;
    end
    if (length(firstFileName) > 0)
        testChars = entry.name(1:length(firstFileName));
        index = min(find(testChars ~= firstFileName));
        if (~isempty(index))
            if (testChars(index) < firstFileName(index))
                continue;
            end
            
        end
    end    
    if (length(lastFileName) > 0)
        testChars = entry.name(1:length(lastFileName));
        index = min(find(testChars ~= lastFileName));
        if (~isempty(index))
            if (testChars(index) > lastFileName(index))
                continue;
            end
        end
    end
    if (~isempty(find(isnan(entry.n) == 1)))
        continue;
    end
    if (requiredStimulusMS > 0 & entry.stimulusMS ~= requiredStimulusMS)
        continue;
    end
    if (requiredMaxResponse > 0 & max(max(max(entry.meanRates))) > requiredMaxResponse)
        continue;
    end
    if (requiredMinResponse > 0 & max(max(max(entry.meanRates))) < requiredMinResponse)
        continue;
    end
    if (requiredCountStartMS ~= entry.countStartMS)
        continue;
    end
    if (requiredCountStopMS ~= entry.countStopMS)
        continue;
    end
    
% Check statistical significance of the attention effect

 	if (maxPAttend > 0)
        if (isempty(entry.anova))
        continue;
        else
            pAttend = min([entry.anova.attMain ...
                    entry.anova.attOri entry.anova.attCon]);
            if (pAttend > maxPAttend) 
                continue;
            end
        end
    end

% Check C50 limits

    if (requiredMinC50 > 0 & valid == 1) 
        if (fits.BestOri.Attend(4) < requiredMinC50)
            continue;
        end
	end
    if (requiredMaxC50 > 0 & valid == 1)
        if (fits.BestOri.Attend(4) > requiredMaxC50)
            continue;
        end
    end

    if (valid == 0)
        continue;
    end

    % Check the required modulation limits
    
    if (requiredMaxModulation ~= 0 | requiredMinModulation ~= 0)
        meanRates = entry.meanRates;
        if (entry.overContrast)
            meanRates = meanRates(:,:,1:end-1);
        end
        if (requiredMinModulation ~= 0) 
            if (requiredMinModulation > 0)
               modulation = mean(mean(meanRates(1,:,:))) / ...
                            mean(mean(meanRates(2,:,:)));
            else
               modulation = mean(mean(meanRates(2,:,:))) / ...
                            mean(mean(meanRates(1,:,:)));     
            end
            if (modulation < abs(requiredMinModulation))
                continue;
            end
        end
        if (requiredMaxModulation ~= 0)
            if (requiredMaxModulation > 0)
               modulation = mean(mean(meanRates(1,:,:))) / ...
                            mean(mean(meanRates(2,:,:)));
            else
               modulation = mean(mean(meanRates(2,:,:))) / ...
                            mean(mean(meanRates(1,:,:)));     
            end
            if (modulation >= abs(requiredMaxModulation))
                continue;
            end
        end
    end
    
    % Check the boot statistics
    
    if (sum(requiredMinBootPAny) > 0)
        if ~checkBootP(requiredMinBootPAny, fits, 'any')
            continue;
        end
    end
    if (sum(requiredMinBootPNone) > 0)
        if ~checkBootP(requiredMinBootPNone, fits, 'none')
            continue;
        end
    end

    % Check the rank sum statistic
    
    if (requiredMaxRankSum > 0)
        if ~checkRankSum(requiredMaxRankSum, requiredRankSign, entry)
            continue;
        end
    end
    if (requiredMinRankSum > 0)
        if checkRankSum(requiredMinRankSum, requiredRankSign, entry)
            continue;
        end
    end
    
    % If we've run the gauntlet, this is a valid file
    
    validSummary = [validSummary entry];
end



% Check whether this file meets the requirements for bootstrap statistics

function [result] = checkBootP(limits, fits, testType) 

tests = length(limits);
diffBoot = fits.BestOri.diffBoot;

% test whether any of the test meets its criterion

result = false;
for test = 1:tests
    if (limits(test) == 0)
        continue;
    end
    if (prctile(diffBoot(:,test)', limits(test) * 100 / 2.0) > 0 | ...
            prctile(diffBoot(:,test)', 100 - (limits(test) * 100) / 2.0) < 0)
        result = true;
        break;
    end
end
   
if (strcmp(testType, 'none'))
    result = ~result;
end
        
  
% Check whether any of the entries meet the requirement for rank sum test

function [result] = checkRankSum(minP, rankSign, entry)

result = false;
[bestOriIndex, bestContrastIndex] = getBestResp(entry.meanRates, entry.overContrast);
conts = entry.conts;
if (entry.overContrast)
    conts = conts - 1;
end
if (rankSign == 0) 
%     pLimit = 1.0 - exp(log(1.0 - minP) / conts);             % Bonferroni correction
    pLimit = minP / conts;             % Bonferroni correction
else
    pLimit = (minP * 2.0) / conts;             % Bonferroni correction
end
for c = 1:conts
    if (rankSign == 0)
        if (entry.rankSum(bestOriIndex, c) < pLimit)
            result = true;
            break;
        end
    else
        warning('off', 'MATLAB:divideByZero');
        modulation = entry.meanRates(1, bestOriIndex, c) / entry.meanRates(2, bestOriIndex, c);
        warning('on', 'MATLAB:divideByZero');
        if ((modulation > 1 & rankSign > 0) | (modulation < 1 & rankSign < 0))
            if (entry.rankSum(bestOriIndex, c) < pLimit)
                result = true;
                break;
            end
        end
    end
end

