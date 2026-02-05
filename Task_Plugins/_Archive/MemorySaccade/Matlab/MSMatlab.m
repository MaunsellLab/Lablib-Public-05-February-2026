function dParams = MSMatlab(dParams, file, trials)

% MSMatlab is invoked at the end of every trial.  As a free-standing function that is instantiated on each call,
% it has no way to store static across calls.  Instead, such values are stored in a struct, dParams.  dParams
% arrives as an empty matrix on the first call, so the first call can be identified in this way.  By returning
% dParam with essential values, they can be recovered in each call.

if (nargin == 1)                            % first call of function, initialize variables, do nothing else
    clear dParams;
    dParams.startTimeVec = now;
    dParams.spikeBins = 10;
    dParams.spikeLatency = 50;
    dParams.figure = figure('Name','Spike rate: GoalOn','NumberTitle','Off'); screenSize = get(groot, 'screenSize');
    set(dParams.figure,'Position', [20, 20, 1000, 800]);set(gcf,'color','w')
    dParams.boolFigHandle = ishghandle(dParams.figure);

    if dParams.boolFigHandle==0
       dParams.figure = figure('Name','Spike rate: GoalOn','NumberTitle','Off'); screenSize = get(groot, 'screenSize');
       set(dParams.figure,'Position', [20, 20, 1000, 800]);set(gcf,'color','w')
    end
    
%     dParams.numPositions = trials.numPositions; % Number of goal positions
    
    return;
end

%     

% file.trials = size(trials, 2); % update the number of trials
%     

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 spikeHistPolar(dParams, file, trials)
 
 
end
