function dParams = IDMatlab(dParams, file, trials)

% IDMatlab is invoked at the end of every trial.  As a free-standing function that is instantiated on each call,
% it has no way to store static across calls.  Instead, such values are stored in a struct, dParams.  dParams
% arrives as an empty matrix on the first call, so the first call can be identified in this way.  By returning
% dParam with essential values, they can be recovered in each call.

if (nargin == 1)                            % first call of function, initialize variables, do nothing else
    clear dParams;
%    dParams.startTimeVec = now;
    dParams.plotLayout = {4,3};
    dParams.RTBins = 10;
    figure('Units', 'inches', 'Position', [20, 5, 8.5, 11]);
    clf;
    drawText(dParams);
    return;
end


% enforce the subjectNumber as a scalar
if ~isscalar(file.subjectNumber)
file.subjectNumber = file.subjectNumber(end);
end

file.trials = size(trials, 2);              % update the number of trials

if length([trials(:).trialEnd]) ~= length(trials)
    display('Adding trialEnd to trial(s) without');
    for i = 1:length(trials)
        if isempty(trials(i).trialEnd)
            trials(i).trialEnd = -1;
        end
    end
end

% all the functions need to have the current trial ends

indices.correct = find([trials(:).trialEnd] == 0);      % correct trials
indices.fa = find([trials(:).trialEnd] == 1);           % false alarm trials
indices.miss = find([trials(:).trialEnd] == 2);         % miss trials
trialStructs = [trials(:).trial];

drawText(dParams, file, trials, indices);
RTHistogram(dParams, file, trials, indices);
RTPDF(dParams, file, trials, indices);
cumulativeTime(dParams, trials);
outcomesOverDay(dParams, 6, trials, indices);
outcomesOverTrial(dParams, file, trials, indices, trialStructs);
RTvStimulus(dParams, trials, trialStructs);
psychometric(dParams, trials, trialStructs);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Performance Text

function drawText(dParams, file, trials, indices)

axisHandle = subplot(dParams.plotLayout{:}, 1);						% default axes are 0 to 1
set(axisHandle, 'Visible', 'off');
set(axisHandle, 'OuterPosition', [0.02 0.75, 0.25, 0.2]);
text(0.00, 1.25, 'IncDec', 'FontWeight', 'bold', 'FontSize', 16);
if (nargin == 1)                                % first call of function, display task title only
    return;
end

elapsedMinutes = round((now - datenum(file.startTimeVec)) * 24 * 60);
startStr = datestr(file.startTimeVec,'mmmm dd, yyyy HH:MM');
muStr = '\mul';
pmStr = '\pm';
if file.subjectNumber == 0 || file.subjectNumber == 999
    text(0.00, 1.11, sprintf('Subject: %d', file.subjectNumber), 'FontSize', 14, 'Color', 'r');
else
    text(0.00, 1.11, sprintf('Subject: %d', file.subjectNumber), 'FontSize', 14);
end
text(0.00, 0.98, datestr(file.startTimeVec,'mmmm dd, yyyy HH:MM'));
if isfield(trials(:), 'rewardUL')
    text(0.00, 0.88, sprintf('Task active for %.0f minutes,   %.0f %s', ...
                    (trials(end).totalRunTimeS - trials(1).totalRunTimeS) / 60.0, sum([trials(:).rewardUL]), muStr));
else
    text(0.00, 0.88, sprintf('Task active for %.0f minutes',...
                    (trials(end).totalRunTimeS - trials(1).totalRunTimeS) / 60.0));
end
correctIndices = find([trials(:).trialEnd] == 0);
numCorrect = length(correctIndices);
failedIndices = find([trials(:).trialEnd] == 2);
numFailed = length(failedIndices);
earlyIndices = find([trials(:).trialEnd] == 1);
numEarly = length(earlyIndices);
totalTrials = numCorrect + numFailed + numEarly;

t2H(1) = text(0.00, 0.78, {'Trials:', 'Correct:', 'Failed:', 'Early:'});
t2H(2) = text(0.35, 0.78, {sprintf('%d', file.trials), sprintf('%d', numCorrect), sprintf('%d', numFailed), ...
                    sprintf('%d', numEarly)});
t2H(3) = text(0.60, 0.78, {' ', sprintf('%.0f%%', numCorrect / totalTrials * 100.0), ...
        sprintf('%.0f%%', numFailed / totalTrials * 100.0), sprintf('%.0f%%', numEarly / totalTrials * 100.0)});
set(t2H, 'VerticalAlignment', 'top', 'HorizontalAlignment', 'left');
set(gcf, 'Visible', 'on');

if trials(end).trial.syntheticData == 1
    text(0.00, 0.32, 'Synthetic Data', 'FontSize', 14, 'Color', 'r', 'FontWeight', 'bold');
end

 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 %%% RT Histogram %%%

 function RTHistogram(dParams, file, trials, indices)
 if isempty(indices.correct)
     correctRTs = -10000;                  % make sure we don't get an empty matrix from histc
 else
     correctRTs = [trials(indices.correct).reactTimeMS];
 end
 if isempty(indices.fa)
     wrongRTs = -10000;                  % make sure we don't get an empty matrix from histc
 else
     wrongRTs = [trials(indices.fa).reactTimeMS];
 end
 subplot(dParams.plotLayout{:}, 7);
 cla;
 hold on;
 timeLimit = min(file.responseLimitMS, 5000);
 edges = linspace(-1000, timeLimit, dParams.RTBins);
 nCorrect = histc(correctRTs, edges);
 nWrong = histc(wrongRTs, edges);
 if sum(nCorrect) + sum(nWrong) > 0
     binSize = edges(2) - edges(1);
     bH = bar(edges + binSize / 2, [nWrong(:), nCorrect(:)], 'stacked');
     set(bH, 'BarWidth', 1, 'LineStyle', 'none');
     set(bH(1), 'FaceColor', [0.6 0 0]);
     set(bH(2), 'FaceColor', [0 0 0.6]);
     if max([nWrong, nCorrect] > 50)         % re-bin on next plot?
        dParams.RTBins = min([dParams.RTBins * 2, 100]);
     end
     yLimits = get(gca, 'YLim');                % vertical line at stimulus on
     plot([0 0], yLimits, 'k');
     if isfield(file, 'tooFastMS')
        llH = plot(double(file.tooFastMS) * [1 1], yLimits, 'k--');
        set(llH, 'Color', 0.5 * [0 1 0]);
     end
     if isfield(file, 'responseLimitMS')
        llH = plot(double(file.responseLimitMS) * [1 1], yLimits, 'r--');
        set(llH, 'Color', 0.5 * [1 0 0]);
     end
 end
 set(gca, 'XLim', [-1000 timeLimit]);
 xlabel('Time Relative to Stimulus');
 title('Reaction Times');

 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 %%% RT PDF %%%

 function RTPDF(dParams, file, trials, indices)

 if isempty(indices.correct)
     correctRTs = -10000;                  % make sure we don't get an empty matrix from histc'
 else
     correctRTs = [trials(indices.correct).reactTimeMS];
 end
 if isempty(indices.fa)
    wrongRTs = -10000;                    % make sure we don't get an empty matrix from histc
 else
    wrongRTs = [trials(indices.fa).reactTimeMS];
 end
 if isempty(indices.miss)
    missRTs = -10000;                    % make sure we don't get an empty matrix from histc
 else
    missRTs = ones(1, length(indices.miss)) * 100000;
 end
 subplot(dParams.plotLayout{:}, 4);
 cla;
%cdfplot([trials(:).reactTimeMS]);
 cdfplot([correctRTs wrongRTs missRTs]);
 timeLimit = min(file.responseLimitMS, 5000);
 set(gca, 'XLim', [-1000 timeLimit], 'YLim', [0 1]);
 hold on;
 yLimits = get(gca, 'YLim');
 plot([0 0], yLimits, 'k');
 if isfield(file, 'tooFastMS')
     llH = plot(double(file.tooFastMS) * [1 1], yLimits, 'k--');
     set(llH, 'Color', 0.5 * [0 1 0]);
 end
 if isfield(file, 'responseLimitMS')
     llH = plot(double(file.responseLimitMS) * [1 1], yLimits, 'r--');
     set(llH, 'Color', 0.5 * [1 0 0]);
 end
 title('Cumulative Reaction Times');
 xlabel('');
 ylabel('');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% RT versus Stimulus Intensity %%%

function RTvStimulus(dParams, trials, trialStructs)

hit = [trials(:).trialEnd] == 0;
if sum(hit) == 0                        % need some hits for code logic, nothing to plot otherwise.
    return
end
miss = [trials(:).trialEnd] == 2;
basePower = max(unique([trialStructs(:).powerBaseMW]));
baseContrast = max(unique([trialStructs(:).visualBasePC]));
visStimValueSet = unique([trialStructs(hit).visualStimPC] - [trialStructs(hit).visualBasePC]);
powStimValueSet = unique([trialStructs(hit).powerStimMW] - [trialStructs(hit).powerBaseMW]);
visualAndLaser = baseContrast > 0 & max(visStimValueSet) ~= 0;      % visual stimulation
if visualAndLaser
    redTrials = ([trialStructs(:).powerStimMW] - [trialStructs(:).powerBaseMW]) ~= 0;       % laser trials
    blueTrials = [trialStructs(:).powerStimMW] == 0 & [trialStructs(:).powerBaseMW] == 0;   % no laser trials
    numStim = length(visStimValueSet);
    stimValues = [trialStructs(:).visualStimPC];
    stimValueSet = visStimValueSet;
    stimBases = [trialStructs(:).visualBasePC];
    baseValue = baseContrast;
    xLabel = 'Contrast Step (%)';
else
    redTrials = [trialStructs(:).powerStimMW] > [trialStructs(:).powerBaseMW];              % increment trials
    blueTrials = [trialStructs(:).powerStimMW] < [trialStructs(:).powerBaseMW];             % decrement trials
    numStim = length(powStimValueSet);
    powStimValueSet = unique([trialStructs(hit | miss).powerStimMW] - [trialStructs(hit | miss).powerBaseMW]);
    stimValues = [trialStructs(:).powerStimMW];
    stimValueSet = powStimValueSet;
    stimBases = [trialStructs(:).powerBaseMW];
    baseValue = max(unique([trialStructs(:).powerBaseMW]));
    xLabel = 'Power Step (mW)';
end
redRTMean = zeros(1, numStim);
redRTSE = zeros(1, numStim);
blueRTMean = zeros(1, numStim);
blueRTSE = zeros(1, numStim);
for s = 1:length(stimValueSet)
    stimTrial = [trialStructs(:).visualStimPC] - [trialStructs(:).visualBasePC] == visStimValueSet(s);
    redRTMean(s) = mean([trials(stimTrial & hit & redTrials).reactTimeMS]);
    redRTSE(s) = std([trials(stimTrial & hit & redTrials).reactTimeMS]) / sqrt(sum(stimTrial & hit & redTrials));
    blueRTMean(s) = mean([trials(stimTrial & hit & blueTrials).reactTimeMS]);
    blueRTSE(s) = std([trials(stimTrial & hit & blueTrials).reactTimeMS]) / sqrt(sum(stimTrial & hit & blueTrials));
end
subplot(dParams.plotLayout{:}, 8);
cla;
hold off;
errorbar(stimValueSet, redRTMean, redRTSE, '-sr', 'markersize', 6, 'markerfacecolor', 'red');
set(gca,'xscale','linear', 'xgrid', 'on');
hold on;
errorbar(stimValueSet, blueRTMean, blueRTSE, '-sb', 'markersize', 6, 'markerfacecolor', 'blue');

if min(stimValueSet) ==  max(stimValueSet) || min(stimValueSet) > 0 || max(stimValueSet) < 0
    set(gca, 'xlim', [min(stimValueSet) - 1, max(stimValueSet) + 1]);
else
    set(gca, 'xlim', [min(stimValueSet), max(stimValueSet)] * 1.2);
end
set(gca, 'XTickLabel', num2str(transpose(get(gca, 'XTick'))));
yLimits = get(gca, 'YLim');
set(gca, 'YLim', [0 yLimits(2) * 1.05]);
title('Mean Reaction Times');
ylabel('RT');
xlabel(xLabel);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Psychometric Function %%%
                        
function psychometric(dParams, trials, trialStructs)
                        
hit = [trials(:).trialEnd] == 0;
if sum(hit) == 0                        % need some hits for code logic, nothing to plot otherwise.
    return
end
miss = [trials(:).trialEnd] == 2;
baseContrast = max(unique([trialStructs(:).visualBasePC]));
visStimValueSet = unique([trialStructs(hit | miss).visualStimPC] - [trialStructs(hit | miss).visualBasePC]);
powStimValueSet = unique([trialStructs(hit).powerStimMW] - [trialStructs(hit).powerBaseMW]);
visualAndLaser = baseContrast > 0 & max(visStimValueSet) ~= 0;      % visual stimulation
if visualAndLaser
    redTrials = ([trialStructs(:).powerStimMW] - [trialStructs(:).powerBaseMW]) ~= 0;       % laser trials
    blueTrials = [trialStructs(:).powerStimMW] == 0 & [trialStructs(:).powerBaseMW] == 0;   % no laser trials
    numStim = length(visStimValueSet);
    stimValues = [trialStructs(:).visualStimPC];
    stimValueSet = visStimValueSet;
    stimBases = [trialStructs(:).visualBasePC];
    baseValue = baseContrast;
else
    redTrials = [trialStructs(:).powerStimMW] > [trialStructs(:).powerBaseMW];              % increment trials
    blueTrials = [trialStructs(:).powerStimMW] < [trialStructs(:).powerBaseMW];             % decrement trials
    numStim = length(powStimValueSet);
    powStimValueSet = unique([trialStructs(hit | miss).powerStimMW] - [trialStructs(hit | miss).powerBaseMW]);
    stimValues = [trialStructs(:).powerStimMW];
    stimValueSet = powStimValueSet;
    stimBases = [trialStructs(:).powerBaseMW];
    baseValue = max(unique([trialStructs(:).powerBaseMW]));
end
redHits = zeros(1, numStim);
redN = zeros(1, numStim);
blueHits = zeros(1, numStim);
blueN = zeros(1, numStim);
for s = 1:numStim                                          % for each stim value
    stimTrial = stimValues - stimBases == stimValueSet(s);
    redHits(s) = sum(stimTrial & hit & redTrials);
    redN(s) = redHits(s) + sum(stimTrial & miss & redTrials);
    blueHits(s) = sum(stimTrial & hit & ~redTrials);
    blueN(s) = blueHits(s) + sum(stimTrial & miss & blueTrials);
end
[redHitRate, redPCI] = binofit(redHits, redN);
[blueHitRate, bluePCI] = binofit(blueHits, blueN);
redYNeg = redHitRate - redPCI(:, 1)';
blueYNeg = blueHitRate - bluePCI(:, 1)';
redYPos = redPCI(:, 2)' - redHitRate;
blueYPos = bluePCI(:, 2)' - blueHitRate;
subplot(dParams.plotLayout{:}, 5);
cla;
errorbar(stimValueSet, blueHitRate, blueYNeg, blueYPos, '-s', 'markersize', 6,  'markerfacecolor', 'b');
hold on;
errorbar(stimValueSet, redHitRate, redYNeg, redYPos, '-rs', 'markersize', 6,  'markerfacecolor', 'r');
set(gca,'xscale','linear', 'xgrid', 'on');

if min(stimValueSet) ==  max(stimValueSet) || min(stimValueSet) > 0 || max(stimValueSet) < 0
    xLimits = [min(stimValueSet) - 1, max(stimValueSet) + 1];
else
    xLimits = [min(stimValueSet), max(stimValueSet)] * 1.2;
end
set(gca, 'XLim', xLimits);
misses = length(miss);
missRate = misses/ (misses + length(hit));
falseHitRate = trials(end).falseHitRate / (trials(end).falseHitRate + missRate);
plot(xLimits, [falseHitRate, falseHitRate], 'k:');
title(sprintf('Hits 95%% CI (n = %d - %d)', min([redN, blueN]), max([redN, blueN])));
set(gca, 'ylim', [0 1]);
ylabel('Percent Correct');
hold off;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Work Time Efficiency %%%

function cumulativeTime(dParams, trials)

minRunTimeS = [trials(:).minRunTimeS] - trials(1).minRunTimeS;
totalRunTimeS = [trials(:).totalRunTimeS] - trials(1).totalRunTimeS;
axisHandle = subplot(dParams.plotLayout{:}, 3);
cla;
hold off;
plot(totalRunTimeS / 60.0, minRunTimeS / 60.0, 'b-', 'linewidth', 1.0);
hold on;
xlabel('Actual work time (min)');
ylabel('Ideal work time (min)');
a = axis;
limit = max(a(2), a(4));
set(axisHandle, 'xlim', [0, limit], 'ylim', [0, limit]);
plot([0, limit], [0, limit], 'k--');
efficiency =  mean(minRunTimeS) / mean(totalRunTimeS);
plot([0, limit], [0, limit * efficiency], 'k:');
title(sprintf('Work Efficiency %.0f%%', efficiency * 100.0));

 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 %%% Trial Outcomes Within Trials %%%

 function outcomesOverTrial(dParams, file, trials, indices, trialStructs)

 preStimMS = [trialStructs(:).preStimMS];
 hitTimes = preStimMS(indices.correct);
 faTimes = preStimMS(indices.fa);
 missTimes = preStimMS(indices.miss);
 if isempty(hitTimes)
     hitTimes = -10000;
 end
 if isempty(faTimes)
     faTimes = -10000;
 end
 if isempty(missTimes)
     missTimes = -10000;
 end

 % histc uses edges in a ridiculous way.  The first and last edge limit the range, but the bin edges used in between
 % aren't the remaining values.  They are the spots halfway between the remaining values.  Absurd.  This is presumably
 % why Matlab recommends histcounts.  But we don't have that function on all our versions of Matlab.  We set the bin
 % edges up so that there are 2 small bins on either side of the range, which we will merge at the end of the counting.

 trialBins = max(10, length(trials) / 20);              % 10 or more bins
 binWidth = file.preStimMaxMS / trialBins;              % binWidth in MS
 edges = [0.0, linspace(0.5 * binWidth, file.preStimMaxMS - 0.5 * binWidth, trialBins), file.preStimMaxMS];
 counts = hist(hitTimes, edges);
 nHits = [counts(1) + counts(2), counts(3:end-2), counts(end-1) + counts(end)];
 counts = hist(faTimes, edges);
 nFAs = [counts(1) + counts(2), counts(3:end-2), counts(end-1) + counts(end)];
 counts = hist(missTimes, edges);
 nMisses = [counts(1) + counts(2), counts(3:end-2), counts(end-1) + counts(end)];
 nTotal = nHits + nFAs + nMisses;
 if sum(nTotal) < 1                                     % no counts yet?
     return;
 end

 pHits = nHits ./ nTotal;                               % proportions of hits, FAs and misses
 pFAs = nFAs ./ nTotal;
 pMisses = nMisses ./ nTotal;
 subplot(dParams.plotLayout{:}, 9);
 cla;
 hold on;
 set(gca, 'XLim', [1 trialBins]);
 set(gca,'XTick', [1, trialBins]);
 set(gca,'XTickLabel',{'0', sprintf('%d', file.preStimMaxMS)});
 xlabel('Time of stimulus onset (ms)');
 ylabel('Proportion of trials');
 set(gca, 'YLim', [0 1]);
 set(gca,'YTick', [0, 1]);
 title('Outcomes Over Trial');

 plot(pHits, 'color', [0.0, 0.7, 0.0], 'lineWidth', 1);
 plot(pFAs, 'color', [0.9, 0.0, 0.0], 'lineWidth', 1);
 plot(pMisses, 'color', [0.6, 0.4, 0.2], 'lineWidth', 1);
 xPos = file.preStimMinMS / file.preStimMaxMS * trialBins + 1;
 plot([xPos, xPos], [0, 1], 'k:');
 
 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 %%% Trial Outcomes Over Day %%%

 function outcomesOverDay(dParams, plotIndex, trials, indices)
 
 numTrials = length(trials);
 hits = zeros(1, numTrials);
 fas = zeros(1, numTrials);
 misses = zeros(1, numTrials);
 hits(indices.correct) = 1;
 fas(indices.fa) = 1;
 misses(indices.miss) = 1;
 
 subplot(dParams.plotLayout{:}, plotIndex);
 cla;
 hold on;
 plot(smooth(hits, ceil(numTrials / 5), 'lowess'), 'color', [0.0, 0.7, 0.0], 'lineWidth', 1);
 plot(smooth(fas, ceil(numTrials / 5), 'lowess'), 'color', [0.9, 0.0, 0.0], 'lineWidth', 1);
 plot(smooth(misses, ceil(numTrials / 5), 'lowess'), 'color', [0.6, 0.4, 0.2], 'lineWidth', 1);
 
 xlabel('Trials');
 ylabel('Proportion of trials');
 set(gca, 'YLim', [0 1]);
 set(gca,'YTick', [0, 1]);
 title('Outcomes Over Day');

