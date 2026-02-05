//
//  HumanAdaptation.m
//  HumanAdaptation
//
//  Created by John Maunsell on January 21, 2005.
//  Copyright 2005. All rights reserved.
//

#import "HA.h"
#import "HumanAdaptation.h"
#import "HASummaryController.h"
#import "HAChannelDataController.h"
#import "HAXTController.h"
#import "UtilityFunctions.h"

// Behavioral parameters

NSString *HARewardMSKey = @"HARewardMS";  // This is not used in this task

NSString *HASensitivityKey = @"HASensitivity";
NSString *HAAcquireMSKey = @"HAAcquireMS";
NSString *HABlockLimitKey = @"HABlockLimit";
NSString *HABreakPunishMSKey = @"HABreakPunishMS";
NSString *HADoSoundsKey = @"HADoSounds";
NSString *HAFixateKey = @"HAFixate";
NSString *HAFixateMSKey = @"HAFixateMS";
NSString *HAFixGraceMSKey = @"HAFixGraceMS";
NSString *HAFixSpotSizeDegKey = @"HAFixSpotSizeDeg";
NSString *HAFixWindowWidthDegKey = @"HAFixWindowWidthDeg";
NSString *HAIntertrialMSKey = @"HAIntertrialMS";
NSString *HALeverKey = @"HALever";
NSString *HATaskStatusKey = @"HATaskStatus";
NSString *HARespTimeMSKey = @"HARespTimeMS";
NSString *HATooFastMSKey = @"HATooFastMS";
NSString *HATriesKey = @"HATries";

// Stimulus Parameters

NSString *HAPostintervalMSKey= @"HAPostintervalMS";
NSString *HAPreintervalMSKey= @"HAPreintervalMS";
NSString *HAStimTypeKey = @"HAStimType";

// Electrical Stimulus Parameters

NSString *HACurrentsKey = @"HACurrents";
NSString *HACurrentFactorKey = @"HACurrentFactor";
NSString *HADAChannelKey = @"HADAChannel";
NSString *HAFrequencyHzKey = @"HAFrequencyHz";
NSString *HAGateBitKey = @"HAGateBit";
NSString *HADoGateKey = @"HADoGate";
NSString *HAPulseWidthUSKey = @"HAPulseWidthUS";
NSString *HAMarkerPulseBitKey = @"HAMarkerPulseBit";
NSString *HADoMarkerPulsesKey = @"HADoMarkerPulses";
NSString *HAMaxCurrentKey = @"HAMaxCurrent";
NSString *HAUAPerVKey = @"HAUAPerV";

// Target Timing Parameters

NSString *HAMinTargetMSKey= @"HAMinTargetMS";
NSString *HAMaxTargetMSKey= @"HAMaxTargetMS";
NSString *HAMeanTargetMSKey= @"HAMeanTargetMS";

// Stimulation Parameters

NSString *HATestImagesKey= @"HATestImages";
NSString *HAControlImagesKey= @"HAControlImages";
NSString *HAImageTargetsKey= @"HAImageTargets";
NSString *HAInvarStimsKey= @"HAInvarStims";
NSString *HAInvarTargetsKey= @"HAInvarTargets";
NSString *HAControlImagesLoadedKey= @"HAControlImagesLoaded";
NSString *HATestImagesLoadedKey= @"HATestImagesLoaded";
NSString *HAImageTargetsLoadedKey= @"HAImageTargetsLoaded";
NSString *HAInvarStimsLoadedKey= @"HAInvarStimsLoaded";
NSString *HAInvarTargetsLoadedKey= @"HAInvarTargetsLoaded";
NSString *HAAzimuthDegKey= @"HAAzimuthDeg";
NSString *HAAzimuthsKey= @"HAAzimuths";
NSString *HAMinAzimuthDegKey= @"HAMinAzimuthDeg";
NSString *HAMaxAzimuthDegKey= @"HAMaxAzimuthDeg";
NSString *HASizesKey= @"HASizes";
NSString *HAMinSizeDegKey= @"HAMinSizeDeg";
NSString *HAMaxSizeDegKey= @"HAMaxSizeDeg";
NSString *HASizeDegKey= @"HASizeDeg";
NSString *HAElevationDegKey= @"HAElevationDeg";
NSString *HADirectionDegKey= @"HADirectionDeg";
NSString *HAStimulationHzKey= @"HAStimulationHz";
NSString *HAStimulationDutyKey= @"HAStimulationDuty";
//NSString *HASizeIncrementKey= @"HASizeIncrement";
//NSString *HAAzimuthIncrementKey= @"HAAzimuthIncrement";

// Channel Descriptions
NSString *HAChannel1SelectedKey= @"HAChannel1Selected";
NSString *HAChannel2SelectedKey= @"HAChannel2Selected";
NSString *HAChannel3SelectedKey= @"HAChannel3Selected";
NSString *HAChannel4SelectedKey= @"HAChannel4Selected";
NSString *HAChannel5SelectedKey= @"HAChannel5Selected";
NSString *HAChannel6SelectedKey= @"HAChannel6Selected";
NSString *HAChannel7SelectedKey= @"HAChannel7Selected";
NSString *HAChannel8SelectedKey= @"HAChannel8Selected";

NSString *HAChannel1DescKey= @"HAChannel1Desc";
NSString *HAChannel2DescKey= @"HAChannel2Desc";
NSString *HAChannel3DescKey= @"HAChannel3Desc";
NSString *HAChannel4DescKey= @"HAChannel4Desc";
NSString *HAChannel5DescKey= @"HAChannel5Desc";
NSString *HAChannel6DescKey= @"HAChannel6Desc";
NSString *HAChannel7DescKey= @"HAChannel7Desc";
NSString *HAChannel8DescKey= @"HAChannel8Desc";
NSString *HAChannel9DescKey= @"HAChannel9Desc";
NSString *HAChannel10DescKey= @"HAChannel10Desc";
NSString *HAChannel11DescKey= @"HAChannel11Desc";
NSString *HAChannel12DescKey= @"HAChannel12Desc";
NSString *HAChannel13DescKey= @"HAChannel13Desc";
NSString *HAChannel14DescKey= @"HAChannel14Desc";
NSString *HAChannel15DescKey= @"HAChannel15Desc";
NSString *HAChannel16DescKey= @"HAChannel16Desc";
NSString *HAMessageNoteKey= @"HAMessageNote";

NSString *keyPaths[] = {@"values.HATries", @"values.HABlockLimit", @"values.HAResponseTimeMS", @"values.HAGapMS",
					@"values.HAIntervalMS", @"values.HAPreintervalMS", @"values.HAPostintervalMS",
					@"values.HASensitivity", @"values.HAStimType",
					@"values.HAMinTargetMS", @"values.HAMaxTargetMS", @"values.HAMeanTargetMS",
					@"values.HATestImages", @"values.HAControlImages", @"values.HAImageTargets",
					@"values.HAStimulationHz", @"values.HAStimulationDuty", 
					@"values.HAAzimuthDeg", @"values.HAElevationDeg", @"values.HASizeDeg", @"values.HADirectionDeg",
					@"values.HAAzimuths", @"values.HAMinAzimuthDeg", @"values.HAMaxAzimuthDeg",
					@"values.HASizes", @"values.HAMinSizeDeg", @"values.HAMaxSizeDeg", 
					@"values.HAChannel1Selected", @"values.HAChannel2Selected", @"values.HAChannel3Selected", @"values.HAChannel4Selected",
					@"values.HAChannel5Selected", @"values.HAChannel6Selected", @"values.HAChannel7Selected", @"values.HAChannel8Selected",
					@"values.HAChannel1Desc", @"values.HAChannel2Desc", @"values.HAChannel3Desc", @"values.HAChannel4Desc",
					@"values.HAChannel5Desc", @"values.HAChannel6Desc", @"values.HAChannel7Desc", @"values.HAChannel8Desc",
					@"values.HAChannel9Desc", @"values.HAChannel10Desc", @"values.HAChannel11Desc", @"values.HAChannel12Desc",
					@"values.HAChannel13Desc", @"values.HAChannel14Desc", @"values.HAChannel15Desc", @"values.HAChannel16Desc", @"values.HAMessageNote",
					nil};

LLScheduleController	*scheduler = nil;
HAStimuli				*stimuli = nil;
HADigitalOut			*digitalOut = nil;
NSSound					*sound200Hz100msSq = nil;
NSSound					*sound200Hz200msSq = nil;
NSSound					*sound200Hz300msSq = nil;
NSSound					*sound200Hz400msSq = nil;
NSSound					*sound200Hz500msSq = nil;
	
LLDataDef stimParamsDef[] = {
	{@"long",	@"levels", 1, offsetof(StimParams, levels)},
	{@"long",	@"testImages", 1, offsetof(StimParams, testImages)},
	{@"long",	@"controlImages", 1, offsetof(StimParams, controlImages)},
	{@"long",	@"targets", 1, offsetof(StimParams, targets)},
	{@"long",	@"azimuths", 1, offsetof(StimParams, azimuths)},
	{@"float",	@"minAzimuthDeg", 1, offsetof(StimParams, minAzimuthDeg)},
	{@"float",	@"maxAzimuthDeg", 1, offsetof(StimParams, maxAzimuthDeg)},
	{@"long",	@"elevations", 1, offsetof(StimParams, elevations)},
	{@"float",	@"minElevationDeg", 1, offsetof(StimParams, minElevationDeg)},
	{@"float",	@"maxElevationDeg", 1, offsetof(StimParams, maxElevationDeg)},
	{@"long",	@"sizes", 1, offsetof(StimParams, sizes)},
	{@"float",	@"minSizeDeg", 1, offsetof(StimParams, minSizeDeg)},
	{@"float",	@"maxSizeDeg", 1, offsetof(StimParams, maxSizeDeg)},
	{@"long",	@"directions", 1, offsetof(StimParams, directions)},
	{@"float",	@"minDirectionDeg", 1, offsetof(StimParams, minDirectionDeg)},
	{@"float",	@"maxDirectionDeg", 1, offsetof(StimParams, maxDirectionDeg)},
	{nil}};
		
/*LLDataDef imageParamsDef[] = {
	{@"float",	@"azimuthDeg", 1, offsetof(ImageParams, azimuthDeg)},
	{@"float",	@"elevationDeg", 1, offsetof(ImageParams, elevationDeg)},
	{@"float",	@"sizeDeg", 1, offsetof(ImageParams, sizeDeg)},
	{@"float",	@"directionDeg", 1, offsetof(ImageParams, directionDeg)},
	{nil}};
*/

LLDataDef trialDescDef[] = {
	{@"long",	@"stimulusType", 1, offsetof(TrialDesc, stimulusType)},
	{@"short",	@"targetCount", 1, offsetof(TrialDesc, targetCount)},
	{nil}};

LLDataDef stimulationDef[] = {
	{@"long",	@"startTime", 1, offsetof(Stimulation, startTime)},
	{@"short",	@"type", 1, offsetof(Stimulation, type)},
	{@"short",	@"imageIndex", 1, offsetof(Stimulation, imageIndex)},
	//{@"char",	@"imageName", sizeof(Str31), offsetof(Stimulation, imageName)},
	{@"short",	@"categoryIndex", 1, offsetof(Stimulation, categoryIndex)},
	{@"short",	@"aziIndex", 1, offsetof(Stimulation, aziIndex)},
	{@"short",	@"eleIndex", 1, offsetof(Stimulation, eleIndex)},
	{@"short",	@"sizeIndex", 1, offsetof(Stimulation, sizeIndex)},
	{@"short",	@"directionIndex", 1, offsetof(Stimulation, directionIndex)},
	{@"short",	@"scrambleIndex", 1, offsetof(Stimulation, scrambleIndex)},
	{@"float",	@"aziDeg", 1, offsetof(Stimulation, aziDeg)},
	{@"float",	@"eleDeg", 1, offsetof(Stimulation, eleDeg)},
	{@"float",	@"sizeDeg", 1, offsetof(Stimulation, sizeDeg)},
	{@"float",	@"directionDeg", 1, offsetof(Stimulation, directionDeg)},
	{@"long",	@"endTime", 1, offsetof(Stimulation, endTime)},
	{nil}};
		
DataAssignment channel1Assignment = {@"sampleChannel1",	@"Synthetic", 0, 2.0};
DataAssignment channel2Assignment = {@"sampleChannel2",	@"Synthetic", 1, 2.0};
DataAssignment channel3Assignment = {@"sampleChannel3",	@"Synthetic", 2, 2.0};
DataAssignment channel4Assignment = {@"sampleChannel4",	@"Synthetic", 3, 2.0};
DataAssignment channel5Assignment = {@"sampleChannel5",	@"Synthetic", 4, 2.0};
DataAssignment channel6Assignment = {@"sampleChannel6",	@"Synthetic", 5, 2.0};
DataAssignment channel7Assignment = {@"sampleChannel7",	@"Synthetic", 6, 2.0};
DataAssignment channel8Assignment = {@"sampleChannel8",	@"Synthetic", 7, 2.0};

DataAssignment channel9Assignment = {@"sampleChannel9",	@"Synthetic", 0, 2.0};
DataAssignment channel10Assignment = {@"sampleChannel10",	@"Synthetic", 1, 2.0};
DataAssignment channel11Assignment = {@"sampleChannel11",	@"Synthetic", 2, 2.0};
DataAssignment channel12Assignment = {@"sampleChannel12",	@"Synthetic", 3, 2.0};
DataAssignment channel13Assignment = {@"sampleChannel13",	@"Synthetic", 4, 2.0};
DataAssignment channel14Assignment = {@"sampleChannel14",	@"Synthetic", 5, 2.0};
DataAssignment channel15Assignment = {@"sampleChannel15",	@"Synthetic", 6, 2.0};
DataAssignment channel16Assignment = {@"sampleChannel16",	@"Synthetic", 7, 2.0};
DataAssignment leverDataAssignment = {@"leverData",	@"Synthetic", 0, 1};	
DataAssignment VBLDataAssignment = {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition HAEvents[] = {
	
// recorded at start of file
	{@"stimulusType",		sizeof(long),				{@"long"}},
	{@"imageStimParams",   sizeof(StimParams),			{@"struct", @"imageStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
//	{@"invarStimParams",	sizeof(StimParams),			{@"struct", @"invarStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
	{@"channelDesc1",		sizeof(char),				{@"string", @"channelDesc1", -1}},
	{@"channelDesc2",		sizeof(char),				{@"string", @"channelDesc2", -1}},
	{@"channelDesc3",		sizeof(char),				{@"string", @"channelDesc3", -1}},
	{@"channelDesc4",		sizeof(char),				{@"string", @"channelDesc4", -1}},
	{@"channelDesc5",		sizeof(char),				{@"string", @"channelDesc5", -1}},
	{@"channelDesc6",		sizeof(char),				{@"string", @"channelDesc6", -1}},
	{@"channelDesc7",		sizeof(char),				{@"string", @"channelDesc7", -1}},
	{@"channelDesc8",		sizeof(char),				{@"string", @"channelDesc8", -1}},
	{@"channelDesc9",		sizeof(char),				{@"string", @"channelDesc9", -1}},
	{@"channelDesc10",		sizeof(char),				{@"string", @"channelDesc10", -1}},
	{@"channelDesc11",		sizeof(char),				{@"string", @"channelDesc11", -1}},
	{@"channelDesc12",		sizeof(char),				{@"string", @"channelDesc12", -1}},
	{@"channelDesc13",		sizeof(char),				{@"string", @"channelDesc13", -1}},
	{@"channelDesc14",		sizeof(char),				{@"string", @"channelDesc14", -1}},
	{@"channelDesc15",		sizeof(char),				{@"string", @"channelDesc15", -1}},
	{@"channelDesc16",		sizeof(char),				{@"string", @"channelDesc16", -1}},
	{@"messageNote",		sizeof(char),				{@"string", @"messageNote", -1}},	
	{@"imageStimRateHz",	sizeof(float),				{@"float"}},
	{@"imageStimDuty",		sizeof(long),				{@"long"}},
	{@"sensitivity",		sizeof(float),				{@"float"}},
	{@"controlImageNames",	sizeof(char),				{@"string", @"controlImageNames", -1}},
	{@"testImageNames",		sizeof(char),				{@"string", @"testImageNames", -1}},
	{@"targetNames",		sizeof(char),				{@"string", @"targetNames", -1}},
	{@"categoryNames",		sizeof(char),				{@"string", @"categoryNames", -1}},

// timing parameters
	{@"minTargetMS",		sizeof(long),				{@"long"}},
	{@"maxTargetMS",		sizeof(long),				{@"long"}},
	{@"meanTargetMS",		sizeof(long),				{@"long"}},
	{@"preIntervalMS",		sizeof(long),				{@"long"}},
	//{@"postStimuliMS",		sizeof(long),				{@"long"}},
	{@"responseTimeMS",		sizeof(long),				{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),				{@"long"}},
	{@"tries",				sizeof(long),				{@"long"}},
	{@"blockLimit",			sizeof(long),				{@"long"}},
	{@"blockTrialsDone",	sizeof(long),				{@"long"}},
	{@"blocksDone",			sizeof(long),				{@"long"}},
	
// declared during each trial
	{@"stim",				sizeof(Stimulation),		{@"struct", @"stim", 1, 0, sizeof(Stimulation), stimulationDef}},
	{@"targetTime",			0,							{@"no data"}},
	{@"stimulusOnTime",		0,							{@"no data"}},
	{@"stimulusOffTime",	0,							{@"no data"}},
/*	
	{@"stimAziIndex",		sizeof(short),				{@"short"}},
	{@"stimSizeIndex",		sizeof(short),				{@"short"}},
	{@"validStimAziDeg",	sizeof(float),				{@"float"}},
	{@"validStimSizeDeg",	sizeof(float),				{@"float"}},
	{@"targetOn",			0,							{@"no data"}},
	{@"validImageIndex",	sizeof(short),				{@"short"}},
	{@"imageIndex",			sizeof(short),				{@"short"}},
	{@"validStimIndex",		sizeof(short),				{@"short"}},
	{@"imageStimOn",		0,							{@"no data"}},
*/
    
	// declared at start of each trial
	{@"trial",				sizeof(TrialDesc),			{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	
	// marking the course of each trial
	{@"preStimTime",		0,							{@"no data"}},
	{@"stimMS",				sizeof(long),				{@"long"}},
	{@"postTargetTime",		0,							{@"no data"}},
	{@"trialEndTime",		0,							{@"no data"}},
	{@"testStartTime",		0,							{@"no data"}},
	
	//{@"preStimuli",			0,							{@"no data"}},
	//{@"stimuliOn",			sizeof(long),				{@"long"}},
	//{@"postTarget",			0,							{@"no data"}},
	{@"sampleChannel1",		sizeof(short),				{@"short", @"sampleChannel1", -1, 0, sizeof(short)}},
	{@"sampleChannel2",		sizeof(short),				{@"short", @"sampleChannel2", -1, 0, sizeof(short)}},
	{@"sampleChannel3",		sizeof(short),				{@"short", @"sampleChannel3", -1, 0, sizeof(short)}},
	{@"sampleChannel4",		sizeof(short),				{@"short", @"sampleChannel4", -1, 0, sizeof(short)}},
	{@"sampleChannel5",		sizeof(short),				{@"short", @"sampleChannel5", -1, 0, sizeof(short)}},
	{@"sampleChannel6",		sizeof(short),				{@"short", @"sampleChannel6", -1, 0, sizeof(short)}},
	{@"sampleChannel7",		sizeof(short),				{@"short", @"sampleChannel7", -1, 0, sizeof(short)}},
	{@"sampleChannel8",		sizeof(short),				{@"short", @"sampleChannel8", -1, 0, sizeof(short)}},
	{@"sampleChannel9",		sizeof(short),				{@"short", @"sampleChannel9", -1, 0, sizeof(short)}},
	{@"sampleChannel10",	sizeof(short),				{@"short", @"sampleChannel10", -1, 0, sizeof(short)}},
	{@"sampleChannel11",	sizeof(short),				{@"short", @"sampleChannel11", -1, 0, sizeof(short)}},
	{@"sampleChannel12",	sizeof(short),				{@"short", @"sampleChannel12", -1, 0, sizeof(short)}},
	{@"sampleChannel13",	sizeof(short),				{@"short", @"sampleChannel13", -1, 0, sizeof(short)}},
	{@"sampleChannel14",	sizeof(short),				{@"short", @"sampleChannel14", -1, 0, sizeof(short)}},
	{@"sampleChannel15",	sizeof(short),				{@"short", @"sampleChannel15", -1, 0, sizeof(short)}},
	{@"sampleChannel16",	sizeof(short),				{@"short", @"sampleChannel16", -1, 0, sizeof(short)}},
	{@"taskMode",			sizeof(long),				{@"long"}},
	{@"reset",				sizeof(long),				{@"long"}},
};

LLTaskPlugIn	*task = nil;
long			stimType;
BOOL			brokeDuringStim;

@implementation HumanAdaptation

+ (int)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
	long longValue;
	NSMenu *mainMenu;
	
	if (active) {
		return;
	}

// Insert Actions and Settings menus into menu bar
	 
	mainMenu = [NSApp mainMenu];
	[mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	[mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	
// Erase the stimulus display

	[stimuli erase];
	//stimTrainDevice = [[LLITC18StimTrainDevice alloc] initWithDevice:1];
	
// Create on-line display windows

	[[controlPanel window] orderFront:self];
  
	behaviorController = [[HAChannelDataController alloc] init];
    [dataDoc addObserver:behaviorController];

    //eyeXYController = [[HAEyeXYController alloc] init];
    //[dataDoc addObserver:eyeXYController];

    summaryController = [[HASummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[HAXTController alloc] init];
    [dataDoc addObserver:xtController];
	
// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:HAEvents count:(sizeof(HAEvents) / sizeof(EventDefinition))];
	announceEvents();
	longValue = 0;
	[[task dataDoc] putEvent:@"reset" withData:&longValue];

// Set up the data collector to handle our data types

	[dataController assignSampleData:channel1Assignment];
	[dataController assignSampleData:channel2Assignment];
	[dataController assignSampleData:channel3Assignment];
	[dataController assignSampleData:channel4Assignment];
	[dataController assignSampleData:channel5Assignment];
	[dataController assignSampleData:channel6Assignment];
	[dataController assignSampleData:channel7Assignment];
	[dataController assignSampleData:channel8Assignment];
	[dataController assignSampleData:channel9Assignment];
	[dataController assignSampleData:channel10Assignment];
	[dataController assignSampleData:channel11Assignment];
	[dataController assignSampleData:channel12Assignment];
	[dataController assignSampleData:channel13Assignment];
	[dataController assignSampleData:channel14Assignment];
	[dataController assignSampleData:channel15Assignment];
	[dataController assignSampleData:channel16Assignment];
	[dataController assignTimestampData:leverDataAssignment];
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];
	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.025 target:self 
			selector:@selector(dataCollect:) userInfo:nil repeats:YES];
	[dataDoc addObserver:stateSystem];
    [stateSystem startWithCheckIntervalMS:5];				// Start the experiment state system
	
	active = YES;
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
	if (actionsMenuItem == nil) {
		actionsMenuItem = [[NSMenuItem alloc] init]; 
		[actionsMenu setTitle:@"Actions"];
		[actionsMenuItem setSubmenu:actionsMenu];
		[actionsMenuItem setEnabled:YES];
	}
	if (settingsMenuItem == nil) {
		settingsMenuItem = [[NSMenuItem alloc] init]; 
		[settingsMenu setTitle:@"Settings"];
		[settingsMenuItem setSubmenu:settingsMenu];
		[settingsMenuItem setEnabled:YES];
	}
}

- (void)dataCollect:(NSTimer *)timer;
{
	NSData *data;
	
	if ((data = [dataController dataOfType:@"sampleChannel1"]) != nil) {
		[dataDoc putEvent:@"sampleChannel1" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel2"]) != nil) {
		[dataDoc putEvent:@"sampleChannel2" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel3"]) != nil) {
		[dataDoc putEvent:@"sampleChannel3" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel4"]) != nil) {
		[dataDoc putEvent:@"sampleChannel4" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel5"]) != nil) {
		[dataDoc putEvent:@"sampleChannel5" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel6"]) != nil) {
		[dataDoc putEvent:@"sampleChannel6" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel7"]) != nil) {
		[dataDoc putEvent:@"sampleChannel7" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel8"]) != nil) {
		[dataDoc putEvent:@"sampleChannel8" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel9"]) != nil) {
		[dataDoc putEvent:@"sampleChannel9" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel10"]) != nil) {
		[dataDoc putEvent:@"sampleChannel10" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel11"]) != nil) {
		[dataDoc putEvent:@"sampleChannel11" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel12"]) != nil) {
		[dataDoc putEvent:@"sampleChannel12" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel13"]) != nil) {
		[dataDoc putEvent:@"sampleChannel13" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel14"]) != nil) {
		[dataDoc putEvent:@"sampleChannel14" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel15"]) != nil) {
		[dataDoc putEvent:@"sampleChannel15" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"sampleChannel16"]) != nil) {
		[dataDoc putEvent:@"sampleChannel16" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
}
	
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
	if (!active) {
		return;
	}
    [dataController setDataEnabled:[NSNumber numberWithBool:NO]];
    [stateSystem stop];
	[collectorTimer invalidate];
    [dataDoc removeObserver:stateSystem];
    [dataDoc removeObserver:behaviorController];
    [dataDoc removeObserver:summaryController];
    [dataDoc removeObserver:xtController];
	[dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

    [behaviorController close];
    [behaviorController release];
    [summaryController close];
    [summaryController release];
    [xtController close];
    [xtController release];
	[[controlPanel window] close];
	
	active = NO;
}

- (void)dealloc;
{
	long index;
 
	while ([stateSystem running]) {};		// wait for state system to stop, then release it
	
	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
	}
	[[NSNotificationCenter defaultCenter] removeObserver:self]; 

    [[task dataDoc] removeObserver:stateSystem];
    [stateSystem release];
	
	[actionsMenuItem release];
	[settingsMenuItem release];
	[scheduler release];
	[stimuli release];
	[digitalOut release];
	[controlPanel release];
	[taskStatus dealloc];

	[sound200Hz100msSq release];
	[sound200Hz200msSq release];
	[sound200Hz300msSq release];
	[sound200Hz400msSq release];
	[sound200Hz500msSq release];

	[super dealloc];
}

- (void)doControls:(NSNotification *)notification;
{
	if ([[notification name] isEqualToString:LLTaskModeButtonKey]) {
		[self doRunStop:self];
	}
	else if ([[notification name] isEqualToString:LLJuiceButtonKey]) {
		[self doJuice:self];
	}
	if ([[notification name] isEqualToString:LLResetButtonKey]) {
		[self doReset:self];
	}
}

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [[task defaults] integerForKey:HARewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:HADoSoundsKey]) {
		juiceSound = [NSSound soundNamed:@"Correct"];
		if ([juiceSound isPlaying]) {   // won't play again if it's still playing
			[juiceSound stop];
		}
		[juiceSound play];			// play juice sound
	}
}

- (void)doJuiceOff;
{
	[[task dataController] digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doControlImagesReset:(id)sender;
{
    [stimuli requestControlImagesReset];
}

- (IBAction)doTargetImagesReset:(id)sender;
{
    [stimuli requestTargetImagesReset];
}

- (IBAction)doTestImagesReset:(id)sender;
{
    [stimuli requestTestImagesReset];
}

- (IBAction)doReset:(id)sender;
{
    requestReset();
}

- (IBAction)doRFMap:(id)sender;
{
	[host performSelector:@selector(switchToTaskWithName:) withObject:@"RFMap"];
}

- (IBAction)doRunStop:(id)sender;
{
	long newMode;
	
    switch ([taskStatus mode]) {
    case kTaskIdle:
		newMode = kTaskRunning;
        break;
    case kTaskRunning:
		newMode = kTaskStopping;
        break;
    case kTaskStopping:
    default:
		newMode = kTaskIdle;
        break;
    }
	[self setMode:newMode];
}

- (IBAction)doLoadControl:(id)sender;
{
	[stimuli getControlImages];
}

- (IBAction)doLoadTest:(id)sender;
{
	[stimuli getTestImages];
}

- (IBAction)doLoadTarget:(id)sender;
{
	[stimuli getImageTarget];
}

- (IBAction)doGrayscaleImages:(id)sender;
{
	[stimuli getGrayscaledImages];
}

- (IBAction)doScrambleImages:(id)sender;
{
	[stimuli getScrambledImages];
}

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
	BOOL handled = NO;
	
	if ([theEvent type] == NSKeyDown) {
		switch ([theEvent keyCode]) {
		case 123:						// cmd + left arrow
			[stimuli setLeftButtonDown];
			NSLog(@"left buttong down");
			handled = YES;
			break;
		case 124:						// cmd + right arrow
			[stimuli setRightButtonDown];
			handled = YES;
			break;
		default:
			break;
		}
	}
	return handled;
}

- (BOOL)handlesEvents;
{
	return YES;										// declare that we want OS events
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
	NSBundle *ourBundle;
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	ourBundle = [NSBundle bundleForClass:[self class]];
	userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]] 
						pathForResource:@"UserDefaults" ofType:@"plist"];
	userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
	[[task defaults] registerDefaults:userDefaultsValuesDict];
		
	sound200Hz100msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz100msSq" ofType:@"aiff"] 
			byReference:YES];
	sound200Hz200msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz200msSq" ofType:@"aiff"] 
			byReference:YES];
	sound200Hz300msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz300msSq" ofType:@"aiff"] 
			byReference:YES];
	sound200Hz400msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz400msSq" ofType:@"aiff"] 
			byReference:YES];
	sound200Hz500msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz500msSq" ofType:@"aiff"] 
			byReference:YES];

	[NSValueTransformer 
			setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
			forName:@"FactorToOctaveStepTransformer"];

// Set up to respond to changes to the values

	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:keyPaths[index]
				options:NSKeyValueObservingOptionNew context:nil];
	}
		
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[HAStimuli alloc] init];
	digitalOut = [[HADigitalOut alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"HumanAdaptation" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[HAStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"HAControlPanel"];
	[[controlPanel window] setFrameUsingName:@"HAControlPanel"];
	[[controlPanel window] setTitle:@"HumanAdaptationulate"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"HumanAdaptation";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   THis means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	static BOOL tested = NO;
	NSString *key, *channelName;
	id newValue;
	long longValue;
	float fValue;
	//ImageParams *pImageParams;
	char *idString;
	 
	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:HATriesKey]) {
		longValue = [defaults integerForKey:HATriesKey];
		[dataDoc putEvent:@"tries" withData:&longValue];
	}
	else if ([key isEqualTo:HABlockLimitKey]) {
		longValue = [defaults integerForKey:HABlockLimitKey];
		[dataDoc putEvent:@"blockLimit" withData:&longValue];
	}
	else if ([key isEqualTo:HARespTimeMSKey]) {
		longValue = [defaults integerForKey:HARespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:HAPreintervalMSKey]) {
		longValue = [defaults integerForKey:HAPreintervalMSKey];
		[dataDoc putEvent:@"preIntervalMS" withData:&longValue];
		requestReset();
	}
	/*else if ([key isEqualTo:HAPostintervalMSKey]) {
		longValue = [defaults integerForKey:HAPostintervalMSKey];
		[dataDoc putEvent:@"postStimuliMS" withData:&longValue];
		requestReset();
	}*/
	else if ([key isEqualTo:HAStimTypeKey]) {
		longValue = [defaults integerForKey:HAStimTypeKey];
		[dataDoc putEvent:@"stimulusType" withData:&longValue];
		requestReset();
	}
	
	// To add the new events
	
	else if ([key isEqualTo:HATestImagesKey] || 
				[key isEqualTo:HAImageTargetsKey]) {
		[dataDoc putEvent:@"imageStimParams" withData:getStimParams()];
		requestReset();
	}
	else if ([key isEqualTo:HASensitivityKey]) {
		fValue = [defaults floatForKey:HASensitivityKey];
		[dataDoc putEvent:@"sensitivity" withData:&fValue];
		requestReset();
	}
	else if ([key isEqualTo:HAStimulationHzKey]) {
		fValue = [defaults floatForKey:HAStimulationHzKey];
		[dataDoc putEvent:@"imageStimRateHz" withData:&fValue];
		requestReset();
	}
	else if ([key isEqualTo:HAStimulationDutyKey]) {
		longValue = [defaults integerForKey:HAStimulationDutyKey];
		[dataDoc putEvent:@"imageStimDuty" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:HAMinTargetMSKey]) {
		longValue = [defaults integerForKey:HAMinTargetMSKey];
		[dataDoc putEvent:@"minTargetMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:HAMaxTargetMSKey]) {
		longValue = [defaults integerForKey:HAMaxTargetMSKey];
		[dataDoc putEvent:@"maxTargetMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:HAMeanTargetMSKey]) {
		longValue = [defaults integerForKey:HAMeanTargetMSKey];
		[dataDoc putEvent:@"meanTargetMS" withData:&longValue];
		requestReset();
	}
	/*else if ([key isEqualTo:HAAzimuthDegKey] ||
				[key isEqualTo:HAElevationDegKey] ||
				[key isEqualTo:HASizeDegKey] ||
				[key isEqualTo:HADirectionDegKey]) {
		pImageParams = getImageParams();
		[dataDoc putEvent:@"image" withData:pImageParams];
		requestReset();
	}*/
	else if ([key isEqualTo:HAChannel1SelectedKey] || 
				[key isEqualTo:HAChannel1DescKey]) {
		//[dataDoc putEvent:@"channelDesc1" withData:getChannel1Desc()];
		channelName = [[task defaults] stringForKey:HAChannel1DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc1" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel2SelectedKey] || 
				[key isEqualTo:HAChannel2DescKey]) {
		//[dataDoc putEvent:@"channelDesc2" withData:getChannel2Desc()];
		channelName = [[task defaults] stringForKey:HAChannel2DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc2" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel3SelectedKey] || 
				[key isEqualTo:HAChannel3DescKey]) {
		//[dataDoc putEvent:@"channelDesc3" withData:getChannel3Desc()];
		channelName = [[task defaults] stringForKey:HAChannel3DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc3" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel4SelectedKey] || 
				[key isEqualTo:HAChannel4DescKey]) {
		//[dataDoc putEvent:@"channelDesc4" withData:getChannel4Desc()];
		channelName = [[task defaults] stringForKey:HAChannel4DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc4" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel5SelectedKey] || 
				[key isEqualTo:HAChannel5DescKey]) {
		//[dataDoc putEvent:@"channelDesc5" withData:getChannel5Desc()];
		channelName = [[task defaults] stringForKey:HAChannel5DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc5" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel6SelectedKey] || 
				[key isEqualTo:HAChannel6DescKey]) {
		//[dataDoc putEvent:@"channelDesc6" withData:getChannel6Desc()];
		channelName = [[task defaults] stringForKey:HAChannel6DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc6" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel7SelectedKey] || 
				[key isEqualTo:HAChannel7DescKey]) {
		//[dataDoc putEvent:@"channelDesc7" withData:getChannel7Desc()];
		channelName = [[task defaults] stringForKey:HAChannel7DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc7" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel8SelectedKey] || 
				[key isEqualTo:HAChannel8DescKey]) {
		//[dataDoc putEvent:@"channelDesc8" withData:getChannel8Desc()];
		channelName = [[task defaults] stringForKey:HAChannel8DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc8" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel9DescKey]) {
		channelName = [[task defaults] stringForKey:HAChannel9DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc9" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel10DescKey]) {
		channelName = [[task defaults] stringForKey:HAChannel10DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc10" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel11DescKey]) {
		channelName = [[task defaults] stringForKey:HAChannel11DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc11" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel12DescKey]) {
		channelName = [[task defaults] stringForKey:HAChannel12DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc12" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel13DescKey]) {
		channelName = [[task defaults] stringForKey:HAChannel13DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc13" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel14DescKey]) {
		channelName = [[task defaults] stringForKey:HAChannel14DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc14" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel15DescKey]) {
		channelName = [[task defaults] stringForKey:HAChannel15DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc15" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAChannel16DescKey]) {
		channelName = [[task defaults] stringForKey:HAChannel16DescKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"channelDesc16" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
	else if ([key isEqualTo:HAMessageNoteKey]) {
		channelName = [[task defaults] stringForKey:HAMessageNoteKey];
		idString = (char *)[channelName cString];
		[dataDoc putEvent:@"messageNote" withData:idString lengthBytes:strlen(idString)];
		//requestReset();
	}
}

- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 1280;
	displayMode.heightPix = 1024;
	displayMode.pixelBits = 32;
	displayMode.frameRateHz = 60;
	return displayMode;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:HATaskStatusKey];
	[controlPanel setTaskMode:[taskStatus mode]];
	[dataDoc putEvent:@"taskMode" withData:&newMode];
	switch ([taskStatus mode]) {
	case kTaskRunning:
	case kTaskStopping:
		[runStopMenuItem setKeyEquivalent:@"."];
		break;
	case kTaskIdle:
		[runStopMenuItem setKeyEquivalent:@"r"];
		break;
	default:
		break;
	}
}
// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
	if ([taskStatus dataFileOpen] != state) {
		[taskStatus setDataFileOpen:state];
		[defaults setInteger:[taskStatus status] forKey:HATaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			announceEvents();
			[controlPanel displayFileName:[[[dataDoc filePath] lastPathComponent] 
												stringByDeletingPathExtension]];
			[controlPanel setResetButtonEnabled:NO];
		}
		else {
			[controlPanel displayFileName:@""];
			[controlPanel setResetButtonEnabled:YES];
		}
	}
}

- (HAStimuli *)stimuli;
{
	return stimuli;
}

/*- (NSNumber *)pluginVersion; 
{
	return [NSNumber numberWithLong:kLLPluginVersion];
}*/

@end
