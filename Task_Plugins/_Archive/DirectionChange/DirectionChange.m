//
//  DirectionChange.m
//  DirectionChange
//
//  Copyright 2006. All rights reserved.
//

#import "DC.h"
#import "DirectionChange.h"
#import "DCSummaryController.h"
#import "DCBehaviorController.h"
#import "DCSpikeController.h"
#import "DCXTController.h"
#import "UtilityFunctions.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *DCAcquireMSKey = @"DCAcquireMS";
NSString *DCBlockLimitKey = @"DCBlockLimit";
NSString *DCBreakPunishMSKey = @"DCBreakPunishMS";
NSString *DCChangeScaleKey = @"DCChangeScale";
NSString *DCCatchTrialPCKey = @"DCCatchTrialPC";
NSString *DCCatchTrialMaxPCKey = @"DCCatchTrialMaxPC";
NSString *DCCueMSKey = @"DCCueMS";
NSString *DCDoSoundsKey = @"DCDoSounds";
NSString *DCFixateKey = @"DCFixate";
NSString *DCFixateMSKey = @"DCFixateMS";
NSString *DCFixGraceMSKey = @"DCFixGraceMS";
NSString *DCFixJitterPCKey = @"DCFixJitterPC";
NSString *DCFixWindowWidthDegKey = @"DCFixWindowWidthDeg";
NSString *DCIntertrialMSKey = @"DCIntertrialMS";
NSString *DCMinTargetMSKey = @"DCMinTargetMS";
NSString *DCMaxTargetMSKey = @"DCMaxTargetMS";
NSString *DCMeanTargetMSKey = @"DCMeanTargetMS";
NSString *DCNontargetContrastPCKey = @"DCNontargetContrastPC";
NSString *DCRespSpotSizeDegKey = @"DCRespSpotSizeDeg";
NSString *DCRespTimeMSKey = @"DCRespTimeMS";
NSString *DCRespWindowWidthDegKey = @"DCRespWindowWidthDeg";
NSString *DCRewardMSKey = @"DCRewardMS";
NSString *DCMinRewardMSKey = @"DCMinRewardMS";
NSString *DCRewardScheduleKey = @"DCRewardSchedule";
NSString *DCSaccadeTimeMSKey = @"DCSaccadeTimeMS";
NSString *DCStimRepsPerBlockKey = @"DCStimRepsPerBlock";
NSString *DCStimDistributionKey = @"DCStimDistribution";
NSString *DCStimulusSpeedHzKey = @"DCStimulusSpeedHz";
NSString *DCTaskStatusKey = @"DCTaskStatus";
NSString *DCTooFastMSKey = @"DCTooFastMS";

// Stimulus Parameters

NSString *DCInterstimJitterPCKey = @"DCInterstimJitterPC";
NSString *DCInterstimMSKey = @"DCInterstimMS";
NSString *DCStimDurationMSKey = @"DCStimDurationMS";
NSString *DCStimJitterPCKey = @"DCStimJitterPC";
NSString *DCStimLeadMSKey = @"DCStimLeadMS";
NSString *DCDirectionChangesKey = @"DCDirectionChanges";
NSString *DCMaxDirChangeDegKey = @"DCMaxDirChangeDeg";
NSString *DCMinDirChangeDegKey = @"DCMinDirChangeDeg";
NSString *DCThresholdGuessDegKey = @"DCThresholdGuessDeg";
NSString *DCChangeRemainKey = @"DCChangeRemain";
NSString *DCChangeArrayKey = @"DCChangeArray";

// Visual Stimulus Parameters 

NSString *DCEccentricityDegKey = @"DCEccentricityDeg";
NSString *DCPolarAngleDegKey = @"DCPolarAngleDeg";
NSString *DCDirectionDegKey = @"DCDirectionDeg";
NSString *DCContrastPCKey = @"DCContrastPC";
NSString *DCNumSurStimKey = @"DCNumSurStim";
NSString *DCSurroundRadiusDegKey = @"DCSurroundRadiusDeg";
NSString *DCSurroundContrastPCKey = @"DCSurroundContrastPC";
NSString *DCSpatialPhaseDegKey = @"DCSpatialPhaseDeg";
NSString *DCTemporalFreqHzKey = @"DCTemporalFreqHz";

// Parameters related to scaling Gabor
NSString *DCGaborScaleKey = @"DCGaborScale";
NSString *DCGaborScalingKKey = @"DCGaborScalingK";
NSString *DCGaborScalingXKey = @"DCGaborScalingX";
NSString *DCGaborScalingCKey = @"DCGaborScalingC";
NSString *DCSurDistFactorKey = @"DCSurDistFactor";

NSString *DCGaborSigmaDegKey = @"DCGaborSigmaDeg";
NSString *DCGaborSpatialFreqCPDKey = @"DCGaborSpatialFreqCPD";

// Keys for change array

NSString *DCChangeKey = @"change";
NSString *DCRepetitionsKey = @"repetitions";

NSString *keyPaths[] = {@"values.DCBlockLimit", @"values.DCRespTimeMS", 
					@"values.DCStimDurationMS", @"values.DCInterstimMS", @"values.DCDirectionChanges", 
					@"values.DCMinDirChangeDeg", @"values.DCMaxDirChangeDeg", @"values.DCStimRepsPerBlock",
					@"values.DCMinTargetMS", @"values.DCMaxTargetMS", @"values.DCChangeArray",
					@"values.DCChangeScale", @"values.DCMeanTargetMS", @"values.DCFixateMS",
					@"values.DCEccentricityDeg", @"values.DCGaborSigmaDeg", @"values.DCGaborSpatialFreqCPD",
					@"values.DCSurroundRadiusDeg", @"values.DCGaborScale", @"values.DCThresholdGuessDeg",
					nil};

LLScheduleController	*scheduler = nil;
DCStimuli				*stimuli = nil;

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;

LLDataDef blockStatusDef[] = {
	{@"long",	@"changes", 1, offsetof(BlockStatus, changes)},
	{@"float",	@"directionChangeDeg", kMaxDirChanges, offsetof(BlockStatus, directionChangeDeg)},
	{@"float",	@"repetitions", kMaxDirChanges, offsetof(BlockStatus, repetitions)},
	{@"long",	@"repetitionsDone", kMaxDirChanges, offsetof(BlockStatus, repetitionsDone)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{nil}};

LLDataDef stimDescDef[] = {
	{@"long",	@"index", 1, offsetof(StimDesc, index)},
	{@"long",	@"stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
	{@"long",	@"stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
	{@"short",	@"center", 1, offsetof(StimDesc, center)},
	{@"short",	@"surround", 1, offsetof(StimDesc, surround)},
	{@"float",	@"contrastPC", 1, offsetof(StimDesc, contrastPC)},
	{@"float",	@"speedDPS", 1, offsetof(StimDesc, speedDPS)},
	{@"float",	@"directionDeg", 1, offsetof(StimDesc, directionDeg)},
	{@"float",	@"directionChangeDeg", 1, offsetof(StimDesc, directionChangeDeg)},
	{@"short",	@"nSurround", 1, offsetof(StimDesc, nSurround)},
	{@"float",	@"surDistanceDeg", 1, offsetof(StimDesc, surDistanceDeg)},
	{@"float",	@"surDirectionDeg", 1, offsetof(StimDesc, surDirectionDeg)},
	{@"float",	@"surContrastPC", 1, offsetof(StimDesc, surContrastPC)},
	{nil}};

LLDataDef trialDescDef[] = {
	{@"boolean",@"catchTrial", 1, offsetof(TrialDesc, catchTrial)},
//	{@"long",	@"attendLoc", 1, offsetof(TrialDesc, attendLoc)},
	{@"long",	@"numStim", 1, offsetof(TrialDesc, numStim)},
	{@"long",	@"targetIndex", 1, offsetof(TrialDesc, targetIndex)},
	{@"long",	@"targetOnTimeMS", 1, offsetof(TrialDesc, targetOnTimeMS)},
	{@"long",	@"targetDirChangeIndex", 1, offsetof(TrialDesc, targetDirChangeIndex)},
	{@"float",	@"stimulusSpeed", 1, offsetof(TrialDesc, stimulusSpeed)},
	{@"float",	@"directionDeg", 1, offsetof(TrialDesc, directionDeg)},
	{@"float",	@"directionChangeDeg", 1, offsetof(TrialDesc, directionChangeDeg)},
	{@"float",	@"contrastPC", 1, offsetof(TrialDesc, contrastPC)},
	{@"float",	@"targetDirectionDeg", 1, offsetof(TrialDesc, targetDirectionDeg)},
	{@"short",	@"nSurround", 1, offsetof(TrialDesc, nSurround)},
	{@"float",	@"surDistanceDeg", 1, offsetof(TrialDesc, surDistanceDeg)},
	{@"float",	@"surContrastPC", 1, offsetof(TrialDesc, surContrastPC)},
	{nil}};

LLDataDef behaviorSettingDef[] = {
	{@"long",	@"blocks", 1, offsetof(BehaviorSetting, blocks)},
	{@"long",	@"intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
	{@"long",	@"acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
	{@"long",	@"fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
	{@"long",	@"fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
	{@"long",	@"fixateJitterPC", 1, offsetof(BehaviorSetting, fixateJitterPC)},
	{@"long",	@"responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
	{@"long",	@"tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
	{@"long",	@"minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
	{@"long",	@"breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
	{@"long",	@"rewardSchedule", 1, offsetof(BehaviorSetting, rewardSchedule)},
	{@"long",	@"rewardMS", 1, offsetof(BehaviorSetting, rewardMS)},
	{@"float",	@"fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
	{@"float",	@"respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
	{nil}};

LLDataDef gaborScalingDef[] = {
	{@"float",	@"factorK", 1, offsetof(GaborScaling, factorK)},
	{@"float",	@"factorX", 1, offsetof(GaborScaling, factorX)},
	{@"float",	@"factorC", 1, offsetof(GaborScaling, factorC)},
	{@"float",	@"surDistFactor", 1, offsetof(GaborScaling, surDistFactor)},
	{nil}};

LLDataDef stimSettingDef[] = {
	{@"long",	@"stimDurationMS", 1, offsetof(StimSetting, stimDurationMS)},
	{@"long",	@"stimDurJitterPC", 1, offsetof(StimSetting, stimDurJitterPC)},
	{@"long",	@"interStimMS", 1, offsetof(StimSetting, interStimMS)},
	{@"long",	@"interStimJitterPC", 1, offsetof(StimSetting, interStimJitterPC)},
	{@"long",	@"stimLeadMS", 1, offsetof(StimSetting, stimLeadMS)},
	{@"float",	@"stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
	{@"long",	@"stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
	{@"long",	@"minTargetOnTimeMS", 1, offsetof(StimSetting, minTargetOnTimeMS)},
	{@"long",	@"meanTargetOnTimeMS", 1, offsetof(StimSetting, meanTargetOnTimeMS)},
	{@"long",	@"maxTargetOnTimeMS", 1, offsetof(StimSetting, maxTargetOnTimeMS)},
	{@"float",	@"eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
	{@"float",	@"polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
	{@"float",	@"driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
	{@"float",	@"contrastPC", 1, offsetof(StimSetting, contrastPC)},
	{@"short",	@"numberOfSurrounds", 1, offsetof(StimSetting, numberOfSurrounds)},
	{@"float",	@"surDistanceDeg", 1, offsetof(StimSetting, surDistanceDeg)},
	{@"float",	@"surContrastPC", 1, offsetof(StimSetting, surContrastPC)},
	{@"long",	@"changeScale", 1, offsetof(StimSetting, changeScale)},
	{@"long",	@"directionChanges", 1, offsetof(StimSetting, directionChanges)},
	{@"float",	@"maxChangeDeg", 1, offsetof(StimSetting, maxChangeDeg)},
	{@"float",	@"minChangeDeg", 1, offsetof(StimSetting, minChangeDeg)},
	{@"long",	@"changeRemains", 1, offsetof(StimSetting, changeRemains)},
	{@"struct",	@"gaborScaling", 1, offsetof(StimSetting, gaborScaling), sizeof(GaborScaling), gaborScalingDef},
	{nil}};

	
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition DCEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
	{@"gabor",				sizeof(Gabor),			{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"behaviorSetting",	sizeof(BehaviorSetting),{@"struct", @"behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
	{@"stimSetting",		sizeof(StimSetting),	{@"struct", @"stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
	{@"eccentricityDeg",	sizeof(float),			{@"float"}},
	{@"polarAngleDeg",		sizeof(float),			{@"float"}},
// timing parameters
	{@"stimDurationMS",		sizeof(long),			{@"long"}},
	{@"interstimMS",		sizeof(long),			{@"long"}},
	{@"stimLeadMS",			sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"fixateMS",			sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
	{@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
	{@"meanTargetTimeMS",	sizeof(long),			{@"long"}},
	{@"minTargetTimeMS",	sizeof(long),			{@"long"}},
	{@"maxTargetTimeMS",	sizeof(long),			{@"long"}},

// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},

// marking the course of each trial
	{@"preStimuli",			0,						{@"no data"}},
	{@"stimulus",			sizeof(StimDesc),		{@"struct", @"stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
	{@"stimulusOffTime",	0,						{@"no data"}},
	{@"stimulusOnTime",		0,						{@"no data"}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},
	{@"tooFast",			0,						{@"no data"}},
	{@"react",				0,						{@"no data"}},
	{@"fixGrace",			0,						{@"no data"}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

BlockStatus		blockStatus;
BOOL			brokeDuringStim;
//long			stimDone[kLocations][kMaxDirChanges] = {};
LLTaskPlugIn	*task = nil;


@implementation DirectionChange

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
	
// Create on-line display windows

	
	[[controlPanel window] orderFront:self];
  
	behaviorController = [[DCBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

	spikeController = [[DCSpikeController alloc] init];
    [dataDoc addObserver:spikeController];

    eyeXYController = [[DCEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[DCSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[DCXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:DCEvents count:(sizeof(DCEvents) / sizeof(EventDefinition))];
	announceEvents();
	longValue = 0;
	[[task dataDoc] putEvent:@"reset" withData:&longValue];
	

// Set up the data collector to handle our data types

	[dataController assignSampleData:eyeXDataAssignment];
	[dataController assignSampleData:eyeYDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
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
	
	if ((data = [dataController dataOfType:@"eyeXData"]) != nil) {
		[dataDoc putEvent:@"eyeXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [dataController dataOfType:@"eyeYData"]) != nil) {
		[dataDoc putEvent:@"eyeYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.y = *(short *)([data bytes] + [data length] - sizeof(short));
		currentEyeDeg = [eyeCalibrator degPointFromUnitPoint:currentEyeUnits];
	}
	if ((data = [dataController dataOfType:@"VBLData"]) != nil) {
		[dataDoc putEvent:@"VBLData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"spikeData"]) != nil) {
		[dataDoc putEvent:@"spikeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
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
    [dataDoc removeObserver:spikeController];
    [dataDoc removeObserver:eyeXYController];
    [dataDoc removeObserver:summaryController];
    [dataDoc removeObserver:xtController];
	[dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

    [behaviorController close];
    [behaviorController release];
    [spikeController close];
    [spikeController release];
    [eyeXYController deactivate];			// requires a special call
    [eyeXYController release];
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
	[controlPanel release];
	[taskStatus dealloc];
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

- (IBAction)doFixSettings:(id)sender;
{
	[stimuli doFixSettings];
}

- (IBAction)doGaborSettings:(id)sender;
{
	[stimuli doGaborSettings];
}

- (IBAction)doJuice:(id)sender;
{
	long juiceMS, rewardSchedule;
	long minTargetMS, maxTargetMS;
	long minRewardMS, maxRewardMS;
	long targetOnTimeMS;
	float alpha, beta;
	
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [[task defaults] integerForKey:DCRewardMSKey];
	}

	rewardSchedule = [[task defaults] integerForKey:DCRewardScheduleKey];

	if (rewardSchedule == kRewardVariable) {
		minTargetMS = [[task defaults] integerForKey:DCMinTargetMSKey];
		maxTargetMS = [[task defaults] integerForKey:DCMaxTargetMSKey];
		
		minRewardMS = [[task defaults] integerForKey:DCMinRewardMSKey];;
		maxRewardMS = juiceMS * 2 - minRewardMS;
		
		alpha = (float)(minRewardMS - maxRewardMS) / (float)(minTargetMS - maxTargetMS);
		beta = minRewardMS - alpha * minTargetMS;
		targetOnTimeMS = trial.targetOnTimeMS;
		juiceMS = alpha * targetOnTimeMS + beta;
	}

	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:DCDoSoundsKey]) {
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

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
	NSBundle *ourBundle;
	
	extern long argRand;
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	ourBundle = [NSBundle bundleForClass:[self class]];
	userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]] 
						pathForResource:@"UserDefaults" ofType:@"plist"];
	userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
	[[task defaults] registerDefaults:userDefaultsValuesDict];
	[NSValueTransformer 
			setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
			forName:@"FactorToOctaveStepTransformer"];

	[NSValueTransformer 
			setValueTransformer:[[[DCRoundToStimCycle alloc] init] autorelease]
			forName:@"RoundToStimCycle"];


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
	stimuli = [[DCStimuli alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"DirectionChange" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[DCStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"DCControlPanel"];
	[[controlPanel window] setFrameUsingName:@"DCControlPanel"];
	[[controlPanel window] setTitle:@"DirectionChange"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
	
// initilize arg for randUnitInterval()
	srand(time(nil));
	argRand = -1 * abs(rand());
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"DirectionChange";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
	static BOOL tested = NO;
	NSString *key;
	id newValue;
	long longValue;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:DCRespTimeMSKey]) {
		longValue = [defaults integerForKey:DCRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:DCStimDurationMSKey]) {
		longValue = [defaults integerForKey:DCStimDurationMSKey];
		[dataDoc putEvent:@"stimDurationMS" withData:&longValue];
		if ([[task defaults] integerForKey:DCStimDistributionKey] == kExponential) {
			updateCatchTrialPC();
		}
		requestReset();
	}
	else if ([key isEqualTo:DCMeanTargetMSKey]) {
		longValue = [defaults integerForKey:DCMeanTargetMSKey];
		[dataDoc putEvent:@"meanTargetTimeMS" withData:&longValue];
		if ([[task defaults] integerForKey:DCStimDistributionKey] == kExponential) {
			updateCatchTrialPC();
		}
//		requestReset();
	}
	else if ([key isEqualTo:DCMaxTargetMSKey]) {
		longValue = [defaults integerForKey:DCMaxTargetMSKey];
		[dataDoc putEvent:@"maxTargetTimeMS" withData:&longValue];
		if ([[task defaults] integerForKey:DCStimDistributionKey] == kUniform) {
			longValue = [defaults integerForKey:DCMinTargetMSKey] +
						([defaults integerForKey:DCMaxTargetMSKey] - [defaults integerForKey:DCMinTargetMSKey]) / 2.0;
			[[task defaults] setInteger: longValue forKey: DCMeanTargetMSKey];
		}
		else updateCatchTrialPC();
		requestReset();
	}
	else if ([key isEqualTo:DCMinTargetMSKey]) {
		longValue = [defaults integerForKey:DCMinTargetMSKey];
		[dataDoc putEvent:@"minTargetTimeMS" withData:&longValue];
		if ([[task defaults] integerForKey:DCStimDistributionKey] == kUniform) {
			longValue = [defaults integerForKey:DCMinTargetMSKey] +
						([defaults integerForKey:DCMaxTargetMSKey] - [defaults integerForKey:DCMinTargetMSKey]) / 2.0;
			[[task defaults] setInteger: longValue forKey: DCMeanTargetMSKey];
		}
		else updateCatchTrialPC();
		requestReset();
	}
	else if ([key isEqualTo:DCInterstimMSKey]) {
		longValue = [defaults integerForKey:DCInterstimMSKey];
		[dataDoc putEvent:@"interstimMS" withData:&longValue];
		if ([[task defaults] integerForKey:DCStimDistributionKey] == kExponential) {
			updateCatchTrialPC();
		}
		requestReset();
	}
	else if ([key isEqualTo:DCDirectionChangesKey] || [key isEqualTo:DCMaxDirChangeDegKey] ||
				[key isEqualTo:DCMinDirChangeDegKey] || [key isEqualTo:DCChangeScaleKey] ||
				[key isEqualTo:DCThresholdGuessDegKey]) {
		[self updateChangeTable];
	}
	else if ([key isEqualTo:DCChangeArrayKey]) {
		[[task dataDoc] putEvent:@"blockStatus" withData:(Ptr)getBlockStatus()];
	}
	else if ([key isEqualTo:DCFixateMSKey]) {
		longValue = [defaults integerForKey:DCFixateMSKey];
		[[task dataDoc] putEvent:@"fixateMS" withData:&longValue];
	}
	else if ([key isEqualTo:DCStimRepsPerBlockKey]) {
		longValue = [defaults integerForKey:DCDirectionChangesKey];
		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
	}
	else if ([key isEqualTo:DCEccentricityDegKey] || [key isEqualTo:DCGaborScaleKey]) {
		if ([defaults integerForKey:DCGaborScaleKey] == kAuto)
			updateGaborScaling();
	}
}

- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 1024;
	displayMode.heightPix = 768;
	displayMode.pixelBits = 32;
	displayMode.frameRateHz = 75;
	return displayMode;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:DCTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:DCTaskStatusKey];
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

- (DCStimuli *)stimuli;
{
	return stimuli;
}

- (void)updateChangeTable;
{
	long index, changes, oldChanges, netChanges, halfIndex;
	long changeScale, changeSign;
	float minChange, maxChange, guessThreshold;
	float logMinChange, logMaxChange, logGuessThreshold;
	float newValue;
	NSMutableArray *changeArray;
	NSDictionary *changeEntry;

	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.DCChangeArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:DCChangeArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:DCDirectionChangesKey];


	if (oldChanges > changes) {
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
	else if (changes > oldChanges) {
		changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
				[NSNumber numberWithFloat:10.0], DCChangeKey,
				[NSNumber numberWithLong:1], DCRepetitionsKey,
				nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}


	changeSign = 0;
	minChange = [defaults floatForKey:DCMinDirChangeDegKey];
	maxChange = [defaults floatForKey:DCMaxDirChangeDegKey];
	guessThreshold = [defaults floatForKey:DCThresholdGuessDegKey];
	
	changeScale = [defaults integerForKey:DCChangeScaleKey];
	
	if ((minChange > 0) & (maxChange > 0)) {
		changeSign = 1;
		logMinChange = log(minChange);
		logMaxChange = log(maxChange);
		logGuessThreshold = log(guessThreshold);
	}
	else if ((minChange < 0) & (maxChange < 0)) {
		changeSign = -1;
		logMinChange = log((-1*minChange));
		logMaxChange = log((-1*maxChange));
		logGuessThreshold = log(-1*guessThreshold);
	} 

	switch (changes) {
		case 1:
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
			break;

		case 2:
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:minChange], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
		
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:1 withObject:changeEntry];
			break;
		
		case 3:
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:minChange], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
		
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:guessThreshold], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:1 withObject:changeEntry];

			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:2 withObject:changeEntry];
			break;

		case 4:
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:minChange], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
		
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:guessThreshold], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:1 withObject:changeEntry];

			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:2 withObject:changeEntry];

			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange * 1.5], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
			[changeArray replaceObjectAtIndex:3 withObject:changeEntry];
			break;

		default:
			netChanges = changes -1;
			halfIndex = changes / 2;
			for (index = 0; index < changes/2; index++) {
				if (changeScale == kLinear) {
					newValue = minChange + (index) * (guessThreshold - minChange) / (changes / 2 - 1);
				}
				else if (changeScale == kLogarithmic) {
				newValue = exp(logMinChange + (index) * (logGuessThreshold - logMinChange) / (changes / 2 - 1));
				newValue = changeSign * newValue;
				}
//				newValue = 0.1;
				changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:newValue], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
				[changeArray replaceObjectAtIndex:index withObject:changeEntry];
			}
			halfIndex = index;
			for (index = halfIndex; index < changes - 1; index++) {
				if (changeScale == kLinear) {
					newValue = guessThreshold + (index - halfIndex + 1) * 
								(maxChange - guessThreshold) / ((changes + 1) / 2 - 1);
				}
				else if (changeScale == kLogarithmic) {
				newValue = exp(logGuessThreshold + (index - halfIndex + 1) * 
								(logMaxChange - logGuessThreshold) / ((changes + 1) / 2 - 1));
				newValue = changeSign * newValue;
				}
//				newValue = 0.1;
				changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:newValue], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
				[changeArray replaceObjectAtIndex:index withObject:changeEntry];
			}
			
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
				[NSNumber numberWithFloat:maxChange*1.5], DCChangeKey,
				[NSNumber numberWithLong:1], DCRepetitionsKey,
				nil];

			[changeArray replaceObjectAtIndex:changes-1 withObject:changeEntry];
			break;
	}


/*
	changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
			[NSNumber numberWithFloat:1.0*changeSign], DCChangeKey,
			[NSNumber numberWithLong:1], DCRepetitionsKey,
			nil];

	[changeArray replaceObjectAtIndex:0 withObject:changeEntry];

	for (index = 1; index < changes - 1; index++) {
		if (changes == 2) {
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
		}
		else {
			if (changeScale == kLinear) {
				newValue = minChange + (index -1) * (maxChange - minChange) / (changes - 3);
			}
			else if (changeScale == kLogarithmic) {
				newValue = exp(logMinChange + (index - 1) * (logMaxChange - logMinChange) / (changes - 3));
				newValue = changeSign * newValue;
			}
			
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:newValue], DCChangeKey,
					[NSNumber numberWithLong:1], DCRepetitionsKey,
					nil];
		}
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}
	
	changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
			[NSNumber numberWithFloat:maxChange*2.0], DCChangeKey,
			[NSNumber numberWithLong:1], DCRepetitionsKey,
			nil];

	[changeArray replaceObjectAtIndex:changes-1 withObject:changeEntry];

*/
	
	[defaults setObject:changeArray forKey:DCChangeArrayKey];
	[[task dataDoc] putEvent:@"blockStatus" withData:(Ptr)getBlockStatus()];
	requestReset();
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.DCChangeArray"
				options:NSKeyValueObservingOptionNew context:nil];

}

@end
