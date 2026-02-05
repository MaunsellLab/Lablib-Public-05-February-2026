function dParams = TOMatlab(dParams, file, trials)

% TOMatlab is invoked at the end of every trial.  As a free-standing function that is instantiated on each call,
% it has no way to store static across calls.  Instead, such values are stored in a struct, dParams.  dParams
% arrives as an empty matrix on the first call, so the first call can be identified in this way.  By returning
% dParam with essential values, they can be recovered in each call.

  if nargin < 2
    file = []; trials = [];
  end
[inited, dParams, file, trials] = checkInitialization(dParams, file, trials);
  if inited
    drawText('TwoOpto', dParams);
    return;
  end
  file.trials = size(trials, 2);              % update the number of trials

  indices.correct = [trials(:).trialEnd] == 0;           % correct trials
  indices.fa = [trials(:).trialEnd] == 1;                % false alarm trials
  indices.miss = [trials(:).trialEnd] == 2;              % miss trials

  trialStructs = [trials(:).trial];

  % Call the plotting functions. Each creates a separate subplot in the figure.

  drawText('TwoOpto', dParams, file, trials, indices);
  RTPDF(dParams, 4, file, trials, indices, trialStructs);
  dParams = RTHistogram(dParams, 7, file, trials, indices);
  outcomesOverTrial(dParams, 9, file, trials, indices, trialStructs);
  cumulativeTime(dParams, 3, trials);
  outcomesOverDay(dParams, 6, trials, indices);
  RTvStimulus(dParams, trials, trialStructs);
  hitRates(dParams, trials, trialStructs);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% RT versus Stimulus Intensity %%%

function RTvStimulus(dParams, trials, trialStructs)

  numTrialTypes = 5; 
  hit = [trials(:).trialEnd] == 0;
  RTMean = zeros(1, numTrialTypes);
  RTSE = zeros(1, numTrialTypes);
  for s = 1:numTrialTypes
      valid = [trialStructs(:).stimulusIndex] == s - 1;
      RTMean(s) = mean([trials(valid & hit).reactTimeMS]);
      RTSE(s) = std([trials(valid & hit).reactTimeMS]) / sqrt(sum(valid));
  end
  subplot(dParams.plotLayout{:}, 8);
  cla;
  hold off;
  errorbar(1:numTrialTypes, RTMean, RTSE, 'sb', 'markersize', 6, 'markerfacecolor', 'blue', 'markeredgecolor', 'blue');
  set(gca, 'xgrid', 'on');
  hold on;
  set(gca, 'XTickLabel',num2str(transpose(get(gca, 'XTick'))))          % get rid of scientific notation
  yLimits = get(gca, 'YLim');
  set(gca, 'YLim', [0 yLimits(2) * 1.05]);
  set(gca, 'XLim', [0.5, numTrialTypes + 0.5]);
  set(gca,'XTick', 0:(numTrialTypes + 1));
  set(gca, 'XTickLabel', {'', 'Vis', 'Vis/0', 'Vis/1', 'Vis/0/1', '++Vis', ''})
  title('Mean Reaction Times');
  ylabel('RT');
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Hit Rates
function hitRates(dParams, trials, trialStructs)

  numTrialTypes = 5; 
  hit = [trials(:).trialEnd] == 0;
  miss = [trials(:).trialEnd] == 2;
  hits = zeros(1, numTrialTypes);
  n = zeros(1, numTrialTypes);
  for s = 1:numTrialTypes                             % for each trial types value
      valid = [trialStructs(:).stimulusIndex] == s - 1;
      hits(s) = sum(valid & hit);
      n(s) = sum(valid & (hit | miss));
  end
  [hitRate, pci] = binofit(hits, n);
  yNeg = hitRate - pci(:, 1)';
  yPos = pci(:, 2)' - hitRate;

  subplot(dParams.plotLayout{:}, 5);
  cla;
  hold off;
  errorbar(1:numTrialTypes, hitRate, yNeg, yPos, 's', 'markersize', 6, 'markerfacecolor', 'blue');
  set(gca, 'xgrid', 'on');
  hold on;
  set(gca, 'XLim', [0.5, numTrialTypes + 0.5], 'YLim', [0, 1]);
  set(gca,'XTick', 0:(numTrialTypes + 1));
  set(gca, 'XTickLabel', {'', 'Vis', 'Vis/0', 'Vis/1', 'Vis/0/1', '++Vis', ''})
  title(sprintf('Hit Rates, 95%% CI (n = %d - %d)', min(n), max(n)));
  ylabel('Percent Correct');
end
