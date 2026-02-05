function dParams = MSMatlab(dParams, file, trials)

   % MSMatlab is invoked at the end of every trial.  As a free-standing function that is instantiated on each call,
   % it has no way to store static across calls.  Instead, such values are stored in a struct, dParams.  dParams
   % arrives as an empty matrix on the first call, so the first call can be identified in this way.  By returning
   % dParam with essential values, they can be recovered in each call.

   if nargin < 1 || isempty(dParams)
      dParams = struct();
      dParams.spikeBins = 50;
      dParams.spikeLatency = 50;
      dParams.nProcessed = 0;

      % Create the figure on first call
      dParams.figure = figure('Name','Spike rate: GoalOn','NumberTitle','Off');
      screenSize = get(groot, 'ScreenSize');
      set(dParams.figure, 'Position', [round(screenSize(3)/5), round(screenSize(4)/2), round(screenSize(3)/3), round(screenSize(4)/2)],'Color', 'w');
      return;
   end

   % Ensure figure is still valid
   if ~isfield(dParams, 'figure') || ~ishghandle(dParams.figure)
      dParams.figure = figure('Name','Spike rate: GoalOn','NumberTitle','Off');
      screenSize = get(groot, 'ScreenSize');
      set(dParams.figure, 'Position', [round(screenSize(3)/5), round(screenSize(4)/2), round(screenSize(3)/3), round(screenSize(4)/2)],'Color', 'w');
   end

   % Handle empty trials
   if isempty(trials)
      return;
   end

    if ~isfield(dParams, 'processedTrials')
        dParams.processedTrials = [];
    end
    
   % Assign trialIndex consistently
    for i = 1:length(trials)
        trials(i).trialIndex = i;
    end

    trialCount = length(trials);
    newTrialIndices = [];

    for i = 1:trialCount
        t = trials(i);
    
        hasTrialEnd = isfield(t, 'trialEnd') && ~isempty(t.trialEnd) && any(t.trialEnd == 0);
        hasSpike0   = isfield(t, 'spike0') && ~isempty(t.spike0);
        alreadyDone = ismember(i, dParams.processedTrials);
    
        if hasTrialEnd && hasSpike0 && ~alreadyDone
           newTrialIndices(end+1) = i; %#ok<AGROW>
        end
    end

    if isempty(newTrialIndices)
       fprintf('[MSMatlab] No new trials found to process.\n');
       return;
    else
       fprintf('[MSMatlab] Processing trials: %s\n', mat2str(newTrialIndices));
    end

    % Process trials
    newTrials = trials(newTrialIndices);
    dParams = spikeHistPolar(dParams, newTrials);

    % Update processed list
    dParams.processedTrials = union(dParams.processedTrials, newTrialIndices);
    dParams.nProcessed      = length(dParams.processedTrials);

end
