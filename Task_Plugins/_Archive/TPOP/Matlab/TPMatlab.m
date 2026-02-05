function dParams = TPMatlab(dParams, file, trials)

% TPMatlab is invoked at the end of every trial.  As a free-standing function that is instantiated on each call,
% it has no way to store static across calls.  Instead, such values are stored in a struct, dParams.  dParams
% arrives as an empty matrix on the first call, so the first call can be identified in this way.  By returning
% dParam with essential values, they can be recovered in each call.

if (nargin == 1)                            % first call of function, initialize variables, do nothing else
    clear dParams;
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

% there's a bug causing some trials to arrive with the endTrial parameter empty.
% As a kludge for now, detect that and set them to a void, but non-empty, value.

% 170602 I think I've fixed this, so the following should no longer be needed

if length([trials(:).trialEnd]) ~= length(trials)
    display('Fixing a trial with no end')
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

% Call the plotting functions. Each creates a separate subplot in the figure.

drawText(dParams, file, trials, indices);
RTHistogram(dParams, file, trials, indices);
RTPDF(dParams, file, trials, indices);
cumulativeTime(dParams, trials);
outcomesOverDay(dParams, trials, indices);
outcomesOverTrial(dParams, file, trials, indices, trialStructs);

% TPOP might use either visual or 1P as the primary stimulus.  We need to sort out which is currently in play
% and pass only trials of that type to plots of performance versus stimulus value.

typeTrialIndices = [trialStructs(:).primaryStimType] == trialStructs(end).primaryStimType;
typeTrials = trials(typeTrialIndices);
typeIndices.correct = find([typeTrials(:).trialEnd] == 0);  % correct trials
typeIndices.miss = find([typeTrials(:).trialEnd] == 2);     % miss trials

RTvStimulus(dParams, typeTrials);
psychometric(dParams, typeTrials);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Performance Text

function drawText(dParams, file, trials, indices)

axisHandle = subplot(dParams.plotLayout{:}, 1);						% default axes are 0 to 1
set(axisHandle, 'Visible', 'off');
set(axisHandle, 'OuterPosition', [0.02 0.75, 0.25, 0.2]);
text(0.00, 1.25, 'TPOP', 'FontWeight', 'bold', 'FontSize', 16);
if (nargin == 1)                                % first call of function, display task title only
    return;
end

elapsedMinutes = round((now - datenum(file.startTimeVec)) * 24 * 60);
muStr = '\mul';
%pmStr = '\pm';
if file.subjectNumber == 0 || file.subjectNumber == 999
    text(0.00, 1.11, sprintf('Subject: %d', file.subjectNumber), 'FontSize', 14, 'Color', 'r');
else
    text(0.00, 1.11, sprintf('Subject: %d', file.subjectNumber), 'FontSize', 14);
end
text(0.00, 0.98, datestr(file.startTimeVec,'mmmm dd, yyyy HH:MM'));
text(0.00, 0.88, sprintf('%d minutes,   %.0f %s', elapsedMinutes, sum([trials(:).rewardUL]), muStr));

numCorrect = length(indices.correct);
numMiss = length(indices.miss);
numFA = length(indices.fa);
totalTrials = numCorrect + numMiss + numFA;

t2H(1) = text(0.00, 0.78, {'Trials:', 'Correct:', 'Failed:', 'Early:'});
t2H(2) = text(0.35, 0.78, {sprintf('%d', file.trials), sprintf('%d', numCorrect), sprintf('%d', numMiss), ...
                    sprintf('%d', numFA)});
t2H(3) = text(0.60, 0.78, {' ', sprintf('%.0f%%', numCorrect / totalTrials * 100.0), ...
        sprintf('%.0f%%', numMiss / totalTrials * 100.0), sprintf('%.0f%%', numFA / totalTrials * 100.0)});
set(t2H, 'VerticalAlignment', 'top', 'HorizontalAlignment', 'left');
set(gcf, 'Visible', 'on');

if file.syntheticData == 1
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
edges = linspace(-1000, 1000, dParams.RTBins);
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
    if isfield(file, 'responseTimeMS')
    llH = plot(double(file.responseTimeMS) * [1 1], yLimits, 'r--');
    set(llH, 'Color', 0.5 * [1 0 0]);
    end
end
set(gca, 'XLim', [-1000 1000]);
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
subplot(dParams.plotLayout{:}, 4);
cla;
cdfplot([trials(:).reactTimeMS]);
set(gca, 'XLim', [-1000 1000], 'YLim', [0 1]);
hold on;
yLimits = get(gca, 'YLim');
plot([0 0], yLimits, 'k');
if isfield(file, 'tooFastMS')
    llH = plot(double(file.tooFastMS) * [1 1], yLimits, 'k--');
    set(llH, 'Color', 0.5 * [0 1 0]);
end
if isfield(file, 'responseTimeMS')
    llH = plot(double(file.responseTimeMS) * [1 1], yLimits, 'r--');
   set(llH, 'Color', 0.5 * [1 0 0]);
end
title('Cumulative Reaction Times');
xlabel('');
ylabel('');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% RT versus Stimulus Intensity %%%

function RTvStimulus(dParams, trials)

hit = [trials(:).trialEnd] == 0;
probed = [trials(:).probeTrial] == 1;
notProbed = [trials(:).probeTrial] ~= 1;
stimValueSet = unique([trials(hit).primaryStimValue]);
numStim = length(stimValueSet);
probeRTMean = zeros(1, numStim);
probeRTSE = zeros(1, numStim);
noProbeRTMean = zeros(1, numStim);
noProbeRTSE = zeros(1, numStim);
for s = 1:length(stimValueSet)
    stimTrial = [trials(:).primaryStimValue] == stimValueSet(s);
    probeRTMean(s) = mean([trials(stimTrial & hit & probed).reactTimeMS]);
    probeRTSE(s) = std([trials(stimTrial & hit & probed).reactTimeMS]) / sqrt(sum(stimTrial & hit & probed));
    noProbeRTMean(s) = mean([trials(stimTrial & hit & notProbed).reactTimeMS]);
    noProbeRTSE(s) = std([trials(stimTrial & hit & notProbed).reactTimeMS]) / sqrt(sum(stimTrial & hit & notProbed));
end
subplot(dParams.plotLayout{:}, 8);
cla;
hold off;
errorbar(stimValueSet, probeRTMean, probeRTSE, '-sr', 'markersize', 6, 'markerfacecolor', 'red',...
         'markeredgecolor', 'red');
set(gca,'xscale','log', 'xgrid', 'on');
hold on;
errorbar(stimValueSet, noProbeRTMean, noProbeRTSE, '-sb', 'markersize', 6, 'markerfacecolor', 'blue', ...
         'markeredgecolor', 'blue');
set(gca, 'XTickLabel',num2str(transpose(get(gca, 'XTick'))))          % get rid of scientific notation
yLimits = get(gca, 'YLim');
set(gca, 'YLim', [0 yLimits(2) * 1.05]);
title('Mean Reaction Times');
ylabel('RT');
if trials(end).trial.primaryStimType == 1                   % primary is visual stimulus
    xlabel('Contrast (%)');
else
    xlabel('Power (mW)');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Psychometric Function %%%

function psychometric(dParams, trials)

hit = [trials(:).trialEnd] == 0;
miss = [trials(:).trialEnd] == 2;
probed = [trials(:).probeTrial] == 1;
stimValueSet = unique([trials(hit | miss).primaryStimValue]);
numStim = length(stimValueSet);
probeHits = zeros(1, numStim);
probeN = zeros(1, numStim);
noProbeHits = zeros(1, numStim);
noProbeN = zeros(1, numStim);
for s = 1:numStim                                          % for each stim value
    stimTrial = [trials(:).primaryStimValue] == stimValueSet(s);
    probeHits(s) = sum(stimTrial & hit & probed);
    probeN(s) = probeHits(s) + sum(stimTrial & miss & probed);
    noProbeHits(s) = sum(stimTrial & hit & ~probed);
    noProbeN(s) = noProbeHits(s) + sum(stimTrial & miss & ~probed);
end
[probeHitRate, pci] = binofit(probeHits, probeN);
probeYNeg = probeHitRate - pci(:, 1)';
probeYPos = pci(:, 2)' - probeHitRate;
[noProbeHitRate, pci] = binofit(noProbeHits, noProbeN);
noProbeYNeg = noProbeHitRate - pci(:, 1)';
noProbeYPos = pci(:, 2)' - noProbeHitRate;

subplot(dParams.plotLayout{:}, 5);
cla;
hold off;
errorbar(stimValueSet, noProbeHitRate, noProbeYNeg, noProbeYPos, '-s', 'markersize', 6, 'markerfacecolor', 'blue');
hold on;
errorbar(stimValueSet, probeHitRate, probeYNeg, probeYPos, '-s', 'markersize', 6, 'color', 'red',...
         'markerfacecolor', 'red');
set(gca,'xscale','log', 'xgrid', 'on');
hold on;
xLimits = get(gca, 'XLim');
axis([xLimits(1), min(xLimits(2), 100), 0, 1])
%set(gca, 'XLim', [xLimits(1), min(xLimits(2), 100)]);
%set(gca, 'YLim', [0 1]);
set(gca, 'XTickLabel',num2str(transpose(get(gca, 'XTick'))))          % get rid of scientific notation
title(sprintf('Hit Rates, 95%% CI (n = %d - %d)', min([probeN, noProbeN]), max([probeN, noProbeN])));
ylabel('Percent Correct');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Work Time Efficiency %%%

function cumulativeTime(dParams, trials)

minRunTimeS = [trials(:).minRunTimeS];
totalRunTimeS = [trials(:).totalRunTimeS];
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

trialBins = max(10, length(trials) / 100);
binWidth = file.preStimMaxMS / trialBins;
edges = [0.0, linspace(0.5 * binWidth, file.preStimMaxMS - 0.5 * binWidth, trialBins), file.preStimMaxMS];
counts = hist(hitTimes, edges);
nHits = [counts(1) + counts(2), counts(3:end-2), counts(end-1) + counts(end)];
counts = hist(faTimes, edges);
nFAs = [counts(1) + counts(2), counts(3:end-2), counts(end-1) + counts(end)];
counts = hist(missTimes, edges);
nMisses = [counts(1) + counts(2), counts(3:end-2), counts(end-1) + counts(end)];
nTotal = nHits + nFAs + nMisses;

if sum(nTotal) < 1
    return;
end
pHits = nHits ./ nTotal;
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

function outcomesOverDay(dParams, trials, indices)

numTrials = length(trials);
hits = zeros(1, numTrials);
fas = zeros(1, numTrials);
misses = zeros(1, numTrials);
hits(indices.correct) = 1;
fas(indices.fa) = 1;
misses(indices.miss) = 1;

subplot(dParams.plotLayout{:}, 6);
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
