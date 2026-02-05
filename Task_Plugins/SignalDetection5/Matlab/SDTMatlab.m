function dParams = SDTMatlab(dParams, file, trials)

% SDTMatlab is invoked at the end of every trial.  As a free-standing function that is instantiated on each call,
% it has no way to store static across calls.  Instead, such values are stored in a struct, dParams.  dParams
% arrives as an empty matrix on the first call, so the first call can be identified in this way.  By returning
% dParam with essential values, they can be recovered in each call.

if nargin < 1 || isempty(dParams)
   dParams = struct();
   dParams.spikeBins = 50;
   dParams.spikeLatency = 0;
   dParams.nProcessed = 0;

   % Create the figure on first call
   dParams.figure = figure('Name','Signal detection','NumberTitle','Off');
   screenSize = get(groot, 'ScreenSize');
   set(dParams.figure, 'Position', [round(screenSize(3)/5), round(screenSize(4)/2), round(screenSize(3)/3), round(screenSize(4)/5)],'Color', 'w');
   return;
end

% Ensure figure is still valid
if ~isfield(dParams, 'figure') || ~ishghandle(dParams.figure)
   dParams.figure = figure('Name','Signal detection','NumberTitle','Off');
   screenSize = get(groot, 'ScreenSize');
   set(dParams.figure, 'Position', [round(screenSize(3)/5), round(screenSize(4)/2), round(screenSize(3)/3), round(screenSize(4)/5)],'Color', 'w');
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

    hasTrialEnd = isfield(t, 'trialEnd') && ~isempty(t.trialEnd) && any(t.trialEnd >=0);
    hasSpike0   = isfield(t, 'spike0') && ~isempty(t.spike0);
    alreadyDone = ismember(i, dParams.processedTrials);

    if hasTrialEnd && hasSpike0 && ~alreadyDone
       newTrialIndices(end+1) = i; %#ok<AGROW>
    end
end

if isempty(newTrialIndices)
   fprintf('[SDTMatlab] No new trials found to process.\n');
   return;
else
   fprintf('[SDTMatlab] Processing trials: %s\n', mat2str(newTrialIndices));
end

% Process trials
newTrials = trials(newTrialIndices);
dParams = signalDetection(dParams, newTrials);

% Update processed list
dParams.processedTrials = union(dParams.processedTrials, newTrialIndices);
dParams.nProcessed      = length(dParams.processedTrials);

% % if (nargin == 1)                            % first call of function, initialize variables, do nothing else
% %     clear dParams;
% %     dParams.startTimeVec = now;
% %     dParams.spikeBins = 10;
% %     dParams.spikeLatency = 50;
% %     dParams.figure = figure('Name','Signal detection','NumberTitle','Off'); screenSize = get(groot, 'screenSize');
% %     set(dParams.figure,'Position', [round((1/3)*screenSize(3)), round(screenSize(4) - screenSize(4)/3 - 10), 550, 700]);set(gcf,'color','w')
% %     dParams.boolFigHandle = ishghandle(dParams.figure);
% % 
% %     if dParams.boolFigHandle==0
% %        dParams.figure = figure('Name','Signal detection','NumberTitle','Off'); screenSize = get(groot, 'screenSize');
% %        set(dParams.figure,'Position', [round((1/3)*screenSize(3)), round(screenSize(4) - screenSize(4)/3 - 10), 550, 700]);set(gcf,'color','w')
% %     end
% % 
% % %     dParams.numPositions = trials.numPositions; % Number of goal positions
% % 
% %     return;
% % end
% % 
% % %     
% % 
% % % file.trials = size(trials, 2); % update the number of trials
% % %     
% % 
% % % %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% %  signalDetection(dParams, file, trials)
 
 
end
