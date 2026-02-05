function dParams = STCMatlab(dParams, file, trials)

% Invoked at the end of every trial.  As a free-standing function that is instantiated on each call,
% it has no way to store static variables across calls.  Instead, such values are stored in a struct, dParams.  dParams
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

% force subjectNumber to be scalar
if ~isscalar(file.subjectNumber)
    file.subjectNumber = file.subjectNumber(end);
end

% STC can use either visual or optogenetic stimulation.  If the users changes during the day, we should only
% analyze trials of the most recent sort.  To do this, we remove any trials that are not of the same stimulus
% type as the most recent trial

trialStructs = [trials(:).trial];
stimType = trialStructs(end).stimulusType;
validIndices = find([trialStructs(:).stimulusType] == stimType);
if length(trialStructs) ~= length(validIndices)
    trials = trials(validIndices);
    trialSructs = trialStructs(validIndices);
end
file.trials = size(trials, 2);              % update the number of trials

%   if file.trials >= 1 && isfield(trials(file.trials), 'rewardUL')
%    if ~isempty(trials(file.trials).rewardUL)
%       dParams.totalRewardUL = dParams.totalRewardUL + trials(file.trials).rewardUL;
%    end
%   end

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
%trialStructs = [trials(:).trial];

% Call the plotting functions. Each creates a separate subplot in the figure.

drawText(dParams, file, trials, indices);
RTHistogram(dParams, file, trials, indices);
RTPDF(dParams, file, trials, indices);
cumulativeTime(dParams, trials);
outcomesOverDay(dParams, trials, indices);
thresholdsOverDay(dParams, trials, indices);
outcomesOverTrial(dParams, file, trials, indices, trialStructs);
PlotsvStimulus(dParams, trials, trialStructs)

%RTvStimulus(dParams, trials, trialStructs);
%psychometric(dParams, trials);

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Performance Text

function drawText(dParams, file, trials, indices)

axisHandle = subplot(dParams.plotLayout{:}, 1);						% default axes are 0 to 1
set(axisHandle, 'Visible', 'off');
set(axisHandle, 'OuterPosition', [0.02 0.75, 0.25, 0.2]);
text(0.00, 1.25, 'Staircase', 'FontWeight', 'bold', 'FontSize', 16);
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
edges = linspace(-file.preStimMinMS, file.responseLimitMS, dParams.RTBins);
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
        llH = plot(double(file.responseLimitMS) * [1 1], yLimits, 'r--');
        set(llH, 'Color', 0.5 * [1 0 0]);
    end
end
set(gca, 'XLim', [-file.preStimMinMS file.responseLimitMS]);
xlabel('Time Relative to Stimulus');
title('Reaction Times');
end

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
if isempty(indices.miss)                 % misses needed to show upper limit on hits
    missRTs = -10000;                    % make sure we don't get an empty matrix from histc
else
    missRTs = ones(1, length(indices.miss)) * 100000;
end
subplot(dParams.plotLayout{:}, 4);
cla;
cdfplot([correctRTs wrongRTs missRTs]);
set(gca, 'XLim', [-file.preStimMinMS file.responseLimitMS], 'YLim', [0 1]);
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
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Plots versus Stimulus Intensity %%%

function PlotsvStimulus(dParams, trials, trialStructs)

kPlotBins = 11;
numTrials = length(trials);
if trials(end).trial.stimulusType == 0      % kGaborType
    maxValue = trials(end).blockStatus.maxContrastPC;
else                                        % kOptoType
    maxValue = trials(end).blockStatus.maxPowerMW;
end
bins = zeros(numTrials, 1);
for b = 1:numTrials
    bins(b) = round(trialStructs(b).stimulusValue / maxValue * kPlotBins);
end
hit = [trials(:).trialEnd] == 0;
miss = [trials(:).trialEnd] == 2;
RTMean = zeros(kPlotBins, 1);
RTSE = zeros(kPlotBins, 1);
n = zeros(kPlotBins, 1);
hits = zeros(kPlotBins, 1);
for b = 1:kPlotBins
    binTrial = ([bins(:)] == b)';
    hits(b) = sum(binTrial & hit);
    n(b) = hits(b) + sum(binTrial & miss);
    correctPC(b) = sum(binTrial & hit) ./ n(b) * 100.0;
    RTMean(b) = mean([trials(binTrial & hit).reactTimeMS]);
    RTSE(b) = std([trials(binTrial & hit).reactTimeMS]) / sqrt(n(b));
end
[hitRate, pci] = binofit(hits, n);
yNeg = hitRate - pci(:, 1);
yPos = pci(:, 2) - hitRate;

% Plot performance versus stimulus value
subplot(dParams.plotLayout{:}, 5);
cla;
hold off;
errorbar(1:kPlotBins, hitRate, yNeg, yPos, '-s', 'markersize', 6, 'markerfacecolor', 'blue');
hold on;
set(gca, 'xlim', [0, kPlotBins], 'xtick', [0, kPlotBins / 2, kPlotBins], 'XTickLabel', {'0', num2str(maxValue /2 ), num2str(maxValue)});
yLimits = get(gca, 'YLim');
%set(gca, 'xlim', [0 maxValue], 'ylim', [0 yLimits(2) * 1.05]);
title('Number of Trials');
title('Hit Rates');
ylabel('Percent Correct');

% Plot RT versus stimulus value
subplot(dParams.plotLayout{:}, 8);
cla;
hold off;
errorbar(1:kPlotBins, RTMean, RTSE, '-sb', 'markersize', 6, 'markerfacecolor', 'blue', 'markeredgecolor', 'blue');
%set(gca, 'xscale', 'log', 'xgrid', 'on');
%set(gca, 'xgrid', 'on');
hold on;
set(gca, 'xlim', [0, kPlotBins], 'xtick', [0, kPlotBins / 2, kPlotBins], 'XTickLabel', {'0', num2str(maxValue /2 ), num2str(maxValue)});
yLimits = get(gca, 'YLim');
%set(gca, 'xlim', [0 maxValue], 'ylim', [0 yLimits(2) * 1.05]);
title('Mean Reaction Times');
ylabel('RT');
if trialStructs(end).stimulusType == 0
    xlabel('Contrast (%)');
else
    xlabel('Power (mW)');
end

% Plot n versus stimulus value
subplot(dParams.plotLayout{:}, 2);
cla;
hold off;
plot(1:kPlotBins, n, '-sb', 'markersize', 6, 'markerfacecolor', 'blue', 'markeredgecolor', 'blue');
hold on;
set(gca, 'xlim', [0, kPlotBins], 'xtick', [0, kPlotBins / 2, kPlotBins], 'XTickLabel', {'0', num2str(maxValue /2 ), num2str(maxValue)});
yLimits = get(gca, 'YLim');
%set(gca, 'xlim', [0 maxValue], 'ylim', [0 yLimits(2) * 1.05]);
title('Number of Trials');
%xlabel('Contrast (%)');

end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% RT versus Stimulus Intensity %%%

%function RTvStimulus(dParams, trials, trialStructs)
%
%    hit = [trials(:).trialEnd] == 0;
%    stimValueSet = unique([trialStructs(hit).contrastPC])
%    numStim = length(stimValueSet);
%    RTMean = zeros(1, numStim);
%%    RTSE = zeros(1, numStim);
%    for s = 1:length(stimValueSet)
%        stimTrial = [trialStructs(:).contrastPC] == stimValueSet(s);
%        RTMean(s) = mean([trials(stimTrial & hit).reactTimeMS]);
%        RTSE(s) = std([trials(stimTrial & hit).reactTimeMS]) / sqrt(sum(stimTrial & hit));
%    end
%    subplot(dParams.plotLayout{:}, 8);
%    cla;
%    hold off;
%    errorbar(stimValueSet, RTMean, RTSE, '-sb', 'markersize', 6, 'markerfacecolor', 'blue', 'markeredgecolor', 'blue');
%    set(gca,'xscale','log', 'xgrid', 'on');
%    hold on;
%    set(gca, 'XTickLabel',num2str(transpose(get(gca, 'XTick'))))          % get rid of scientific notation
%    yLimits = get(gca, 'YLim');
%    set(gca, 'YLim', [0 yLimits(2) * 1.05]);
%    title('Mean Reaction Times');
%    ylabel('RT');
%    trialStructs(end).stimulusType
%    if trialStructs(end).stimulusType == 0
%        xlabel('Contrast (%)');
%    else
%        xlabel('Power (mW)');
%    end
%end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Psychometric Function %%%

function psychometric(dParams, trials)

hit = [trials(:).trialEnd] == 0;                          % hit and miss trials only
miss = [trials(:).trialEnd] == 2;
stimValueSet = unique([trials(hit | miss).contrastPC]);   % each of the different contrasts tested
numStim = length(stimValueSet);                           % number different contrasts tested
if numStim == 0
    return;
end
hits = zeros(1, numStim);
n = zeros(1, numStim);
for s = 1:numStim                                         % for each stim value
    stimTrial = [trials(:).contrastPC] == stimValueSet(s);
    hits(s) = sum(stimTrial & hit);
    n(s) = hits(s) + sum(stimTrial & miss);
end
[hitRate, pci] = binofit(hits, n);
yNeg = hitRate - pci(:, 1)';
yPos = pci(:, 2)' - hitRate;

subplot(dParams.plotLayout{:}, 5);
cla;
hold off;
errorbar(stimValueSet, hitRate, yNeg, yPos, '-s', 'markersize', 6, 'markerfacecolor', 'blue');
hold on;
set(gca,'xscale','log', 'xgrid', 'on');
hold on;
xLimits = get(gca, 'XLim');
set(gca, 'XLim', [xLimits(1), min(xLimits(2), 100)]);
return;
%set(gca, 'XTickLabel',num2str(transpose(get(gca, 'XTick'))))          % get rid of scientific notation
%title(sprintf('Hit Rates, 95%% CI (n = %d - %d)', min(n), max(n)));
ylabel('Percent Correct');
end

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
end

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
end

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
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Threshold Progress Over Trials %%%

function thresholdsOverDay(dParams, trials, indices)

% not every trial saves questResults, so we might be called when none exist
if ~isfield(trials, 'questResults')
    return;
end

qResults = [trials(:).questResults];
qResults = qResults(find([qResults(:).valid] == 1));
yNeg = [qResults(:).confidenceInterval];
weakConf = find(yNeg > 10);
yNeg(weakConf) = 0;

subplot(4, 1, 4);
cla;
hold off;
errorbar(1:length(qResults), [qResults(:).threshold], yNeg, yNeg, 'b-o', 'markerfacecolor', 'blue');
xlabel('Trials');
ylabel('Threshold');
set(gca, 'ylim', [0 Inf]);
if trials(end).trial.stimulusType == 0
    unitLabel = ' %';
else
    unitLabel = ' mW';
end
title(sprintf('Threshold (%.3f%s, %d trials)', qResults(end).threshold, unitLabel, qResults(end).trials));
end
