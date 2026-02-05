function dParams = POMatlab(dParams, file, trials)

% POMatlab is invoked at the end of every trial.  As a free-standing function that is instantiated on each call,
% it has no way to store static across calls.  Instead, such values are stored in a struct, dParams.  dParams
% arrives as an empty matrix on the first call, so the first call can be identified in this way.  By returning
% dParam with essential values, they can be recovered in each call.

  if nargin < 2
    file = []; trials = [];
  end
  [inited, dParams, file, trials] = checkInitialization(dParams, file, trials);
  if inited
    drawText('Pavlop', dParams);
    return;
  end
  file.trials = size(trials, 2);              % update the number of trials

%   indices.correct = find([trials(:).trialEnd] == 0);      % correct trials
%   indices.fa = find([trials(:).trialEnd] == 1);           % false alarm trials
%   indices.miss = find([trials(:).trialEnd] == 2);         % miss trials

  indices.correct = [trials(:).trialEnd] == 0;           % correct trials
  indices.fa = [trials(:).trialEnd] == 1;                % false alarm trials
  indices.miss = [trials(:).trialEnd] == 2;              % miss trials

  trialStructs = [trials(:).trial];

  % Call the plotting functions. Each creates a separate subplot in the figure.

  drawText('Pavlop', dParams, file, trials, indices);
  cumulativeTime(dParams, 3, trials);
%  RTPDF(dParams, 4, file, trials, indices, trialStructs);
  dParams = lickPlots(dParams, 7, file, trials, indices);
%  outcomesOverTrial(dParams, 9, file, trials, indices, trialStructs);
  outcomesOverDay(dParams, 6, trials, indices);
%  RTvStimulus(dParams, trials, trialStructs);
  psychometric(dParams, trials, trialStructs);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function dParams = lickPlots(dParams, subplotIndex, file, trials, indices)
% plot the reaction time histogram for task plugin data.  This version expects the indices argument to contain
% logical arrays
%
  if ~isfield(trials, 'lickStartTime')
    return
  end
  lickTimesMS = [];
  for t = 1:length(trials)
    if ~isempty(trials(t).stimulusOnTime)
      lickTimesMS = [lickTimesMS, trials(t).lickStartTime - trials(t).stimulusOnTime(1)];
    end
  end
  rewardDelayMS = trials(end).rewardDelayMS;
  if isempty(rewardDelayMS) || isempty(lickTimesMS)
    return
  end
  timeBufferMS = 2500;
  edges = linspace(-timeBufferMS, rewardDelayMS + timeBufferMS, dParams.RTBins);
  counts = histcounts(lickTimesMS, edges);
  binSize = edges(2) - edges(1);
  subplot(dParams.plotLayout{:}, subplotIndex);
  cla;
  yyaxis right;
  cla;
  hold on;
  h = cdfplot(lickTimesMS);
  set(h, 'color', [0.6350 0.0780 0.1840], 'lineStyle', '-', 'lineWidth', 1.5, 'marker', 'none');
  ylabel('Cumulative Licks');
  set(gca, 'YLim', [0, 1]);
  yyaxis left;
  bH = bar(edges(1:end - 1) + binSize / 2, counts, 'stacked');
  set(bH, 'barWidth', 1, 'lineStyle', 'none');
  set(bH(1), 'FaceColor', [0.5, 0.5, 1.0]);
  if max(counts > 50)      % re-bin on next plot?
    dParams.RTBins = min([dParams.RTBins * 2, 100]);
  end
  yLimits = get(gca, 'YLim');                 % vertical line at stimulus on
  plot([0 0], yLimits, 'k');
  plot([rewardDelayMS, rewardDelayMS], yLimits, 'r');
  set(gca, 'XLim', [-timeBufferMS, rewardDelayMS + timeBufferMS]);
  set(gca,'XTick', [-timeBufferMS, 0, rewardDelayMS, rewardDelayMS + timeBufferMS]);
  set(gca, 'XTickLabel', {sprintf('%d', -timeBufferMS), '0', sprintf('%d', rewardDelayMS), ...
                                            sprintf('%d', rewardDelayMS + timeBufferMS)})
  xlabel('Time Relative to Stimulus');
  ylabel('Lick Count');
  title('Lick Times');
  ax = gca;
  ax.YAxis(1).Color = 'k';
  ax.YAxis(2).Color = 'k';
end
  
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% RT versus Stimulus Intensity %%%

function RTvStimulus(dParams, trials, trialStructs)

%   hit = [trials(:).trialEnd] == 0;
%   probed = [trialStructs(:).optiPowerMW] ~= 0;
%   stimValueSet = unique([trials(hit).contrastPC]);
%   numStim = length(stimValueSet);
%   RTMean = zeros(1, numStim);
%   RTSE = zeros(1, numStim);
%   RTMeanProbed = zeros(1, numStim);
%   RTSEProbed = zeros(1, numStim);
%   for s = 1:length(stimValueSet)
%       stimTrial = [trials(:).contrastPC] == stimValueSet(s);
%       RTMean(s) = mean([trials(stimTrial & hit & ~probed).reactTimeMS]);
%       RTSE(s) = std([trials(stimTrial & hit & ~probed).reactTimeMS]) / sqrt(sum(stimTrial & hit & ~probed));
%       if sum(probed) ~= 0 % doing laser trials
%           RTMeanProbed(s) = mean([trials(stimTrial & hit & probed).reactTimeMS]);
%           RTSEProbed(s) = std([trials(stimTrial & hit & probed).reactTimeMS]) / sqrt(sum(stimTrial & hit & probed));
%       else
%           continue
%       end
%   end
%   stimValueSet(stimValueSet == 0) = 0.1;

  subplot(dParams.plotLayout{:}, 8);
  cla;
  hold off;
%   errorbar(stimValueSet, RTMean, RTSE, '-sb', 'markersize', 6, 'markerfacecolor', 'blue', 'markeredgecolor', 'blue');
%   set(gca,'xscale','log', 'xgrid', 'on');
%   hold on;
%   errorbar(stimValueSet, RTMeanProbed, RTSEProbed, '-sb', 'markersize', 6, 'markerfacecolor', 'red', 'markeredgecolor', 'red');
%   set(gca, 'XTickLabel',num2str(transpose(get(gca, 'XTick'))))          % get rid of scientific notation
%   yLimits = get(gca, 'YLim');
%   set(gca, 'YLim', [0 yLimits(2) * 1.05]);
  set(gca, 'XLim', [0.005 100]);
  set(gca,'XTick', [0.1 1 10 100]);
  set(gca, 'XTickLabel', {'0.1', '1', '10', '100'}) % get rid of scientific notation
  title('Mean Reaction Times');
  ylabel('RT');
  xlabel('Contrast (%)');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Psychometric Function %%%

function psychometric(dParams, trials, trialStructs)

  stimValueSet = sort(unique([trials(:).contrastPC]));          % ordered set of unique stimulus contrast values used
  numStim = length(stimValueSet);                               % number of different stimulus contrasts used
  rewardDelayMS = trials(end).rewardDelayMS;
  if numStim == 0 || isempty(rewardDelayMS) || ~isfield(trials(1), 'lickStartTime') % nothing to work with
    return;
  end
  probed = ([trialStructs(:).optiPowerMW] ~= 0) + 1;            % indices indicating which trials were opto
  sumPreLicks = zeros(2, 1);                                    % pre: baseline; post: after visual stimulus
  sumPre = zeros(2, 1);
  sumPostLicks = zeros(2, numStim);                             % initialize no-opto/opto x num contrasts
  sumPost = zeros(2, numStim);
  for t = 1:length(trials)                                      % for every trial that got a visual stim presented
    if isempty(trials(t).stimulusOnTime)                        % skip trials with no visual stimulus
      continue;
    end
    lickTimesMS = trials(t).lickStartTime - trials(t).stimulusOnTime(1);
    numPreLicks = sum((lickTimesMS <= 0) & (lickTimesMS > -rewardDelayMS));
    numPostLicks = sum((lickTimesMS > 0) & (lickTimesMS <= rewardDelayMS));
    stimIndex = find(stimValueSet == trials(t).contrastPC, 1, 'first');
    sumPre(probed(t)) = sumPre(probed(t)) + 1;
    sumPreLicks(probed(t)) = sumPreLicks(probed(t)) + numPreLicks;
    sumPost(probed(t), stimIndex) = sumPost(probed(t), stimIndex) + 1;
    sumPostLicks(probed(t), stimIndex) = sumPostLicks(probed(t), stimIndex) + numPostLicks;
  end

  %[hitRate, pci] = binofit(hits, n);
  %yNeg = hitRate - pci(:, 1)';
  %yPos = pci(:, 2)' - hitRate;
  %[hitRateProbed, pci] = binofit(hitsProbe, nProbe);
  %yNegProbed = hitRateProbed - pci(:, 1)';
  %yPosProbed = pci(:, 2)' - hitRateProbed;

  stimValueSet(stimValueSet == 0) = 0.1;                        % can't have zero on a log plot -- increment it
  subplot(dParams.plotLayout{:}, 5);
  cla;
  hold off;

  plot(stimValueSet, sumPostLicks(1, :) ./ sumPost(1, :) / rewardDelayMS * 1000, ...
       '-s', 'markersize', 6, 'markerfacecolor', 'blue');
  hold on;
  set(gca,'xscale','log', 'xgrid', 'on');
  plot(stimValueSet, sumPostLicks(2, :) ./ sumPost(2, :) / rewardDelayMS * 1000, ...
       '-s', 'markersize', 6, 'markerfacecolor', 'red');
  hold on;
  set(gca, 'XLim', [0.005, 100]);
  plot([0.005, 100], [1, 1] * sumPreLicks(1) / sumPre(1), 'b-.');
  plot([0.005, 100], [1, 1] * sumPreLicks(2) / sumPre(2), 'r-.');
  set(gca, 'yLim', [0, inf]);
  set(gca,'XTick', [0.1 1 10 100]);
  set(gca, 'XTickLabel', {'0.1', '1', '10', '100'})             % get rid of scientific notation
  title(sprintf('Lick Rates'));
  ylabel('Lick Rate (per s)');
  xlabel('Contrast');
end
