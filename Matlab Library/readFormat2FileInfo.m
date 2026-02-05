function events = readLLFile2(option, arg, figNum1, figNum2)
%
% Read a Lablib data file that was created under Format 2 and translate it into Matlab format
%
%   events = readLLFile(option, arg, figNum1, figNum2)
%
%   Read a Lablib data file using event definitions.
%
%   option = 'h' opens file arg with PPC byte ordering and returns events up to first trial
%   option = 'i' opens file arg with Intel byte ordering and returns events up to first trial
%   option = 't' returns events for trial arg of previously opened file
%   option = 'c' closes the data file (if open)
%
%   figuNum1 and figNum2 are optional figure numbers for displaying
%   detailed event data.  If a trial has a lot of events, these windows may
%   take several seconds to be displayed.
%
%   If an explicit path is part of the file name (i.e,
%   /Data/test/lablibFile.dat), then the program only searches the explicit
%   directory for the file.  If no explicit path is provided, then
%   the program searches the current directory and then the standard location
%   for Lablib data files in /Data/* where * is the first letter of the file name.
%
%   The first time a Lablib data file is opened, the program will take a long time to
%   count and process all the events.  The event information is then stored
%   in an intermediate file fileName_fileInfo.mat.  Subsequent Lablib data file opens
%   will then be much faster.  Use the 'H' option to force a fresh load and
%   bypass the intermediate file (see below).
%
%   At this time, however, trial reads are relatively slow (a few seconds
%   each).
%
%
%   EXAMPLES
%
%
%   header = readLLFile('h', 'nwaab01.dat', 1, 2);
%
%   Open data file nwaab01.dat and return events before the  trial into header.  This
%   also displays the detailed event information and header events in
%   figures 1 and 2.
%
%
%   trial = readLLFile('t', 10, 2);
%
%   Read trial 10 and returns events into trial.  Also displays all
%   of trial 10 events and data in figure 2.
%
%
%   Read trial 55 with no event data displayed.
%
%   trial = readLLFile('t', 55);
%
%
%
%   OTHER OPTIONS
%
%   For debugging, the following options are useful
%
%   option = 'H' same as 'h' but forces the creation of new fileName_fileInfo.mat
%   option = 'f' return the fileInfo structure for debugging
%
%
%
%   ISSUES
%
%   With the new intel based macs, there could be potential problems with byte ordering.
%   This script can handle either PPC or intel byte ordering, but this
%   does not currently automatically check which platform is
%   present in the data file.
%
%   8 aug 06   epc
%
%   17 aug 06  epc
%
%   11 April 07 epc Added ability to read arbitrary arrays of structures, added byte order to options,
%   now produces more detailed header and event windows with all the data
%   displayed.
%
%   6 may 07   epc  Fixed a minor bug involving arrays.  Added a wait bar
%   when displaying the events in a trial.

	persistent fileInfo
    
	if nargin == 2
		figNum1 = 0;
		figNum2 = 0;
	elseif nargin == 3
		figNum2 = 0;
    end
	switch option
		case {'h','H', 'i', 'I'}
			if ~isempty(fileInfo)
				% close existing data file
				fclose(fileInfo.fid);
				fileInfo = [];
            end
			% open file
			fileName = arg;
			if option == 'h'
				forceReadFileFlag = 0;
				byteOrder = 'b';
			elseif option == 'H'
				forceReadFileFlag = 1;
				byteOrder = 'b';
			elseif option == 'i'
				forceReadFileFlag = 0;
				byteOrder = 'l';
			elseif option == 'I'
				forceReadFileFlag = 1;
				byteOrder = 'l';
			end
			
			% read header and event definitions
			fileInfo = readLLBinaryHeader(fileName, figNum1, forceReadFileFlag, byteOrder);

			% read events up to first trial
			[events, unbundledEvents] = readEventsInRange(fileInfo, 1, fileInfo.trialEventBounds(1,1)-1);
			events.fileName = fileInfo.fileName;
			events.pathName = fileInfo.pathName;
			events.format = fileInfo.formatVersion;
			events.date = fileInfo.date;
			events.time = fileInfo.time;
			events.numberOfTrials = fileInfo.trialCount;

			if figNum2 > 0
				displayEvents(unbundledEvents, events, fileInfo, 1, 'h', figNum2);
			end

		case 't'

			if isempty(fileInfo)
				% no file is open
				error('no LL data file is currently open');
			end

			trialNumber = arg;

			if isempty(trialNumber < 1 || trialNumber > fileInfo.trialCount)
				error('bad trial number');
			end

			% read events for trial
			[events, unbundledEvents] = readEventsInRange(fileInfo, fileInfo.trialEventBounds(trialNumber,1), fileInfo.trialEventBounds(trialNumber,2));
			events.fileName = fileInfo.fileName;
			events.date = fileInfo.date;
			events.time = fileInfo.time;
			events.trialNumber = trialNumber;

			if figNum1 > 0
				displayEvents(unbundledEvents, events, fileInfo, fileInfo.trialEventBounds(trialNumber,1), 't', figNum1);
			end

		case 'c'

			if ~isempty(fileInfo)
				% close existing data file
				fclose(fileInfo.fid);
				fileInfo = [];
			end
			events = [];

		case 'f'

			if ~isempty(fileInfo)
				% close existing data file
				fclose(fileInfo.fid);
				fileInfo = [];
			end

			% open file
			fileName = arg;
			events = readLLBinaryHeader(fileName, figNum1);

		otherwise

			error('bad input option');

	end
end

%%
function fileInfo = readLLBinaryHeader(fileInfo)

    standardEvents = {{'spike 0 0'}, {'sample 0 0'}, {'eof 0 0'}, {'evtime 0 0'}, {'zero 0 0'}, {'mark 0 0'}, ...
        {'tick 1 1'}, {'window 1 4'}, {'text 0 0'}, {'trial 0 0'}, {'switch 0 0'}, {'eot 0 0'}};
        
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
    
%     % Format 2 didn't include data definitions in the data file. To make the data reading consistent with later formats,
%     % we formulate data definitions for Format 2.
%     for i = 1:size(fileInfo.eventDefs, 2)
%         dataDef = [];
%         dataDef.dataName = fileInfo.eventDefs(i).name;
%         dataDef.typeName = 'long';
%         dataDef.elementBytes = 2;   	% all data are two bytes long in Format 2
%         dataDef.elements = fileInfo.eventDefs(i).nParams;
%         dataDef.offsetBytes = 0;   	% offsetBytes and tags are used only with structs (none in Format 2)
%         dataDef.tags = 0;
%         fileInfo.eventDefs(i).dataBytes = fileInfo.eventDefs(i).nParams * dataDef.elementBytes;
%         fileInfo.eventDefs(i).dataDef = dataDef;
%     end
end

%%
function fileInfo = extractEntry(fileInfo, index, entryText)
        textFields = textscan(entryText, '%s%d%d');
        fileInfo.eventDefs(index).name = textFields{1}{1};
        fileInfo.eventDefs(index).number = index;
        fileInfo.eventDefs(index).dataType = textFields{2};
        fileInfo.eventDefs(index).nParams = textFields{3};
end


%{
typedef struct EventDataDef {
    char               *typeName;      // name of the type of data (long, short...)
    char               *dataName;      // name of the data entry
    long                elements;       // number of elements (for arrays)
    unsigned long       offsetBytes;    // bytes from the start of data
    unsigned long       elementBytes;   // number of bytes in an element
    struct EventDataDef *contents;      // additional contents (for structs)
    unsigned long       tags;           // number of tags (in a structure only)
} EventDataDef;

	{"fileEnd",			    0,						{"no data"}},
	{"trialStart",			sizeof(long),			{"long"}},
	{"trialEnd",			sizeof(long),			{"long"}},
	{"trialCertify",		sizeof(long),			{"long"}},
	{"spikeZero",			sizeof(long),			{"long"}},
	{"sampleZero",			sizeof(long),			{"long"}},
	{"spike",				sizeof(TimestampData),	{"struct", "spike", 1, 0, sizeof(TimestampData), timestampDef}},
	{"spike0",				sizeof(long),			{"long"}},

#define E_UNIT		0x8000					/* 15 bit time (one word)				*/
#define E_SAMPLE	0						/* 2 bit channel 12 bit data (one word	*/
#define E_EOF		1						/* end of file			1 word time		*/
#define E_EVTIME	2						/* event-time restart 	2 word daytime	*/
#define E_ZERO		3						/* 8 bit data code,		1 word time		*/
#define E_MARK		4						/* 8 bit data code, 	1 word time		*/
#define E_TICK		5						/* 			1 word,		1 word time		*/
#define E_WINDOW	6						/* datacode, 4 words,	1 word time		*/
#define E_TEXT		7						/* datacode, n words,	1 word time		*/
#define E_TRIAL		8						/* datacode, 			1 word time		*/
#define E_SWITCH	9						/* datacode,			1 word time		*/
#define E_EOT		10						/* datacode, 			1 word time		*/
%}