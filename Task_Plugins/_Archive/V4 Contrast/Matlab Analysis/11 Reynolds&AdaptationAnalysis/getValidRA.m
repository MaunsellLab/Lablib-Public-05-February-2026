function [validSummary] = getValidRA(summaryRA)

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
global requiredModulation;
global requiredMaxC50;
global requiredMinC50;
global requiredCountStartMS;
global requiredCountStopMS;
global requiredSPhase;
global condition;

validSummary = [];

if (requiredMaxC50 > 0 | requiredMinC50 > 0) 
    load([getDataFilePath 'Summary Data/FitSummaryRA.mat'], 'fitSummaryRA');
end

for (index = 1:length(summaryRA))
    valid = 0;
    validS = 0;
    entry = summaryRA(index);
    for (i = 1:length(allowedConts))
        if (allowedConts(i) == entry.conts & ...
            allowedOris(i) == entry.oris & ...
            allowedOverContrasts(i) == entry.overContrast & ...
            min(min(min(entry.n))) >= requiredN(i) & ...
            (abs(allowedContrastFactor(i) - entry.contrastFactor) / ...
                                entry.contrastFactor) < 0.01);
            valid = 1;
        end
        if requiredSPhase(i) == entry.sPhaseDeg
            validS = 1;
        end
    end
    if (valid == 0)
        continue;
    end
    if (validS == 0)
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
        disp(entry.name);
        for f = 1:length(fitSummaryRA)
		    if (strcmp(fitSummaryRA(f).name, entry.name) == 1)
                disp(f)
                if (fitSummaryRA(f).BestOri.Attend(4) < requiredMinC50)
                    valid = 0;
                end
			    break;
            end
        end
	end
    if (requiredMaxC50 > 0 & valid == 1)
        for f = 1:length(fitSummaryRA)
		    if (strcmp(fitSummaryRA(f).name, entry.name) == 1)
                if (fitSummaryRA(f).BestOri.Attend(4) > requiredMaxC50)
                    valid = 0;
                end
			    break;
            end
        end
	end

    if (valid == 0)
        continue;
    end
    
    if (requiredModulation ~= 0)
        if (requiredModulation > 0)
           modulation = mean(mean(entry.meanRates(1,:,:))) / ...
                        mean(mean(entry.meanRates(2,:,:)));
        else
           modulation = mean(mean(entry.meanRates(2,:,:))) / ...
                        mean(mean(entry.meanRates(1,:,:)));     
        end
        if (modulation < abs(requiredModulation))
            continue;
        end
    end
         
    validSummary = [validSummary entry];
end
