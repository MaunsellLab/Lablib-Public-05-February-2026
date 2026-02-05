% %%% spikeHist Function %%%

function dParams = signalDetection(dParams, newTrials)

% Example:
% clear all; clc;
% load( '/Users/Shared/Data/SignalDetection5/1007540986/MatFiles/2019-02-07.mat');%
% 
%       %load( '/Users/Shared/Data/SignalDetection5/867392429/MatFiles/2018-07-09.mat');%
%       %'/Users/Shared/Data/SignalDetection5/210611528/MatFiles/2018-06-28.mat')
%    dParams.plotLayout = {8,8};
%    dParams.figure = figure('Name','Signal Detection','NumberTitle','Off'); 
%    screenSize = get(groot, 'screenSize');
%    set(dParams.figure,'Position', [20, 20, 1000, 700]);set(gcf,'color','w')

    if isempty(newTrials)
       return;
    end

    % Check for reset flag in any new trial
    resetIndices = find(arrayfun(@(t) isfield(t, 'reset') && ~isempty(t.reset) && isequal(t.reset, 0), newTrials), 1, 'last');
    if ~isempty(resetIndices)
        % Clear accumulated psth and counts
           if isfield(dParams, 'psthSum'),      dParams = rmfield(dParams,'psthSum');     end
           if isfield(dParams, 'trialCount'),   dParams = rmfield(dParams,'trialCount');  end
           if isfield(dParams, 'axisHandles'),  dParams = rmfield(dParams,'axisHandles'); end
           if isfield(dParams, 'nProcessed'),   dParams = rmfield(dParams,'nProcessed');  end
           disp('Spike plot reset triggered');
       return;
    end

    % disp('--- DEBUG: Inspecting newTrials ---');
    % for i = 1:length(newTrials)
    %     fprintf('Trial %d:\n', i);
    %     if isfield(newTrials(i), 'trialEnd')
    %        disp(['  trialEnd = ', num2str(newTrials(i).trialEnd)]);
    %     else
    %        disp('  trialEnd field is MISSING');
    %     end
    % end


    % Filter completed trials
    % test loaction: left/right
    % trial attend condition: valid/invalid
    % trial outcomes: hit, miss. cr, fa
    % trial stimulation type: stim/unstim
    %completeIndices = find(arrayfun(@(t) isfield(t, 'signalDetectResult') && ~isempty(t.signalDetectResult) && t.signalDetectResult >= 0 , newTrials));
    completeIndices = find(arrayfun(@(t) isfield(t, 'trialEnd') && ~isempty(t.trialEnd) && t.trialEnd <3 , newTrials));
    disp(['new trials:', num2str(completeIndices)]);
    if isempty(completeIndices)
       return;
    end
    nonInstIndices =[];
    if isfield(newTrials, 'trial')
       trialDesc      = [newTrials(completeIndices).trial];
       nonInstIndices = find(arrayfun(@(t) ~isempty(trialDesc) && isfield(t, 'instructTrial') && ~isempty(t.instructTrial) && t.instructTrial == 0 , trialDesc));
       disp(['new Non-inst trials:', num2str(completeIndices(nonInstIndices))]);
    end
    if isempty(nonInstIndices)
       return;
    end
    correctIndices = completeIndices(nonInstIndices);

    %stimDesc
    if isfield(trialDesc, 'validTrial') && isfield(trialDesc, 'nonTargetTrial') && isfield(trialDesc, 'stimTrial') && isfield(trialDesc, 'attendLoc') && isfield(trialDesc, 'trialSide')
       validTrial         = [trialDesc.validTrial];         % valid/invalid trial
       nonTargetTrial     = [trialDesc.nonTargetTrial];     % match/non-match trial
       stimTrial          = [trialDesc.stimTrial];          % stim/nonstim trial
       attendLoc          = [trialDesc.attendLoc];          % % attend side, left/right
       oriChangeDeg.left  = arrayfun(@(x) x.trialSide(1).oriChangeDeg, trialDesc);
       oriChangeDeg.right = arrayfun(@(x) x.trialSide(2).oriChangeDeg, trialDesc);
    else
        return
    end

    % response outcome according to 'signalDetectResult'
    % kOutcome.hit = 0; kOutcome.FA = 1; kOutcome.miss = 2; kOutcome.CR = 3; 
    % choiceCorrect  = arrayfun(@(x) (x.signalDetectResult==0 | x.signalDetectResult==3), newTrials(correctIndices));
   
    % response outcome according to 'trialEnd'
    % hit:  eotCode = 0 & nonTargetTrial = 0; 
    % FA:   eotCode = 1 & nonTargetTrial = 1; 
    % miss: eotCode = 2 & nonTargetTrial = 0; 
    % CRA:  eotCode = 0 & nonTargetTrial = 1; 
    choiceCorrect  = arrayfun(@(x) (x.trialEnd==0), newTrials(correctIndices));
    
    %blockStatus
    % Get number of ori-changes,stim-conditions
    for j = 1:length(correctIndices)
       if isfield(newTrials(correctIndices(j)), 'blockStatus')
          blkStr = newTrials(correctIndices(j)).blockStatus;
          if isfield(blkStr, 'orientationsDeg')
              orientationsDeg = unique(blkStr.orientationsDeg);
          else
            orientationsDeg = [0 90];
          end
          break;
       end
    end
    if ~exist('orientationsDeg', 'var')
      orientationsDeg = [0 90];
    end
    numOri = length(orientationsDeg);


    % Initialize cumulative storage if not already
    % attend left: valid + testLoc_left
    for locT = {'left','right'}% test location
        loc = locT{:};
        for valT = {'invalid','valid'}
           val = valT{:};
           for stmT = {'stim','unstim'}
               stm = stmT{:};
              if ~isfield(dParams,'psthSum') || ~isfield(dParams.psthSum, loc) || ~isfield(dParams.psthSum.(loc), val) || ~isfield(dParams.psthSum.(loc).(val), stm)
                 % PSTH sum over trials for Goal and Saccade
                 dParams.psthSum.(loc).(val).(stm).sampleOn    = [];
                 dParams.psthSum.(loc).(val).(stm).saccade     = [];
                 dParams.psthSum.(loc).(val).(stm).juiceOn.correct = [];
                 dParams.psthSum.(loc).(val).(stm).juiceOn.error   = [];
              end
              if ~isfield(dParams,'trialCount') || ~isfield(dParams.trialCount, loc) || ~isfield(dParams.trialCount.(loc), val) || ~isfield(dParams.trialCount.(loc).(val), stm)
                 dParams.trialCount.(loc).(val).(stm).sample  = [];
                 dParams.trialCount.(loc).(val).(stm).correctChoice  = [];
              end
           end
        end
    end

    % Initialize figure if needed
    if ~isfield(dParams, 'axisHandles') || isempty(dParams.axisHandles) || any(~isvalid(dParams.axisHandles))
       if ~isfield(dParams, 'figure') || ~ishghandle(dParams.figure)
          dParams.figure = figure('Name','Spike rate: SampleOn','NumberTitle','Off');
       else
         figure(dParams.figure); % make current
       end
       set(dParams.figure, 'Color', 'w');

       %height = 0.2; width = 0.2;
       dParams.axisHandles = gobjects(1, 2);
       dParams.axisHandles(1) = subplot('Position', [0.10, 0.25, .23, 0.6]);
       dParams.axisHandles(2) = subplot('Position', [0.35, 0.25, .1, 0.6]);
       dParams.axisHandles(3) = subplot('Position', [0.55, 0.25, .23, 0.6]);
       dParams.axisHandles(4) = subplot('Position', [0.8,  0.25, .1, 0.6]);
    end
    axisHandle = dParams.axisHandles;

    % Get trial-level data
    % Time events
    correctSampleOn  = arrayfun(@(x) x.stimulusOnTime(1), newTrials(correctIndices));
    if isfield(newTrials, 'saccade')
       correctSaccade = [newTrials(correctIndices).saccade];
    else
       correctSaccade = [];
    end
    if isfield(newTrials, 'juiceOn')
       correctJuiceOn = [newTrials(correctIndices).juiceOn];
    else
       correctJuiceOn = [];
    end

    if isfield(newTrials, 'spike0')
       correctSpike0 = cell(length(correctIndices), 1);
       for i = 1:length(correctIndices)
           correctSpike0{i,1} = newTrials(correctIndices(i)).spike0;
       end
       correctSpike0(cellfun(@isempty, correctSpike0)) = {NaN};
    else
       correctSpike0 = {[]};
    end

    % Parameters
    xMin     = -400; xMax = 600;
    sigma    = 20;
    xShift   = abs(xMin) + xMax + 300;
    spikeBin = dParams.spikeBins;
    mColor.valid.unstim   = [251 36 0]/255;
    mColor.invalid.unstim = [251 176 59]/255;
    mColor.valid.stim     = [0 41 251]/255;
    mColor.invalid.stim   = [41 171 227]/255;

    % Main PSTH per/stimulus and traial- conditions
      for locT = {'left','right'}% test location
        loc = locT{:};
        for valT = {'valid','invalid'}
           val = valT{:};
           if strcmp(loc, 'left') && strcmp(val, 'valid')
              mask = (attendLoc == 0) & (validTrial == 1);
           elseif strcmp(loc, 'left') && strcmp(val, 'invalid')
              mask = (attendLoc == 1) & (validTrial == 0);
           elseif strcmp(loc, 'right') && strcmp(val, 'valid')
              mask = (attendLoc == 1) & (validTrial == 1);
           elseif strcmp(loc, 'right') && strcmp(val, 'invalid')
              mask = (attendLoc == 0) & (validTrial == 0);
           else
              mask = false(size(validTrial));
           end
           for stmT = {'unstim','stim'}
               stm = stmT{:};
               if strcmp(stm, 'stim')
                  % sampleOn and saccade response
                  tind = find(mask &  stimTrial == 1);
               else
                  tind = find(mask &  stimTrial == 0);
               end
               %fprintf('%s-%s-s%: %d trials\n', loc, val, stm, numel(tind));
               
               sampleOnEventTS = correctSampleOn(tind);
               if ~isempty(correctSaccade)
                  saccadeEventTS = correctSaccade(tind);
               else
                  saccadeEventTS = [];
               end
               spikeTS = correctSpike0(tind);
               [edge, sumCountSample] = spikePSTH(sampleOnEventTS, spikeTS, 'bin', spikeBin, 'xMin', xMin, 'xMax', xMax, 'sigma', sigma);
               [~, sumCountSaccade]   = spikePSTH(saccadeEventTS, spikeTS, 'bin', spikeBin, 'xMin', xMin, 'xMax', xMax, 'sigma', sigma);
               newSampleRate    = sumCountSample*(1000/spikeBin);
               newSaccadeRate   = sumCountSaccade*(1000/spikeBin);

               % initialize if empty
               if size(dParams.psthSum.(loc).(val).(stm).sampleOn, 1) < 1
                 dParams.psthSum.(loc).(val).(stm).sampleOn = zeros(1,size(newSampleRate,2));
                 dParams.psthSum.(loc).(val).(stm).saccade  = zeros(1,size(newSampleRate,2));
               end

               % Ensure trialCount.goal exists and has correct size
               if ~isfield(dParams.trialCount.(loc).(val).(stm), 'sample') || length(dParams.trialCount.(loc).(val).(stm).sample) < 1
                 existing = zeros(1, 1);
                 if isfield(dParams.trialCount.(loc).(val).(stm), 'sample')
                    existing(1:length(dParams.trialCount.(loc).(val).(stm).sample)) = dParams.trialCount.(loc).(val).(stm).sample;
                 end
                 dParams.trialCount.(loc).(val).(stm).sample = existing;
               end
               dParams.psthSum.(loc).(val).(stm).sampleOn(1,:)    = dParams.psthSum.(loc).(val).(stm).sampleOn(1,:)    + newSampleRate;
               dParams.psthSum.(loc).(val).(stm).saccade(1,:)     = dParams.psthSum.(loc).(val).(stm).saccade(1,:) + newSaccadeRate;
               dParams.trialCount.(loc).(val).(stm).sample        = dParams.trialCount.(loc).(val).(stm).sample   + length(tind);
               nTind.(loc).(val).(stm).sample                     = dParams.trialCount.(loc).(val).(stm).sample;  % updated total

               % juiceOn: correct and error choices
               for choiceT = {'correct','error'}
                   choice = choiceT{:};
                   if strcmp(choice, 'correct') && strcmp(stm, 'stim')
                      tind = find(mask & choiceCorrect==1 & stimTrial == 1);
                   elseif strcmp(choice, 'correct') && strcmp(stm, 'unstim')
                      tind = find(mask & choiceCorrect==1 & stimTrial == 0);
                   elseif strcmp(choice, 'error') && strcmp(stm, 'stim')
                      tind = find(mask & choiceCorrect==0 &  stimTrial == 1);
                   elseif strcmp(choice, 'error') && strcmp(stm, 'unstim')
                      tind = find(mask & choiceCorrect==0 &  stimTrial == 0);
                   end
                   %fprintf('%s-%s-%s-%s: %d trials\n', loc, val, stm, choice, numel(tind));

                   if ~isempty(correctJuiceOn)
                      juiceOnEventTS = correctJuiceOn(tind);
                   else
                      juiceOnEventTS = [];
                   end
                   spikeTS = correctSpike0(tind);
                   [~, sumCountJuiceOn]   = spikePSTH(juiceOnEventTS, spikeTS, 'bin', spikeBin, 'xMin', xMin, 'xMax', xMax, 'sigma', sigma);
                   newJuiceOnRate    = sumCountJuiceOn*(1000/spikeBin);

                   % initialize if empty
                   if size(dParams.psthSum.(loc).(val).(stm).juiceOn.(choice), 1) < 1
                      dParams.psthSum.(loc).(val).(stm).juiceOn.(choice) = zeros(1,size(newJuiceOnRate,2));
                   end

                   % Ensure trialCount.goal exists and has correct size
                   if ~isfield(dParams.trialCount.(loc).(val).(stm), 'correctChoice') || length(dParams.trialCount.(loc).(val).(stm).correctChoice) < 1
                     existing = zeros(1, 1);
                     if isfield(dParams.trialCount.(loc).(val).(stm), 'correctChoice')
                        existing(1:length(dParams.trialCount.(loc).(val).(stm).correctChoice)) = dParams.trialCount.(loc).(val).(stm).correctChoice;
                     end
                     dParams.trialCount.(loc).(val).(stm).correctChoice = existing;
                  end
                  dParams.psthSum.(loc).(val).(stm).juiceOn.(choice)(1,:)    = dParams.psthSum.(loc).(val).(stm).juiceOn.(choice)(1,:)    + newJuiceOnRate;
                  dParams.trialCount.(loc).(val).(stm).correctChoice         = dParams.trialCount.(loc).(val).(stm).correctChoice   + length(tind);
                  nTind.(loc).(val).(stm).correctChoice                      = dParams.trialCount.(loc).(val).(stm).correctChoice;  % updated total
               end


           end
        end
      end


    % Compute mean PSTH for plotting
    for locT = {'left','right'}% test location
        loc = locT{:};
        for valT = {'invalid','valid'}
           val = valT{:};
           for stmT = {'stim','unstim'}
               stm = stmT{:};
               psth.meanCount.(loc).(val).(stm).sampleOn = dParams.psthSum.(loc).(val).(stm).sampleOn ./ max(dParams.trialCount.(loc).(val).(stm).sample,1);
               psth.meanCount.(loc).(val).(stm).saccade  = dParams.psthSum.(loc).(val).(stm).saccade ./ max(dParams.trialCount.(loc).(val).(stm).sample,1);
               for choiceT = {'correct','error'}
                   choice = choiceT{:};
                   psth.meanCount.(loc).(val).(stm).juiceOn.(choice)  = dParams.psthSum.(loc).(val).(stm).juiceOn.(choice) ./ max(dParams.trialCount.(loc).(val).(stm).correctChoice,1);
               end
           end
        end
    end

    % disp(['Trial counts: ', num2str(dParams.trialCount.goal)])
    disp('Plotting PSTH now')
    % Plot histograms
    yLimMax = max([1, max(psth.meanCount.left.valid.unstim.sampleOn),         max(psth.meanCount.left.valid.unstim.saccade),...
                      max(psth.meanCount.right.valid.unstim.sampleOn),        max(psth.meanCount.right.valid.unstim.saccade),...
                      max(psth.meanCount.left.valid.unstim.juiceOn.correct),  max(psth.meanCount.left.valid.unstim.juiceOn.error),...
                      max(psth.meanCount.right.valid.unstim.juiceOn.correct), max(psth.meanCount.right.valid.unstim.juiceOn.error),...
                      max(psth.meanCount.left.invalid.unstim.sampleOn),         max(psth.meanCount.left.invalid.unstim.saccade),...
                      max(psth.meanCount.right.invalid.unstim.sampleOn),        max(psth.meanCount.right.invalid.unstim.saccade),...
                      max(psth.meanCount.left.invalid.unstim.juiceOn.correct),  max(psth.meanCount.left.invalid.unstim.juiceOn.error),...
                      max(psth.meanCount.right.invalid.unstim.juiceOn.correct), max(psth.meanCount.right.invalid.unstim.juiceOn.error)]);

    for locT = {'left','right'}% test location
        loc = locT{:};
        if strcmp(loc, 'left')
           fh = 1;
        else
            fh = 3;
        end
        cla(axisHandle(fh));
        for valT = {'invalid','valid'}
           val = valT{:};
           for stmT = {'stim','unstim'}
               stm = stmT{:}; 
               plot(axisHandle(fh), edge+spikeBin, psth.meanCount.(loc).(val).(stm).sampleOn,'Color',mColor.(val).(stm)); box(axisHandle(fh),'off'); hold(axisHandle(fh),'on');
               plot(axisHandle(fh),edge+spikeBin+xShift,psth.meanCount.(loc).(val).(stm).saccade,'Color',mColor.(val).(stm));
               plot(axisHandle(fh),[0 0],[0 0.8*yLimMax],'r');
               plot(axisHandle(fh),[200 200],[0 0.8*yLimMax],':r');
               plot(axisHandle(fh),[xShift xShift],[0 0.8*yLimMax],'color','m');
               set(axisHandle(fh),'Color','none','TickDir','out','TickLength',[0.025 0.025],'XLim',[xMin (xShift+xMax)],'YLim',[0 1.5*yLimMax],'FontSize',12,...
                   'xtick',[-400:200:400 xShift+[-400:200:400]], 'xticklabel',{-400, '', 0, '', 400, -400, '', 0, ''});
           end
        end
        title(axisHandle(fh),  sprintf('%s', loc), 'FontSize', 16, 'Color', 'k', 'BackgroundColor', 'w');
        text(axisHandle(fh), 0.05, 0.95, sprintf('valid: unstim (n = %d)', dParams.trialCount.(loc).valid.unstim.sample),'unit','normalized', 'FontSize', 10, 'Color', mColor.valid.unstim, 'BackgroundColor', 'none');
        text(axisHandle(fh), 0.05, 0.90, sprintf('valid: stim (n = %d)', dParams.trialCount.(loc).valid.stim.sample),'unit','normalized', 'FontSize', 10, 'Color', mColor.valid.stim, 'BackgroundColor', 'none');
        text(axisHandle(fh), 0.65, 0.95, sprintf('invalid: unstim (n= %d)', dParams.trialCount.(loc).invalid.unstim.sample),'unit','normalized', 'FontSize', 10, 'Color', mColor.invalid.unstim, 'BackgroundColor', 'none');
        text(axisHandle(fh), 0.65, 0.90, sprintf('invalid: stim (n= %d)', dParams.trialCount.(loc).invalid.stim.sample),'unit','normalized', 'FontSize', 10, 'Color', mColor.invalid.stim, 'BackgroundColor', 'none');
        xlabel(axisHandle(fh),'Time (ms) from sample    saccade','FontSize',12);
        ylabel(axisHandle(fh),'Spike rate (Hz)','FontSize',12);
        hold(axisHandle(fh),'off');



     end    
     for locT = {'left','right'}% test location
         loc = locT{:};
         if strcmp(loc, 'left')
            fh = 2;
         else
            fh = 4;
         end
         cla(axisHandle(fh));
         for valT = {'invalid','valid'}
             val = valT{:};
           for stmT = {'stim','unstim'}
               stm = stmT{:}; 
                   plot(axisHandle(fh), edge+spikeBin, psth.meanCount.(loc).(val).(stm).juiceOn.correct,'Color',mColor.(val).(stm)); box(axisHandle(fh),'off'); hold(axisHandle(fh),'on');
                   plot(axisHandle(fh), edge+spikeBin, psth.meanCount.(loc).(val).(stm).juiceOn.error,':','lineWidth',1.5,'Color',mColor.(val).(stm));
                   plot(axisHandle(fh),[0 0],[0 0.8*yLimMax],'g');
                   set(axisHandle(fh),'Color','none','TickDir','out','TickLength',[0.025 0.025],'XLim',[xMin xMax],'YLim',[0 1.5*yLimMax],'FontSize',12,'YColor', 'none',...
                       'xtick',[-400:200:400], 'xticklabel',{-400, '', 0, '', 400});
           end
        end
        text(axisHandle(fh), 0.5, 0.95, '–– correct','unit','normalized', 'FontSize', 10, 'Color','k', 'BackgroundColor', 'none');
        text(axisHandle(fh), 0.5, 0.90, '- - error','unit','normalized', 'FontSize', 10, 'Color','k', 'BackgroundColor', 'none');
        xlabel(axisHandle(fh),' feedback','Color','g','FontSize',12);
        ylabel(axisHandle(fh),{});
        hold(axisHandle(fh),'off');
     end 

     figure(dParams.figure); 
     drawnow;

end % function end

% 
% nTrials  = size(trials,2);
% reset    = NaN(1,nTrials);
% trialEnd =  NaN(1,nTrials);
% 
% for inT=1:nTrials
%     if isfield(trials(inT),'trialEnd') & ~isempty(trials(inT).trialEnd)
%        trialEnd(inT) = trials(inT).trialEnd(1);
%    end
% 
%     if isfield(trials(inT),'reset') && ~isnan(trials(inT).reset)
%        reset(inT) = 0;
%     end
% end
% 
% resetIndices = find(reset == 0,1,'last');            % most recent reset trial
% SDResultAll =NaN(nTrials,1);
% for t = 1:nTrials
%     if ~isempty(trials(t).signalDetectResult)
%     SDResultAll(t) = trials(t).signalDetectResult(1);
%     else
%         SDResultAll(t) =NaN;
%     end
% 
% end
% completeIndices = find(SDResultAll >= 0);  % correct trials
% if isempty(completeIndices)
%     return
% end
% if ~isempty(resetIndices)
%   % correctIndices = correctIndices(correctIndices>resetIndices & correctIndices<=nTrials);
%   completeIndices = completeIndices(completeIndices>resetIndices);
% end
% 
% %subplot axis handles
% axisHandle(1) = subplot('Position',[0.05, 0.74, 0.15, 0.22]); % Left Hit, CR
% axisHandle(2) = subplot('Position',[0.275, 0.74, 0.15, 0.22]); % Right Hit, CR
% 
% axisHandle(3) = subplot('Position',[0.055, 0.42, 0.15, 0.22]); % Left drime, crterion
% axisHandle(4) = subplot('Position',[0.275, 0.42, 0.15, 0.22]); % Right drime, crterion
% 
% axisHandle(5) = subplot('Position',[0.575, 0.74, 0.15, 0.22]); % Left Hit, CR
% axisHandle(6) = subplot('Position',[0.8, 0.74, 0.15, 0.22]); % Right Hit, CR
% 
% axisHandle(7) = subplot('Position',[0.575, 0.42, 0.15, 0.22]); % Left drime, crterion
% axisHandle(8) = subplot('Position',[0.8, 0.42, 0.15, 0.22]); % Right drime, crterion
% %axisHandle(9) = subplot('Position',[0.055, 0.1, 0.9, 0.22]); % Block-by-block d' and c
% 
% %axisHandle(1) = subplot('Position',[0.1, 0.74, 0.15, 0.22]); % Left Hit, CR
% %axisHandle(4) = subplot('Position',[0.6, 0.74, 0.15, 0.22]); % Right Hit, CR
% 
% %axisHandle(2) = subplot('Position',[0.1, 0.42, 0.3, 0.22]); % Left drime, crterion
% %axisHandle(5) = subplot('Position',[0.6, 0.42, 0.3, 0.22]); % Right drime, crterion
% 
% %axisHandle(3) = subplot('Position',[0.1, 0.1, 0.3, 0.22]); % Left spikerate
% %axisHandle(6) = subplot('Position',[0.6, 0.1, 0.3, 0.22]); % Right spikerate
% 
% if isempty(completeIndices)  == 1
%     for i=1:length(axisHandle)
%         cla(axisHandle(i));
%         %To do: refreshing of titles/texts 
%     end
% 
%      return;
% end;
% 
% % Trial description
% if isfield(trials, 'trial')
%    trialStructs = [trials(completeIndices).trial];
% else
%    trialStructs = NaN;
% end
% 
% %blockStatus
% if isfield(trials, 'blockStatus')
%     [trialStructs(:).block] = deal(NaN(1,1));
% 
%     xx=trials(completeIndices);
%     emptyIndex = find(arrayfun(@(xx) isempty(xx.blockStatus), xx));
%     notEmptyIndex = setdiff([1:length(completeIndices)], emptyIndex);
%     completeIndicesNotEmpty = setdiff(completeIndices,completeIndices(emptyIndex));
%     blockStatusT = [trials(completeIndicesNotEmpty).blockStatus];
%     [trialStructs(notEmptyIndex).block] = blockStatusT.blocksDone;
% 
% 
%     blockStatus = {trials(completeIndices(end)).blockStatus};
% 
%    if ~isempty(blockStatus{end})
%       oriChange = unique(blockStatus{end}.orientationsDeg);
%    elseif length(completeIndices)>1
%        oriChange = unique(trials(completeIndices(end-1)).blockStatus.orientationsDeg); 
%    else
%        oriChange = NaN;
%    end
%    nOri = length(oriChange);
% 
% 
% else
%     %blockStatus ={NaN};
%     nOri = NaN;
%     oriChange =NaN;
% end
% oriChange = round(unique(oriChange));
% 
% %stimDesc
% if isfield(trials, 'stimDesc')
%     stimDesc = [trials(completeIndices).stimDesc];
%     stimDesc=reshape(stimDesc,[2, length(completeIndices)]);
%     %oriDiff = round(abs(reshape([stimDesc(1,:).directionDeg], [2, length(stimDesc)]) - ...
%     %          reshape([stimDesc(2,:).directionDeg], [2, length(stimDesc)])));
% oriDiff = round(abs( ...
%     [stimDesc(1,:).directionDeg] - [stimDesc(2,:).directionDeg] ));
% 
% %     oriChange = unique(oriDiff(:));
% %     nOri = length(oriChange);
% else
%     stimDesc =NaN;
% %     nOri = NaN;
% %     oriChange =NaN;
% end
% 
% %trial events
% %sample On
% if isfield(trials, 'stimulusOnTime')
%     stimOnTime = [trials(completeIndices).stimulusOnTime];
%     stimOnTime = reshape(stimOnTime, [2, length(completeIndices)]);
%     sampleOnAll = stimOnTime(1,:);
% else
%     sampleOnAll =NaN;
% end
% 
% % % spikes
%  if isfield(trials, 'spike0')
%      completeSpike0 = cell(length(completeIndices),1);
%      for iCI=1:length(completeIndices)
%          completeSpike0{iCI,1} = trials(completeIndices(iCI)).spike0;
%      end
%      completeSpike0(cellfun(@isempty,completeSpike0))={NaN};
%  else
%      completeSpike0 = {[]};
%  end
% 
% %trial Description
% 
% kOutcome.hit = 0; kOutcome.FA = 1; kOutcome.miss = 2; kOutcome.CR = 3;
% kTestLoc.left =0; kTestLoc.right =1;
% kValid.invalid = 0; kValid.valid = 1;
% kStim.stim=1; kStim.unstim =0;
% kOri.left = 1; kOri.right = 2;
% 
% outcome = SDResultAll(completeIndices);
% attendLoc = [trialStructs.attendLoc];
% blockInd = [trialStructs.block];
% validTrial = [trialStructs.validTrial];
% testTrial = [trialStructs.correctLoc];
% matchTrial = [trialStructs.nonTargetTrial];
% stimTrial = [trialStructs.stimTrial];
% instructTrial = [trialStructs.instructTrial];
% 
% blkInd = unique(blockInd(~isnan(blockInd)));
% nBlock = length(blkInd);
% 
% %No of Hits, CRs
% for locT = {'left','right'}
%     loc = locT{:};
%     for valT = {'invalid','valid'}
%         val = valT{:};
%         for stmT = {'stim','unstim'}
%             stm = stmT{:};
% 
%                for dOri =1:nOri
%                    if dOri>1
%                       for respT = {'hit','miss'}
%                           resp = respT{:};
%                           for blk = 1:nBlock
%                               ind.(loc).(val).(stm).(resp){blk,dOri-1} = find(instructTrial==0 &...
%                                                                             outcome'==kOutcome.(resp) &...
%                                                                             testTrial==kTestLoc.(loc) &...
%                                                                             validTrial==kValid.(val) &...
%                                                                             stimTrial==kStim.(stm) &...
%                                                                             oriDiff(kOri.(loc),:)==oriChange(dOri) &...
%                                                                             blockInd==blkInd(blk));
%                               nResp.(loc).(val).(stm).(resp)(blk,dOri-1) = length(ind.(loc).(val).(stm).(resp){blk,dOri-1});
%                               %sampleOn.(loc).(val).(stm).(resp){blk,dOri-1} = sampleOnAll(ind.(loc).(val).(stm).(resp){blk,dOri-1});
%                           end
%                           nRespAll.(loc).(val).(stm).(resp)(dOri-1) = nansum(nResp.(loc).(val).(stm).(resp)(:,(dOri-1))); 
%                       end
%                    elseif dOri==1
%                        for respT = {'CR','FA'}
%                            resp = respT{:};
%                            for blk = 1:nBlock
%                                ind.(loc).(val).(stm).(resp){blk,dOri} =find(instructTrial==0 &...
%                                                                      outcome'==kOutcome.(resp) &...
%                                                                      testTrial==kTestLoc.(loc) &...
%                                                                      validTrial==kValid.(val) &...
%                                                                      stimTrial==kStim.(stm) &...
%                                                                      oriDiff(kOri.(loc),:)==oriChange(dOri) &...
%                                                                      blockInd==blkInd(blk));
%                                nResp.(loc).(val).(stm).(resp)(blk,dOri) = length(ind.(loc).(val).(stm).(resp){blk,dOri});
%                                %sampleOn.(loc).(val).(stm).(resp){blk,dOri} = sampleOnAll(ind.(loc).(val).(stm).(resp){blk,dOri});
%                            end
%                            nRespAll.(loc).(val).(stm).(resp)(dOri)=nansum(nResp.(loc).(val).(stm).(resp)(:,dOri));
%                        end
%                    end
%                end
% 
%         end
%      end
% end
% 
% for locT = {'left','right'}
%     loc = locT{:};
%     for valT = {'invalid','valid'}
%         val = valT{:};
%         for stmT = {'stim','unstim'}
%             stm = stmT{:};
%             for dOri =1:nOri-1
%                     nNonmatchAll.(loc).(val).(stm)(dOri) = nRespAll.(loc).(val).(stm).hit(dOri) + nRespAll.(loc).(val).(stm).miss(dOri);
%                     if nNonmatchAll.(loc).(val).(stm)(dOri)>=1
%                        probAll.(loc).(val).(stm).hit(dOri) = nRespAll.(loc).(val).(stm).hit(dOri)/nNonmatchAll.(loc).(val).(stm)(dOri);
%                        bootPAll.(loc).(val).(stm).hit(dOri,:) = binornd(nNonmatchAll.(loc).(val).(stm)(dOri), probAll.(loc).(val).(stm).hit(dOri), [1000,1])/nNonmatchAll.(loc).(val).(stm)(dOri);
%                        ciProbAll.(loc).(val).(stm).hit(dOri) = (prctile(bootPAll.(loc).(val).(stm).hit(dOri,:),97.5) - prctile(bootPAll.(loc).(val).(stm).hit(dOri,:),2.5));
%                     else
%                        probAll.(loc).(val).(stm).hit(dOri) = NaN;
%                        ciProbAll.(loc).(val).(stm).hit(dOri) =NaN;
%                     end
%                     % current block
%                     blk = nBlock ;
%                     nNonmatch.(loc).(val).(stm)(dOri) = nResp.(loc).(val).(stm).hit(blk,dOri) + nResp.(loc).(val).(stm).miss(blk,dOri);
%                     if nNonmatch.(loc).(val).(stm)(dOri)>=1
%                        prob.(loc).(val).(stm).hit(dOri) = nResp.(loc).(val).(stm).hit(blk,dOri)/nNonmatch.(loc).(val).(stm)(dOri);
%                        bootP.(loc).(val).(stm).hit(dOri,:) = binornd(nNonmatch.(loc).(val).(stm)(dOri), prob.(loc).(val).(stm).hit(dOri), [1000,1])/nNonmatch.(loc).(val).(stm)(dOri);
%                        ciProb.(loc).(val).(stm).hit(dOri) = (prctile(bootP.(loc).(val).(stm).hit(dOri,:),97.5) - prctile(bootP.(loc).(val).(stm).hit(dOri,:),2.5));
%                     else
%                        prob.(loc).(val).(stm).hit(dOri) = NaN;
%                        ciProb.(loc).(val).(stm).hit(dOri) =NaN;
%                     end
%             end
%                     nMatchAll.(loc).(val).(stm) = nRespAll.(loc).(val).(stm).FA + nRespAll.(loc).(val).(stm).CR;
%                     if nMatchAll.(loc).(val).(stm)>=1
%                        probAll.(loc).(val).(stm).FA = nRespAll.(loc).(val).(stm).FA/nMatchAll.(loc).(val).(stm);
%                        bootPAll.(loc).(val).(stm).FA = binornd(nMatchAll.(loc).(val).(stm), probAll.(loc).(val).(stm).FA, [1000,1])/nMatchAll.(loc).(val).(stm);
%                        ciProbAll.(loc).(val).(stm).FA = (prctile(bootPAll.(loc).(val).(stm).FA, 97.5) - prctile(bootPAll.(loc).(val).(stm).FA, 2.5));
%                     else
%                        probAll.(loc).(val).(stm).FA = NaN;
%                        ciProbAll.(loc).(val).(stm).FA =NaN;
%                     end
%                     % current block
%                     blk = nBlock;
%                     nMatch.(loc).(val).(stm) = nResp.(loc).(val).(stm).FA(blk,1) + nResp.(loc).(val).(stm).CR(blk,1);
%                     if nMatch.(loc).(val).(stm)>=1
%                        prob.(loc).(val).(stm).FA = nResp.(loc).(val).(stm).FA(blk,1)/nMatch.(loc).(val).(stm);
%                        bootP.(loc).(val).(stm).FA = binornd(nMatch.(loc).(val).(stm), prob.(loc).(val).(stm).FA, [1000,1])/nMatch.(loc).(val).(stm);
%                        ciProb.(loc).(val).(stm).FA = (prctile(bootP.(loc).(val).(stm).FA, 97.5) - prctile(bootP.(loc).(val).(stm).FA, 2.5));
%                     else
%                        prob.(loc).(val).(stm).FA = NaN;
%                        ciProb.(loc).(val).(stm).FA =NaN;
%                     end
% 
%         end
%     end
% end
% 
% % d-prime and criterion
% for locT = {'left','right'}
%     loc = locT{:};
%     for valT = {'invalid','valid'}
%         val = valT{:};
%         for stmT = {'stim','unstim'}
%             stm = stmT{:};
%             for dOri =1:nOri-1
%                 for blk = 1:nBlock  
%                     [dprime.(loc).(val).(stm)(blk,dOri), crit.(loc).(val).(stm)(blk,dOri)]  = sdAnalysis(nResp.(loc).(val).(stm).hit(blk,dOri),...
%                                                                                                   nResp.(loc).(val).(stm).miss(blk,dOri),...
%                                                                                                   nResp.(loc).(val).(stm).CR(blk,1),...
%                                                                                                   nResp.(loc).(val).(stm).FA(blk,1));
%                 end
%                     [dprimeAll.(loc).(val).(stm)(dOri), critAll.(loc).(val).(stm)(dOri)]  = sdAnalysis(nRespAll.(loc).(val).(stm).hit(dOri),...
%                                                                                                   nRespAll.(loc).(val).(stm).miss(dOri),...
%                                                                                                   nRespAll.(loc).(val).(stm).CR,...
%                                                                                                   nRespAll.(loc).(val).(stm).FA);
%             end
%         end
%     end
% end
% 
% % Ploting SD results
%   mColor.valid.unstim.hit = [0.1 0.8 0.1];
%   mColor.invalid.unstim.hit = [0.5 0.7 0.5];
%   mColor.valid.stim.hit = [0.1 0.1 0.8];
%   mColor.invalid.stim.hit = [0.5 0.5 0.8];
%   mColor.valid.unstim.FA = [0.8 0.1 0.1];
%   mColor.invalid.unstim.FA = [0.8 0.4 0.4];
%   mColor.valid.stim.FA = [0.8 0.0 0.8];
%   mColor.invalid.stim.FA = [0.7 0.3 0.7];
% 
% % Left: Hits, FAs: All blocks
%   plot(axisHandle(1),oriChange(1), probAll.left.valid.stim.FA, 'ok','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','none','markersize',8);hold(axisHandle(1), 'on'); 
%   plot(axisHandle(1),oriChange(1), probAll.left.invalid.stim.FA, 'ok','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8);
%   plot(axisHandle(1),oriChange(1), probAll.left.valid.unstim.FA, 'ok','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','none','markersize',8);
%   plot(axisHandle(1),oriChange(1), probAll.left.invalid.unstim.FA, 'ok','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8);
% 
%   plot(axisHandle(1),repmat(oriChange(1),2,1), [probAll.left.valid.stim.FA- ciProbAll.left.valid.stim.FA/2, probAll.left.valid.stim.FA+ ciProbAll.left.valid.stim.FA/2], '-', 'color',mColor.valid.stim.FA);
%   plot(axisHandle(1),repmat(oriChange(1),2,1), [probAll.left.invalid.stim.FA- ciProbAll.left.invalid.stim.FA/2, probAll.left.invalid.stim.FA+ ciProbAll.left.invalid.stim.FA/2], '-', 'color',mColor.invalid.stim.FA);
%   plot(axisHandle(1),repmat(oriChange(1),2,1), [probAll.left.valid.unstim.FA- ciProbAll.left.valid.unstim.FA/2, probAll.left.valid.unstim.FA+ ciProbAll.left.valid.unstim.FA/2], '-', 'color',mColor.valid.unstim.FA);
%   plot(axisHandle(1),repmat(oriChange(1),2,1), [probAll.left.invalid.unstim.FA- ciProbAll.left.invalid.unstim.FA/2, probAll.left.invalid.unstim.FA+ ciProbAll.left.invalid.unstim.FA/2], '-', 'color',mColor.invalid.unstim.FA);
% 
%   plot(axisHandle(1),oriChange(2:end), [probAll.left.valid.stim.hit], 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','color',mColor.valid.stim.hit,'markersize',8); 
%   plot(axisHandle(1),oriChange(2:end), [probAll.left.invalid.stim.hit], 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','color',mColor.invalid.stim.hit,'markersize',8); 
%   plot(axisHandle(1),oriChange(2:end), [probAll.left.valid.unstim.hit], 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','color',mColor.valid.unstim.hit,'markersize',8); 
%   plot(axisHandle(1),oriChange(2:end), [probAll.left.invalid.unstim.hit], 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','color',mColor.invalid.unstim.hit,'markersize',8); 
% 
%   plot(axisHandle(1),repmat(oriChange(2:end),2,1), [probAll.left.valid.stim.hit- ciProbAll.left.valid.stim.hit/2; probAll.left.valid.stim.hit+ ciProbAll.left.valid.stim.hit/2], '-', 'color',mColor.valid.stim.hit);
%   plot(axisHandle(1),repmat(oriChange(2:end),2,1), [probAll.left.invalid.stim.hit- ciProbAll.left.invalid.stim.hit/2; probAll.left.invalid.stim.hit+ ciProbAll.left.invalid.stim.hit/2], '-', 'color',mColor.invalid.stim.hit);
%   plot(axisHandle(1),repmat(oriChange(2:end),2,1), [probAll.left.valid.unstim.hit- ciProbAll.left.valid.unstim.hit/2; probAll.left.valid.unstim.hit+ ciProbAll.left.valid.unstim.hit/2], '-', 'color',mColor.valid.unstim.hit);
%   plot(axisHandle(1),repmat(oriChange(2:end),2,1), [probAll.left.invalid.unstim.hit- ciProbAll.left.invalid.unstim.hit/2; probAll.left.invalid.unstim.hit+ ciProbAll.left.invalid.unstim.hit/2], '-', 'color',mColor.invalid.unstim.hit);
%   set(axisHandle(1),'xGrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(1)-5 oriChange(end)+5],'ylim',[0 1.01],'xtick',oriChange,'FontSize',14);
%   hold(axisHandle(1), 'off'); box(axisHandle(1), 'off'); refreshdata(axisHandle(1));
%   xlabel(axisHandle(1),'Orientation change (deg)','FontSize',14);
%   ylabel(axisHandle(1),'probability of Hit & FA','FontSize',14);
%   title(axisHandle(1),'Left (overall)','FontSize',16,'FontWeight','bold');
% 
% % Right: Hits, FAs: All blocks
%   plot(axisHandle(2),oriChange(1), probAll.right.valid.stim.FA, 'ok','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','none','markersize',8);hold(axisHandle(2), 'on'); 
%   plot(axisHandle(2),oriChange(1), probAll.right.invalid.stim.FA, 'ok','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8);
%   plot(axisHandle(2),oriChange(1), probAll.right.valid.unstim.FA, 'ok','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','none','markersize',8);
%   plot(axisHandle(2),oriChange(1), probAll.right.invalid.unstim.FA, 'ok','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8);
% 
%   plot(axisHandle(2),repmat(oriChange(1),2,1), [probAll.right.valid.stim.FA- ciProbAll.right.valid.stim.FA/2, probAll.right.valid.stim.FA+ ciProbAll.right.valid.stim.FA/2], '-', 'color',mColor.valid.stim.FA);
%   plot(axisHandle(2),repmat(oriChange(1),2,1), [probAll.right.invalid.stim.FA- ciProbAll.right.invalid.stim.FA/2, probAll.right.invalid.stim.FA+ ciProbAll.right.invalid.stim.FA/2], '-', 'color',mColor.invalid.stim.FA);
%   plot(axisHandle(2),repmat(oriChange(1),2,1), [probAll.right.valid.unstim.FA- ciProbAll.right.valid.unstim.FA/2, probAll.right.valid.unstim.FA+ ciProbAll.right.valid.unstim.FA/2], '-', 'color',mColor.valid.unstim.FA);
%   plot(axisHandle(2),repmat(oriChange(1),2,1), [probAll.right.invalid.unstim.FA- ciProbAll.right.invalid.unstim.FA/2, probAll.right.invalid.unstim.FA+ ciProbAll.right.invalid.unstim.FA/2], '-', 'color',mColor.invalid.unstim.FA);
% 
%   plot(axisHandle(2),oriChange(2:end), [probAll.right.valid.stim.hit], 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','color',mColor.valid.stim.hit,'markersize',8); 
%   plot(axisHandle(2),oriChange(2:end), [probAll.right.invalid.stim.hit], 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','color',mColor.invalid.stim.hit,'markersize',8); 
%   plot(axisHandle(2),oriChange(2:end), [probAll.right.valid.unstim.hit], 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','color',mColor.valid.unstim.hit,'markersize',8); 
%   plot(axisHandle(2),oriChange(2:end), [probAll.right.invalid.unstim.hit], 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','color',mColor.invalid.unstim.hit,'markersize',8); 
% 
%   plot(axisHandle(2),repmat(oriChange(2:end),2,1), [probAll.right.valid.stim.hit- ciProbAll.right.valid.stim.hit/2; probAll.right.valid.stim.hit+ ciProbAll.right.valid.stim.hit/2], '-', 'color',mColor.valid.stim.hit);
%   plot(axisHandle(2),repmat(oriChange(2:end),2,1), [probAll.right.invalid.stim.hit- ciProbAll.right.invalid.stim.hit/2; probAll.right.invalid.stim.hit+ ciProbAll.right.invalid.stim.hit/2], '-', 'color',mColor.invalid.stim.hit);
%   plot(axisHandle(2),repmat(oriChange(2:end),2,1), [probAll.right.valid.unstim.hit- ciProbAll.right.valid.unstim.hit/2; probAll.right.valid.unstim.hit+ ciProbAll.right.valid.unstim.hit/2], '-', 'color',mColor.valid.unstim.hit);
%   plot(axisHandle(2),repmat(oriChange(2:end),2,1), [probAll.right.invalid.unstim.hit- ciProbAll.right.invalid.unstim.hit/2; probAll.right.invalid.unstim.hit+ ciProbAll.right.invalid.unstim.hit/2], '-', 'color',mColor.invalid.unstim.hit);
%   set(axisHandle(2),'xGrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(1)-5 oriChange(end)+5],'ylim',[0 1.01],'xtick',oriChange,'FontSize',14);
%   hold(axisHandle(2), 'off'); box(axisHandle(2), 'off'); refreshdata(axisHandle(2));
%   xlabel(axisHandle(2),'Orientation change (deg)','FontSize',14);
%   %ylabel(axisHandle(2),'Probability of Hit & FA','FontSize',14);
%   title(axisHandle(2),'Right (overall)','FontSize',16,'FontWeight','bold');
% 
% % Left: Hits, FAs: current block
%   plot(axisHandle(5),oriChange(1), prob.left.valid.stim.FA, 'ok','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','none','markersize',8);hold(axisHandle(5), 'on'); 
%   plot(axisHandle(5),oriChange(1), prob.left.invalid.stim.FA, 'ok','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8);
%   plot(axisHandle(5),oriChange(1), prob.left.valid.unstim.FA, 'ok','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','none','markersize',8);
%   plot(axisHandle(5),oriChange(1), prob.left.invalid.unstim.FA, 'ok','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8);
% 
%   plot(axisHandle(5),repmat(oriChange(1),2,1), [prob.left.valid.stim.FA- ciProb.left.valid.stim.FA/2, prob.left.valid.stim.FA+ ciProb.left.valid.stim.FA/2], '-', 'color',mColor.valid.stim.FA);
%   plot(axisHandle(5),repmat(oriChange(1),2,1), [prob.left.invalid.stim.FA- ciProb.left.invalid.stim.FA/2, prob.left.invalid.stim.FA+ ciProb.left.invalid.stim.FA/2], '-', 'color',mColor.invalid.stim.FA);
%   plot(axisHandle(5),repmat(oriChange(1),2,1), [prob.left.valid.unstim.FA- ciProb.left.valid.unstim.FA/2, prob.left.valid.unstim.FA+ ciProb.left.valid.unstim.FA/2], '-', 'color',mColor.valid.unstim.FA);
%   plot(axisHandle(5),repmat(oriChange(1),2,1), [prob.left.invalid.unstim.FA- ciProb.left.invalid.unstim.FA/2, prob.left.invalid.unstim.FA+ ciProb.left.invalid.unstim.FA/2], '-', 'color',mColor.invalid.unstim.FA);
% 
%   plot(axisHandle(5),oriChange(2:end), [prob.left.valid.stim.hit], 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','color',mColor.valid.stim.hit,'markersize',8); 
%   plot(axisHandle(5),oriChange(2:end), [prob.left.invalid.stim.hit], 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','color',mColor.invalid.stim.hit,'markersize',8); 
%   plot(axisHandle(5),oriChange(2:end), [prob.left.valid.unstim.hit], 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','color',mColor.valid.unstim.hit,'markersize',8); 
%   plot(axisHandle(5),oriChange(2:end), [prob.left.invalid.unstim.hit], 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','color',mColor.invalid.unstim.hit,'markersize',8); 
% 
%   plot(axisHandle(5),repmat(oriChange(2:end),2,1), [prob.left.valid.stim.hit- ciProb.left.valid.stim.hit/2; prob.left.valid.stim.hit+ ciProb.left.valid.stim.hit/2], '-', 'color',mColor.valid.stim.hit);
%   plot(axisHandle(5),repmat(oriChange(2:end),2,1), [prob.left.invalid.stim.hit- ciProb.left.invalid.stim.hit/2; prob.left.invalid.stim.hit+ ciProb.left.invalid.stim.hit/2], '-', 'color',mColor.invalid.stim.hit);
%   plot(axisHandle(5),repmat(oriChange(2:end),2,1), [prob.left.valid.unstim.hit- ciProb.left.valid.unstim.hit/2; prob.left.valid.unstim.hit+ ciProb.left.valid.unstim.hit/2], '-', 'color',mColor.valid.unstim.hit);
%   plot(axisHandle(5),repmat(oriChange(2:end),2,1), [prob.left.invalid.unstim.hit- ciProb.left.invalid.unstim.hit/2; prob.left.invalid.unstim.hit+ ciProb.left.invalid.unstim.hit/2], '-', 'color',mColor.invalid.unstim.hit);
%   set(axisHandle(5),'xGrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(1)-5 oriChange(end)+5],'ylim',[0 1.01],'xtick',oriChange,'FontSize',14);
%   hold(axisHandle(5), 'off'); box(axisHandle(5), 'off'); refreshdata(axisHandle(5));
%   xlabel(axisHandle(5),'Orientation change (deg)','FontSize',14);
%   ylabel(axisHandle(5),'probability of Hit & FA','FontSize',14);
%   title(axisHandle(5),strcat('Left (block# ',num2str(blkInd(end)+1),')'),'FontSize',16,'FontWeight','bold');
% 
% % Right: Hits, FAs: current block
%   plot(axisHandle(6),oriChange(1), prob.right.valid.stim.FA, 'ok','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','none','markersize',8);hold(axisHandle(6), 'on'); 
%   plot(axisHandle(6),oriChange(1), prob.right.invalid.stim.FA, 'ok','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8);
%   plot(axisHandle(6),oriChange(1), prob.right.valid.unstim.FA, 'ok','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','none','markersize',8);
%   plot(axisHandle(6),oriChange(1), prob.right.invalid.unstim.FA, 'ok','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8);
% 
%   plot(axisHandle(6),repmat(oriChange(1),2,1), [prob.right.valid.stim.FA- ciProb.right.valid.stim.FA/2, prob.right.valid.stim.FA+ ciProb.right.valid.stim.FA/2], '-', 'color',mColor.valid.stim.FA);
%   plot(axisHandle(6),repmat(oriChange(1),2,1), [prob.right.invalid.stim.FA- ciProb.right.invalid.stim.FA/2, prob.right.invalid.stim.FA+ ciProb.right.invalid.stim.FA/2], '-', 'color',mColor.invalid.stim.FA);
%   plot(axisHandle(6),repmat(oriChange(1),2,1), [prob.right.valid.unstim.FA- ciProb.right.valid.unstim.FA/2, prob.right.valid.unstim.FA+ ciProb.right.valid.unstim.FA/2], '-', 'color',mColor.valid.unstim.FA);
%   plot(axisHandle(6),repmat(oriChange(1),2,1), [prob.right.invalid.unstim.FA- ciProb.right.invalid.unstim.FA/2, prob.right.invalid.unstim.FA+ ciProb.right.invalid.unstim.FA/2], '-', 'color',mColor.invalid.unstim.FA);
% 
%   plot(axisHandle(6),oriChange(2:end), [prob.right.valid.stim.hit], 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','color',mColor.valid.stim.hit,'markersize',8); 
%   plot(axisHandle(6),oriChange(2:end), [prob.right.invalid.stim.hit], 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','color',mColor.invalid.stim.hit,'markersize',8); 
%   plot(axisHandle(6),oriChange(2:end), [prob.right.valid.unstim.hit], 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','color',mColor.valid.unstim.hit,'markersize',8); 
%   plot(axisHandle(6),oriChange(2:end), [prob.right.invalid.unstim.hit], 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','color',mColor.invalid.unstim.hit,'markersize',8); 
% 
%   plot(axisHandle(6),repmat(oriChange(2:end),2,1), [prob.right.valid.stim.hit- ciProb.right.valid.stim.hit/2; prob.right.valid.stim.hit+ ciProb.right.valid.stim.hit/2], '-', 'color',mColor.valid.stim.hit);
%   plot(axisHandle(6),repmat(oriChange(2:end),2,1), [prob.right.invalid.stim.hit- ciProb.right.invalid.stim.hit/2; prob.right.invalid.stim.hit+ ciProb.right.invalid.stim.hit/2], '-', 'color',mColor.invalid.stim.hit);
%   plot(axisHandle(6),repmat(oriChange(2:end),2,1), [prob.right.valid.unstim.hit- ciProb.right.valid.unstim.hit/2; prob.right.valid.unstim.hit+ ciProb.right.valid.unstim.hit/2], '-', 'color',mColor.valid.unstim.hit);
%   plot(axisHandle(6),repmat(oriChange(2:end),2,1), [prob.right.invalid.unstim.hit- ciProb.right.invalid.unstim.hit/2; prob.right.invalid.unstim.hit+ ciProb.right.invalid.unstim.hit/2], '-', 'color',mColor.invalid.unstim.hit);
%   set(axisHandle(6),'xGrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(1)-5 oriChange(end)+5],'ylim',[0 1.01],'xtick',oriChange,'FontSize',14);
%   hold(axisHandle(6), 'off'); box(axisHandle(6), 'off'); refreshdata(axisHandle(6));
%   xlabel(axisHandle(6),'Orientation change (deg)','FontSize',14);
%   %ylabel(axisHandle(6),'Probability of Hit & FA','FontSize',14);
%   title(axisHandle(6),strcat('Right (block# ',num2str(blkInd(end)+1),')'),'FontSize',16,'FontWeight','bold');
% 
% % Left: d-prime and criterion: All blocks
%   limAll = [dprimeAll.left.valid.stim, dprimeAll.left.invalid.stim, dprimeAll.left.valid.unstim, dprimeAll.left.invalid.unstim,...
%             dprimeAll.right.valid.stim, dprimeAll.right.invalid.stim, dprimeAll.right.valid.unstim, dprimeAll.right.invalid.unstim,...
%             critAll.left.valid.stim, critAll.left.invalid.stim, critAll.left.valid.unstim, critAll.left.invalid.unstim,...
%             critAll.right.valid.stim, critAll.right.invalid.stim, critAll.right.valid.unstim, critAll.right.invalid.unstim];
% 
%   if ~isnan(nanmin(limAll)) 
%       ylimMin =nanmin(limAll);
%   else
%       ylimMin = 0;
%   end
% 
%   if ~isnan(nanmax(limAll)) 
%       ylimMax =nanmax(limAll);
%   else
%       ylimMax = 1;
%   end
%   YLim = [1.2*ylimMin 1.2*ylimMax] ;
% 
% 
%   plot(axisHandle(3), [0 90], [0 0], 'k', 'linewidth', 1);hold(axisHandle(3), 'on'); 
%   plot(axisHandle(3),oriChange(2:end), dprimeAll.left.valid.stim, 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.hit);
%   plot(axisHandle(3),oriChange(2:end), dprimeAll.left.invalid.stim, 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.hit); 
%   plot(axisHandle(3),oriChange(2:end), dprimeAll.left.valid.unstim, 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.hit); 
%   plot(axisHandle(3),oriChange(2:end), dprimeAll.left.invalid.unstim, 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.hit); 
%   plot(axisHandle(3),oriChange(2:end), critAll.left.valid.stim, '^-','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.FA); 
%   plot(axisHandle(3),oriChange(2:end), critAll.left.invalid.stim, '^-','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.FA); 
%   plot(axisHandle(3),oriChange(2:end), critAll.left.valid.unstim, '^-','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.FA); 
%   plot(axisHandle(3),oriChange(2:end), critAll.left.invalid.unstim, '^-','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.FA); 
%   set(axisHandle(3),'xGrid','on','yGrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(2)-5 oriChange(end)+5],'ylim',YLim,'xtick',oriChange,'FontSize',14);
%   hold(axisHandle(3), 'off'); box(axisHandle(3), 'off'); refreshdata(axisHandle(3));
%   xlabel(axisHandle(3),'Orientation change (deg)','FontSize',14);
%   ylabel(axisHandle(3),'d-Prime & Criterion','FontSize',14);
% 
% % Right: dprime and criterion: All blocks
%   plot(axisHandle(4), [0 90], [0 0], 'k', 'linewidth', 1);hold(axisHandle(4), 'on'); 
%   plot(axisHandle(4),oriChange(2:end), dprimeAll.right.valid.stim, 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.hit);
%   plot(axisHandle(4),oriChange(2:end), dprimeAll.right.invalid.stim, 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.hit); 
%   plot(axisHandle(4),oriChange(2:end), dprimeAll.right.valid.unstim, 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.hit); 
%   plot(axisHandle(4),oriChange(2:end), dprimeAll.right.invalid.unstim, 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.hit); 
%   plot(axisHandle(4),oriChange(2:end), critAll.right.valid.stim, '^-','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.FA); 
%   plot(axisHandle(4),oriChange(2:end), critAll.right.invalid.stim, '^-','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.FA); 
%   plot(axisHandle(4),oriChange(2:end), critAll.right.valid.unstim, '^-','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.FA); 
%   plot(axisHandle(4),oriChange(2:end), critAll.right.invalid.unstim, '^-','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.FA); 
%   set(axisHandle(4),'Xgrid','on','yGrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(2)-5 oriChange(end)+5],'ylim',YLim,'xtick',oriChange,'FontSize',14);
%   hold(axisHandle(4), 'off'); box(axisHandle(4), 'off'); refreshdata(axisHandle(4));
%   xlabel(axisHandle(4),'Orientation change (deg)','FontSize',14);
%   %ylabel(axisHandle(4),'d-Prime & Criterion','FontSize',14);
% 
% 
%   % Left: d-prime and criterion: current block
%   limC = [dprime.left.valid.stim(end,:), dprime.left.invalid.stim(end,:), dprime.left.valid.unstim(end,:), dprime.left.invalid.unstim(end,:),...
%             dprime.right.valid.stim(end,:), dprime.right.invalid.stim(end,:), dprime.right.valid.unstim(end,:), dprime.right.invalid.unstim(end,:),...
%             crit.left.valid.stim(end,:), crit.left.invalid.stim(end,:), crit.left.valid.unstim(end,:), crit.left.invalid.unstim(end,:),...
%             crit.right.valid.stim(end,:), crit.right.invalid.stim(end,:), crit.right.valid.unstim(end,:), crit.right.invalid.unstim(end,:)];
% 
%   if ~isnan(nanmin(limC)) 
%       ylimMinC =nanmin(limC);
%   else
%       ylimMinC = 0;
%   end
% 
%   if ~isnan(nanmax(limC)) 
%       ylimMaxC =nanmax(limC);
%   else
%       ylimMaxC = 1;
%   end
%   YLimC = [1.2*ylimMinC 1.2*ylimMaxC] ;
% 
% 
%   plot(axisHandle(7), [0 90], [0 0], 'k', 'linewidth', 1);hold(axisHandle(7), 'on'); 
%   plot(axisHandle(7),oriChange(2:end), dprime.left.valid.stim(end,:), 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.hit);
%   plot(axisHandle(7),oriChange(2:end), dprime.left.invalid.stim(end,:), 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.hit); 
%   plot(axisHandle(7),oriChange(2:end), dprime.left.valid.unstim(end,:), 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.hit); 
%   plot(axisHandle(7),oriChange(2:end), dprime.left.invalid.unstim(end,:), 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.hit); 
%   plot(axisHandle(7),oriChange(2:end), crit.left.valid.stim(end,:), '^-','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.FA); 
%   plot(axisHandle(7),oriChange(2:end), crit.left.invalid.stim(end,:), '^-','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.FA); 
%   plot(axisHandle(7),oriChange(2:end), crit.left.valid.unstim(end,:), '^-','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.FA); 
%   plot(axisHandle(7),oriChange(2:end), crit.left.invalid.unstim(end,:), '^-','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.FA); 
%   set(axisHandle(7),'xGrid','on','yGrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(2)-5 oriChange(end)+5],'ylim',YLimC,'xtick',oriChange,'FontSize',14);
%   hold(axisHandle(7), 'off'); box(axisHandle(7), 'off'); refreshdata(axisHandle(7));
%   xlabel(axisHandle(7),'Orientation change (deg)','FontSize',14);
%   ylabel(axisHandle(7),'d-Prime & Criterion','FontSize',14);
% 
% % Right: dprime and criterion: current block
%   plot(axisHandle(8), [0 90], [0 0], 'k', 'linewidth', 1);hold(axisHandle(8), 'on'); 
%   plot(axisHandle(8),oriChange(2:end), dprime.right.valid.stim(end,:), 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.hit);
%   plot(axisHandle(8),oriChange(2:end), dprime.right.invalid.stim(end,:), 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.hit); 
%   plot(axisHandle(8),oriChange(2:end), dprime.right.valid.unstim(end,:), 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.hit); 
%   plot(axisHandle(8),oriChange(2:end), dprime.right.invalid.unstim(end,:), 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.hit); 
%   plot(axisHandle(8),oriChange(2:end), crit.right.valid.stim(end,:), '^-','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.FA); 
%   plot(axisHandle(8),oriChange(2:end), crit.right.invalid.stim(end,:), '^-','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.FA); 
%   plot(axisHandle(8),oriChange(2:end), crit.right.valid.unstim(end,:), '^-','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.FA); 
%   plot(axisHandle(8),oriChange(2:end), crit.right.invalid.unstim(end,:), '^-','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.FA); 
%   set(axisHandle(8),'Xgrid','on','yGrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(2)-5 oriChange(end)+5],'ylim',YLimC,'xtick',oriChange,'FontSize',14);
%   hold(axisHandle(8), 'off'); box(axisHandle(8), 'off'); refreshdata(axisHandle(8));
%   xlabel(axisHandle(8),'Orientation change (deg)','FontSize',14);
%   %ylabel(axisHandle(8),'d-Prime & Criterion','FontSize',14);
% 
% %  % Plot of d' and c for all blocks: 
% % limC = [dprime.left.valid.stim(:); dprime.left.invalid.stim(:); dprime.left.valid.unstim(:); dprime.left.invalid.unstim(:);...
% %         dprime.right.valid.stim(:); dprime.right.invalid.stim(:); dprime.right.valid.unstim(:); dprime.right.invalid.unstim(:);...
% %         crit.left.valid.stim(:); crit.left.invalid.stim(:); crit.left.valid.unstim(:); crit.left.invalid.unstim(:);...
% %         crit.right.valid.stim(:); crit.right.invalid.stim(:); crit.right.valid.unstim(:); crit.right.invalid.unstim(:)];
% %       
% %   if ~isnan(nanmin(limC)) 
% %       ylimMinC =nanmin(limC);
% %   else
% %       ylimMinC = 0;
% %   end
% %   
% %   if ~isnan(nanmax(limC)) 
% %       ylimMaxC =nanmax(limC);
% %   else
% %       ylimMaxC = 1;
% %   end
% %   YLimC = [1.2*ylimMinC 1.2*ylimMaxC] ;
% %   oriXall =[]; oriChangeT = [];
% %   for ii= 1:nBlock
% %       oriX = (ii-1)*15 + oriChange(2:end);
% %       plot(axisHandle(9), [oriX(end)+5 oriX(end)+5], [-.5 3], 'k', 'linewidth', 1);hold(axisHandle(9), 'on');
% %       
% %       plot(axisHandle(9),oriX, crit.left.valid.stim(ii), 'o-','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','w','markersize',10,'color',mColor.valid.stim.FA); 
% %       plot(axisHandle(9),oriX, crit.left.invalid.stim(ii), 'o-','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.FA); 
% %       pLC = plot(axisHandle(9),oriX, crit.left.valid.unstim(ii), 'o-','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','w','markersize',10,'color',mColor.valid.unstim.FA); 
% %       plot(axisHandle(9),oriX, crit.left.invalid.unstim(ii), 'o-','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.FA); 
% %  
% %       plot(axisHandle(9),oriX, crit.right.valid.stim(ii), 's-','markerfacecolor',mColor.valid.stim.FA, 'markeredgecolor','k','markersize',8,'color',mColor.valid.stim.FA); 
% %       plot(axisHandle(9),oriX, crit.right.invalid.stim(ii), 's-','markeredgecolor',mColor.invalid.stim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.FA); 
% %       pRC = plot(axisHandle(9),oriX, crit.right.valid.unstim(ii), 's-','markerfacecolor',mColor.valid.unstim.FA, 'markeredgecolor','k','markersize',8,'color',mColor.valid.unstim.FA); 
% %       plot(axisHandle(9),oriX, crit.right.invalid.unstim(ii), 's-','markeredgecolor',mColor.invalid.unstim.FA, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.FA); 
% %  
% %   
% %       plot(axisHandle(9),oriX, dprime.left.valid.stim(ii), 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','w','markersize',10,'color',mColor.valid.stim.hit);
% %       plot(axisHandle(9),oriX, dprime.left.invalid.stim(ii), 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.hit); 
% %       pL=plot(axisHandle(9),oriX, dprime.left.valid.unstim(ii), 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','w','markersize',10,'color',mColor.valid.unstim.hit); 
% %       plot(axisHandle(9),oriX, dprime.left.invalid.unstim(ii), 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.hit); 
% %   
% %       plot(axisHandle(9),oriX, dprime.right.valid.stim(ii), 's-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','k','markersize',8,'color',mColor.valid.stim.hit);
% %       plot(axisHandle(9),oriX, dprime.right.invalid.stim(ii), 's-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.hit); 
% %       pR=plot(axisHandle(9),oriX, dprime.right.valid.unstim(ii), 's-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','k','markersize',8,'color',mColor.valid.unstim.hit); 
% %       plot(axisHandle(9),oriX, dprime.right.invalid.unstim(ii), 's-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.hit); 
% % 
% %      
% %       oriXall =sort([oriXall; oriX(:)]);
% %       oriChangeT =[oriChangeT; oriChange(2:end)];
% %   end
% %   set(axisHandle(9),'xGrid','on','yGrid','on','color','none','TickDir','out','tickLength',[0.005 0.005],'xlim',[oriXall(1)-5 oriXall(end)+5],'xtick',oriXall,'xticklabel',oriChangeT,'FontSize',14,'ylim',YLimC);
% %   hold(axisHandle(9), 'off'); box(axisHandle(9), 'off'); refreshdata(axisHandle(9));
% %   xlabel(axisHandle(9 ),'Orientation change (deg)','FontSize',14);
% %   ylabel(axisHandle(9),'d-Prime & Criterion','FontSize',14);
% %   hl=legend([pL; pR; pLC; pRC],'d'', Left', 'd'', Right','c, Left', 'c, Right','Location','NorthEastOutside'); set(hl, 'Box', 'off','Color', 'none')
% %  
% 
% 
% % % spike counts
% % %%% spike count histogram: refernce events are 'goalOn' and 'react'
% % xMin = 0; xMax = 250; 
% % sigma=0;
% % meanSampleOn = zeros(nOri-1,1);
% % for locT = {'left','right'}
% %     loc = locT{:};
% %     for valT = {'invalid','valid'}
% %         val = valT{:};
% %         for stmT = {'stim','unstim'}
% %             stm = stmT{:};
% %             for dOri =1:nOri-1
% %                 if nNonmatch.(loc).(val).(stm)(dOri)>=1
% %                    events = [sampleOnAll(ind.(loc).(val).(stm).hit{dOri}), sampleOnAll(ind.(loc).(val).(stm).FA{1})];
% %                    if ~cellfun(@isempty, completeSpike0)
% %                       spikes = [completeSpike0(ind.(loc).(val).(stm).hit{dOri}); completeSpike0(ind.(loc).(val).(stm).FA{1})];
% %                    else
% %                       spikes ={[]};
% %                    end
% %                    %sampleOn resonse
% %                    [~, meanCountT] = spikePSTH(events, spikes, 'bin',250, 'xMin',xMin, 'xMax',xMax, 'sigma',sigma);  % w.r.t. FixOn
% %                    meanCount.(loc).(val).(stm)(dOri) = meanCountT*(1000/250); %in Hz
% %                 else
% %                     meanCount.(loc).(val).(stm)(dOri) = NaN;
% %                 end
% %             end
% %         end
% %     end
% % end
% % 
% % %ploting spike rates: test is on Left
% %   limAll2 = [meanCount.left.valid.stim, meanCount.left.invalid.stim, meanCount.left.valid.unstim, meanCount.left.invalid.unstim,...
% %             meanCount.right.valid.stim, meanCount.right.invalid.stim, meanCount.right.valid.unstim, meanCount.right.invalid.unstim];
% %       
% %   if ~isnan(nanmin(limAll2)) 
% %       ylimMin2 =nanmin(limAll2);
% %   else
% %       ylimMin2 = 0;
% %   end
% %   
% %   if ~isnan(nanmax(limAll2)) 
% %       ylimMax2 =nanmax(limAll2);
% %   else
% %       ylimMax2 = 1;
% %   end
% %   if ylimMax2>0
% %      YLim2 = [1.2*ylimMin2 1.2*ylimMax2] ;
% %   else
% %      YLim2 =[0 1];
% %   end
% %       
% %   
% %  plot(axisHandle(3), oriChange(2:end), meanCount.left.valid.stim, 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.hit);hold(axisHandle(3), 'on'); 
% %  plot(axisHandle(3), oriChange(2:end), meanCount.left.invalid.stim, 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.hit);
% %  plot(axisHandle(3), oriChange(2:end), meanCount.left.valid.unstim, 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.hit);
% %  plot(axisHandle(3), oriChange(2:end), meanCount.left.invalid.unstim, 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.hit);
% %  set(axisHandle(3),'Xgrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(2)-5 oriChange(end)+5],'ylim',YLim2,'xtick',oriChange,'FontSize',14);
% %  hold(axisHandle(3), 'off'); box(axisHandle(3), 'off'); refreshdata(axisHandle(3));
% %  xlabel(axisHandle(3),'Orientation change (deg)','FontSize',14);
% %  ylabel(axisHandle(3),'Spikes/s','FontSize',14);
% %  
% %  %ploting spike rates: test is on right
% %  plot(axisHandle(6), oriChange(2:end), meanCount.right.valid.stim, 'o-','markerfacecolor',mColor.valid.stim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.stim.hit);hold(axisHandle(6), 'on'); 
% %  plot(axisHandle(6), oriChange(2:end), meanCount.right.invalid.stim, 'o-','markeredgecolor',mColor.invalid.stim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.stim.hit);
% %  plot(axisHandle(6), oriChange(2:end), meanCount.right.valid.unstim, 'o-','markerfacecolor',mColor.valid.unstim.hit, 'markeredgecolor','none','markersize',8,'color',mColor.valid.unstim.hit);
% %  plot(axisHandle(6), oriChange(2:end), meanCount.right.invalid.unstim, 'o-','markeredgecolor',mColor.invalid.unstim.hit, 'markerfacecolor','none','markersize',8,'color',mColor.invalid.unstim.hit);
% %  set(axisHandle(6),'Xgrid','on','color','none','TickDir','out','tickLength',[0.025 0.025],'xlim',[oriChange(2)-5 oriChange(end)+5],'ylim',YLim2,'xtick',oriChange,'FontSize',14);
% %  hold(axisHandle(6), 'off'); box(axisHandle(6), 'off'); refreshdata(axisHandle(6));
% %  xlabel(axisHandle(6),'Orientation change (deg)','FontSize',14);
% %  ylabel(axisHandle(6),'Spikes/s','FontSize',14);
% %  
 
  % % end %function end
