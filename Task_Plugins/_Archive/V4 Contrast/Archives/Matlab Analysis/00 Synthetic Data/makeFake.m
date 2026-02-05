function makeFake

files =             [25      25];
contrasts =         [5      12];
orientations =      [4      2];
contrastFactor =    [4.0    1.58];
overContrast =      [0      1];
preStimTimeMS =     [500    500];
stimulusMS =        [100    100];
interstimMS =       [225    225];
stimReps =          [20     20];
c50 =               [10     10];
n =                 [2      2];
rMax =              [100    50];
variance =          [false   false];
    
types = length(files);
nameCount = 0;
countStartMS = 50;
countStopMS = 200;

for i = 1:types
    tFile = [];
    tFile.dataType = 'Contrast';
    tFile.createDate = now;
    tFile.dataVersion = 2;
    tFile.gabor.orientationDeg = 0;
    tFile.gabor.azimuthDeg = 0.0;
    tFile.gabor.elevationDeg = 0.0;
    tFile.gabor.sigmaDeg = 1.0;
    tFile.gabor.sf = 1.0;    
    tFile.preStimTime = preStimTimeMS(i);
    tFile.stimulusMS = stimulusMS(i);
    tFile.interstimMS = interstimMS(i);
    tFile.orientations = orientations(i);
    tFile.contrasts = contrasts(i);
    tFile.contrastFactor = contrastFactor(i);
    tFile.overContrast = overContrast(i);
    tFile.medianTargetS = 1.0;
    tFile.maxTargetS = 1.0;
    
% For simplicity there are file.contrasts stimuli per trial, and
% orientation increments for each trial.  Thus, the number of trials
% equalts file.orientations * stimReps(i)

    for f = 1:files(i)
        file = tFile;
        file.fileName = sprintf('test%02d', nameCount);
        display(file.fileName);
        nameCount = nameCount + 1;
        prefOriIndex = floor(rand(1) * orientations(i));
        trials = [];
        trialCount = 1;
        for t = 1:stimReps(i) * file.orientations
            for a = 1:2
                oriIndex = mod(t - 1, file.orientations);
                trials(trialCount).attendLoc = a;
                trials(trialCount).instructionTrial = false;
                trials(trialCount).eotCode = 0;                  % all correct for now
                trials(trialCount).sp = [];
                contrastIndex = 0;
                for s = 1:contrasts(i);
                    onTime = file.preStimTime + (s - 1) * ...
                        (file.stimulusMS + file.interstimMS);
                    trials(trialCount).stim(s).onTime = onTime;
                    trials(trialCount).stim(s).offTime = onTime + file.stimulusMS;
                    contrast = contrastFromIndex(contrastIndex + 1, ...
                        file.contrasts, file.contrastFactor, file.overContrast);              
                    for l = 1:2
                        trials(trialCount).stim(s).loc(l).type = 1;
                        trials(trialCount).stim(s).loc(l).oriIndex = oriIndex;
                        trials(trialCount).stim(s).loc(l).contrastIndex = contrastIndex;
                        trials(trialCount).stim(s).loc(l).contrast = contrast;
                    end

% Add spikes to the spike array for this stimulus
            
                    oriDifference = min(abs(oriIndex - prefOriIndex), ...
                                    abs(abs(oriIndex - prefOriIndex) - orientations(i)));
                    oriFactor = 1.0 - 0.5 * oriDifference / (orientations(i)/ 2);
                    spikeRate = rMax(i) * contrast^n(i) / (contrast^n(i) + c50(i)^n(i));
                    spikeRate = spikeRate * oriFactor;
                    spikeCount = spikeRate * (countStopMS - countStartMS) / 1000.0;
                    if (a > 1) 
                        spikeCount = spikeCount * 0.5;
                    end
                    if (spikeCount > 0) 
                        spikeInterval = (countStopMS - countStartMS) / spikeCount;
                        sp = [];
                        for spike = 1:spikeCount
                            spikeTime = floor((onTime + countStartMS + ...
                                        (spike - 1) * spikeInterval));
                            sp = [sp spikeTime];
                        end
                        trials(trialCount).sp = [trials(trialCount).sp sp];
                    end
                    contrastIndex = contrastIndex + 1;
                end
                trialCount = trialCount + 1;
            end
        end
        save(['/Data/t/Matlab/' file.fileName], 'file', 'trials');
    end
end

