function [file, trials] = readLLFile22(fileName)
%
% Read a Lablib data file that was created under Format 2 and translate it into Matlab format.  Format
% 2 was used on MacII machines with PPC 32-bit processors.
%

    [path, name] = fileparts(fileName);
    destFile = fullfile(path, 'Matlab', name);
    if isfile([destFile, '.mat'])
        load([destFile, '.mat'], 'file', 'trials');
        return;
    end
    [fileInfo] = readLLBinaryHeader(fileName);                  % check format, read user-defined events
	[fileInfo, file, trials] = compileTrialEvents(fileInfo);    % compile header and trial information
	fclose(fileInfo.fid);
    if ~exist(fullfile(path, 'Matlab'), 'dir')
        mkdir(fullfile(path, 'Matlab'));
    end
    save(destFile, 'file', 'trials');
end

%%
function [fileInfo, file, trials] = compileTrialEvents(fileInfo)

% Scan through the full file reading events. Those before the first evtime event are stored in the "file" struct.  
% Those coming after are bundled into trials and stored in the "trials" struct.

	numEventTypes = length(fileInfo.eventDefs);
    for i = 1:numEventTypes                                     % get key event types
        switch fileInfo.eventDefs(i).name
            case 'text' 
                textIndex = i;
            case 'evtime'
                evtimeIndex = i;
            case 'eof'
                eofIndex = i;
        end
    end
    t = 0;
    bufferMax = 100000;
    spikeBuffer = zeros(1, bufferMax);                          % buffer for spikes within trials
    numSpikes = 0;
    numChannels = 4;
    sampleBuffer = zeros(numChannels, bufferMax);               % buffer for samples within trials
    numSamples = zeros(1, numChannels);                         
    numFileEvents = zeros(1, numEventTypes);                    % count of different event types within header
    numTrialEvents = zeros(1, numEventTypes);                   % count of different event types within trials
	fseek(fileInfo.fid, fileInfo.startOfData, 'bof');       	% rewind to start of file
    inHeader = true;
	while feof(fileInfo.fid) == 0
		e = fread(fileInfo.fid, 1, 'uint16');                   % read the first word of event, interpret it
        if isempty(e) || feof(fileInfo.fid)                     % end of file?
			break;
        end
        isSpike = bitand(e, 0x8000);                            % check first for spike events
        if isSpike
            if ~inHeader                                        % skip spikes in header
                numSpikes = numSpikes + 1;
                spikeBuffer(numSpikes) = bitand(e, 0x7fff);
            end
            continue;
        end
        isSample = bitand(e, 0x4000);                           % next check for AD sample events
        if isSample
            if ~inHeader                                        % skip samples in header
                channel = bitshift(bitand(e, 0x3000), -12) + 1;
                numSamples(channel) = numSamples(channel) + 1;
                sampleBuffer(channel, numSamples(channel)) = bitand(e, 0x0fff);
            end
            continue;
        end
        eType = bitshift(bitand(e, 0x3f00), -8);                % get type of event
        eData = bitand(e, 0x00ff);                              % get data bits for event
        if eType < 1 || eType > numEventTypes
			error('Bad event code = %d', eType);
        end
% 		fp = ftell(fileInfo.fid);
        numParams = fileInfo.eventDefs(eType).nParams;          % number of 16-bit parameters in event
        switch fileInfo.eventDefs(eType).dataType
            case 0                                              % no data, set data to zero
                eData = 0;
            case 3                                              % parameter length, overwrite the default numParams
                numParams = eData;
                eData = 0;
        end
        if (numParams > 0)                                      % if there are parameters, read and process them
            if eType == textIndex
                epBuffer = fread(fileInfo.fid, numParams * 2, 'char*1');
                if isempty(epBuffer) || feof(fileInfo.fid)
                    error("%s", eoferror);
                end
                epBuffer = char(epBuffer(1:find(epBuffer == 0, 1) - 1))';
            else
                epBuffer = fread(fileInfo.fid, numParams, 'int16');
                if isempty(epBuffer) || feof(fileInfo.fid)
                    error("%s", eoferror);
                end
            end
        else
            epBuffer = [];
        end
        if (eType == evtimeIndex)                               % get the event time, referenced to last evtime event
            baseTime = fread(fileInfo.fid, 1, 'uint32');
            if isempty(baseTime) || feof(fileInfo.fid)
                error("%s", eoferror);
            end
            eTime = 0;
        else
            eTime = fread(fileInfo.fid, 1, 'uint16');
            if feof(fileInfo.fid)
                error("%s", eoferror);
            end
        end
        
        switch eType
            case evtimeIndex
                % use evtime to mark the start of each trial.  This is because some experiments had events between
                % evtime and trial
                inHeader = false;
                if t > 0                                % insert any spikes or samples
                    if numSpikes > 0
                        trial.spikes = spikeBuffer(1:numSpikes);
                        numSpikes = 0;
                    else
                        trial.spikes = [];
                    end
                    for c = 1:numChannels
                        if numSamples(c) > 0
                            fieldName = sprintf('channel%d', c - 1);
                            trial.(fieldName) = sampleBuffer(c, 1:numSamples(c));
                            numSamples(c) = 0;
                        end
                    end
                    trials{t} = trial; %#ok<*AGROW>
                    trial = [];
                    numTrialEvents = zeros(1, numEventTypes);
                end
                t = t + 1;
                trial.evtime.data = eData;
                trial.evtime.time = baseTime;
           case eofIndex
               % make sure the final trial get stored when we hit the end of file
              	if t > 0 
                    if numSpikes > 0
                        trial.spikes = spikeBuffer(1:numSpikes);
                    else
                        trial.spikes = [];
                    end
                    trials{t} = trial;
                end
                break;                          % exit from event processing
            otherwise
               % generic events simply get loaded into the file or trial struct.  Trial event are later transferred
               % to the trials struct
                fieldName = fileInfo.eventDefs(eType).name;
                if inHeader
                    numFileEvents(eType) = numFileEvents(eType) + 1;
                    file.(fieldName){numFileEvents(eType)}.code = eData;
                    file.(fieldName){numFileEvents(eType)}.data = epBuffer;
                else
                    numTrialEvents(eType) = numTrialEvents(eType) + 1;
                    trial.(fieldName){numTrialEvents(eType)}.time = eTime;
                    trial.(fieldName){numTrialEvents(eType)}.code = eData;
                    trial.(fieldName){numTrialEvents(eType)}.data = epBuffer;
                end
        end
	end
end

%%
function fileInfo = extractEntry(fileInfo, index, entryText)
        textFields = textscan(entryText, '%s%d%d');
        fileInfo.eventDefs(index).name = textFields{1}{1};
        fileInfo.eventDefs(index).number = index;
        fileInfo.eventDefs(index).dataType = textFields{2}(1);
        fileInfo.eventDefs(index).nParams = textFields{3}(1);
        fileInfo.eventDefs(index).dataBytes = fileInfo.eventDefs(index).nParams * 2;
end

function [fid, fileName, pathName] = openLLDataFile(fullFileName, byteOrder)
% Check if there is a path in fullFileName.
% If not check if file is in current dirctory or /Data/*/fileName where * is the first letter of the
% file name.

	% is there a path in the file name?
	%slashIndex = strfind(fullFileName, '/');
	slashIndex = strfind(fullFileName, filesep);
	machform = byteOrder;

	if ~isempty(slashIndex)
		% parse out explicit path
		pathName = fullFileName(1 : slashIndex(end));
		fileName = fullFileName(slashIndex(end) + 1 : end);

		% try to open with explicit path
		%fid = fopen(fullFileName,'r');
		fid = fopen(fullFileName,'r',machform);
		if fid == -1
			% didn't find file in explicit path
			error(['Could not open file ' fileName ' in path ' pathName]);
		end
	else
		% no explicit path given.  Try current directory

		%currentDirectoryPath = [pwd '/'];
		currentDirectoryPath = [pwd, filesep];
		pathName = currentDirectoryPath;
		fileName = fullFileName;

		%fid = fopen(fileName,'r');
		fid = fopen(fileName,'r',machform);
		if fid == -1
			% didn't find file in current directory,  Now look in the
			% standard place /Data/*
			firstLetter = fileName(1);
			pathName = ['/Data/' firstLetter '/'];
			%fid = fopen([pathName fileName],'r');
			fid = fopen([pathName fileName],'r',machform);
			if fid == -1
				pathName = ['/Users/Shared/Data/' firstLetter '/' fileName([2 3]) '/'];
				%fid = fopen([pathName fileName],'r');
				fid = fopen([pathName fileName],'r',machform);
				% didn't find file in data directory,  Now look in the
				% other standard data directory: /Users/Shared/Data
				if fid == -1
					error(['Could not open file ' fileName ' in current dirctory ' currentDirectoryPath ' or standard data directory']);
				end
			end
		end
	end
end

%%
function [fileInfo, events] = readLLBinaryHeader(fullFileName)
%
% Standard event definitions that were prepended to all experiment defined events.  The first field is the event name.
% The second field is the form of the eventType data stored in 0x3f00 of the first event word.  The types were:
% 0: no data, 1: integer data, 2: code data, and 3: parameter length data (e.g. for text strings).  The final field
% is the number of 16-bit parameters coming after the first event word. Most events end with a 16-bit event time
% referenced to the last evtime event.  The evtime event has a 32-bit time of day instead.

    standardEvents = {{'eof 0 0'}, {'evtime 0 0'}, {'zero 2 0'}, {'mark 1 0'}, ...
        {'tick 0 1'}, {'window 1 4'}, {'text 3 0'}, {'trial 1 0'}, {'switch 2 0'}, {'eot 2 0'}};
        
    byteOrder = 'b';
	[fid, fileName, pathName] = openLLDataFile(fullFileName, byteOrder);
	% construct fileInfo
	fileInfo.fileName = fileName;
	fileInfo.pathName = pathName;
	fileInfo.fid = fid;
	fileInfo.byteOrder = byteOrder;

	a = fread(fileInfo.fid, 7);  % 8 bytes of header
    if a(6) == 0
        fileInfo.formatVersion = str2double(char(a(3:5))');
    end
    if ~isfield(fileInfo, 'formatVersion') || fileInfo.formatVersion ~= 2
         error('readLLBinaryHeader: Unrecognized data file format (%d)', fileInfo.formatVersion);
    end
	fileInfo.bits = 32;                                     % format 2 was all 32-bit data
	fileInfo.numberOfDefinedEvents = size(standardEvents, 2);
    % load the standard events for format 2
    for i = 1:fileInfo.numberOfDefinedEvents
        fileInfo = extractEntry(fileInfo, i, standardEvents{i}{1});
    end
    a = fread(fileInfo.fid, 3);                             % past last byte of version, get text code and char count
    a = fread(fileInfo.fid, a(3) * 2 + 2, '*char*1');    	% text describing number of user defined events
    numUserEvents = str2double(a(1:find(a == ' ') - 1)');
    % load the user defined events for the data file
    for i = fileInfo.numberOfDefinedEvents + 1:fileInfo.numberOfDefinedEvents + numUserEvents
        a = fread(fileInfo.fid, 2);
        a = fread(fileInfo.fid, a(2) * 2 + 2, '*char*1');  	% text describing a user defined event
        fileInfo = extractEntry(fileInfo, i, a);
    end
    fileInfo.numberOfDefinedEvents = fileInfo.numberOfDefinedEvents + numUserEvents;
    a = fread(fileInfo.fid, 2);
    a = fread(fileInfo.fid, a(2) * 2 + 2, '*char*1');       % data file creation date
    fileInfo.date = a(1:find(a == 0) - 1)';                 % null terminated string
    a = fread(fileInfo.fid, 2);
    a = fread(fileInfo.fid, a(2) * 2 + 2, '*char*1');       % data file creation date
    fileInfo.time = a(1:find(a == 0) - 1)';
	fileInfo.startOfData = ftell(fileInfo.fid);
	fseek(fileInfo.fid, 0, 'eof');
	fileInfo.sizeOfFile = ftell(fileInfo.fid);

    % read events up to first trial
    events.fileName = fileInfo.fileName;
    events.pathName = fileInfo.pathName;
    events.format = fileInfo.formatVersion;
    events.date = fileInfo.date;
    events.time = fileInfo.time;
end