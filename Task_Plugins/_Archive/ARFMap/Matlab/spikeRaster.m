function spikeRaster(eventTS, spikeTS, varargin)

% plots spike raster for online spike data: Supriya Ghosh
%
% Inputs:
%        eventTS     : timeStamps of events, in ms, array
%        spikeTS     : timeStamps of spikes, in ms, cell aray
% Optional inputs:  
%        xMin        : min x-axis limit (default, -100 ms)
%        xMax        : max x-axis limit (default, +100 ms)
%        axis_handle : figure handle for the plot (optional)
% Outputs:          
%        raster  plot with axis_handle

% Example demo data
%  clear all; close all; clc
%  xMin = -200;xMax = 400;
%  dParams.figure = figure('Name','Spike rate: ToneOn','NumberTitle','Off'); screenSize = get(groot, 'screenSize');
%  set(dParams.figure,'Position', [20, 20, 800, 400]);set(gcf,'color','w')
%  axis_handle = subplot('Position',[0.1, 0.7, 0.2, 0.2]); 
%  T = 10000; %data length (10 s)
%  fr = poissrnd(50);   %mean spike rate (10 Hz)
%  eventTS = poissrnd([100:1000:T]);
%  for i=1:length(eventTS)
%      spikeTS{i} = sort(randsample([(eventTS(i)-500):(eventTS(i)+500)], fr));
%  end

 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Intiation of optional inputs
xMin = getVararg(varargin,'xMin');
if isempty(xMin)
    xMin = -100;
end
xMax = getVararg(varargin,'xMax');
if isempty(xMax)
    xMax = 100;
end
axis_handle = getVararg(varargin,'axis_handle');
if isempty(axis_handle)
    axis_handle = subplot('Position',[0.1, 0.6, 0.2, 0.2]); 
end

%% Aligning spike timestamps
nEvent = length(eventTS);
    
if ~isempty(nEvent)
   xMinR = eventTS(:) + xMin; 
   xMaxR = eventTS(:) + xMax;
   for evtIndx = 1:nEvent
       if ~cellfun(@isempty,spikeTS)
          k = find(xMinR(evtIndx)<spikeTS{evtIndx} & spikeTS{evtIndx}<=xMaxR(evtIndx));
          normSpikeTS = spikeTS{evtIndx}(k) - eventTS(evtIndx); % normalized spike timestamps around the event
          raster{evtIndx,1} = normSpikeTS;
       else
          raster{evtIndx,1} = NaN;
       end
       % plot raster
       %plot(axis_handle, repmat(raster{evtIndx}, [2 1]),repmat([evtIndx-0.25; evtIndx+0.25], [1, length(raster{evtIndx})]),'-k'); hold(axis_handle, 'on');
       plot(axis_handle, raster{evtIndx}, evtIndx*ones(1,length(raster{evtIndx})),'+k'); hold(axis_handle, 'on');
end
else
   raster = {NaN(1,nBin)};
end
set(axis_handle, 'box', 'off', 'tickdir', 'out', 'ticklength', [0.025 0.025], 'ydir', 'reverse', 'xlim', [xMin xMax], 'ylim', [0 nEvent+1], 'fontsize', 14)

%% Optinal Inputs
function a = getVararg(v, param)
         ind = find(strcmpi(v, param)) + 1;
         if isempty(ind)
            a = [];
         else
            a = v{ind};
         end
end

end
