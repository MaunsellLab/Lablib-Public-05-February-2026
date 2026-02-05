//
//  MTAttendNormB.m
//  MTAttendNormB
//
//  Copyright 2006. All rights reserved.
//

#import "MTANB.h"
#import "MTAttendNormB.h"
#import "MTANBSummaryController.h"
#import "MTANBBehaviorController.h"
#import "MTANBSpikeController.h"
#import "MTANBXTController.h"
#import "UtilityFunctions.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *MTANBAcquireMSKey = @"MTANBAcquireMS";
NSString *MTANBBlockLimitKey = @"MTANBBlockLimit";
NSString *MTANBBreakPunishMSKey = @"MTANBBreakPunishMS";
NSString *MTANBCatchTrialPCKey = @"MTANBCatchTrialPC";
NSString *MTANBCueMSKey = @"MTANBCueMS";
NSString *MTANBDoSoundsKey = @"MTANBDoSounds";
NSString *MTANBDoRewardMSKey = @"MTANBDoRewardMS";
NSString *MTANBDoVarRewardsKey = @"MTANBDoVarRewards";
NSString *MTANBFixateKey = @"MTANBFixate";
NSString *MTANBFixateMSKey = @"MTANBFixateMS";
NSString *MTANBFixGraceMSKey = @"MTANBFixGraceMS";
NSString *MTANBFixWindowWidthDegKey = @"MTANBFixWindowWidthDeg";
NSString *MTANBIntertrialMSKey = @"MTANBIntertrialMS";
NSString *MTANBMaxTargetMSKey = @"MTANBMaxTargetMS";
NSString *MTANBMeanDistractorMSKey = @"MTANBMeanDistractorMS";
NSString *MTANBMeanTargetMSKey = @"MTANBMeanTargetMS";
NSString *MTANBNontargetContrastPCKey = @"MTANBNontargetContrastPC";
NSString *MTANBNumInstructTrialsKey = @"MTANBNumInstructTrials";
NSString *MTANBPrecueMSKey = @"MTANBPrecueMS";
NSString *MTANBRelDistContrastKey = @"MTANBRelDistContrast";
NSString *MTANBRespSpotSizeDegKey = @"MTANBRespSpotSizeDeg";
NSString *MTANBRespTimeMSKey = @"MTANBRespTimeMS";
NSString *MTANBRespWindowWidthDegKey = @"MTANBRespWindowWidthDeg";
NSString *MTANBRewardMSKey = @"MTANBRewardMS";
NSString *MTANBVarRewardMaxMSKey = @"MTANBVarRewardMaxMS";
NSString *MTANBVarRewardMinMSKey = @"MTANBVarRewardMinMS";
NSString *MTANBSaccadeTimeMSKey = @"MTANBSaccadeTimeMS";
NSString *MTANBStimRepsPerBlockKey = @"MTANBStimRepsPerBlock";
NSString *MTANBSpeedDPSKey = @"MTANBSpeedDPS";
NSString *MTANBTaskStatusKey = @"MTANBTaskStatus";
NSString *MTANBTooFastMSKey = @"MTANBTooFastMS";
NSString *MTANBTriesKey = @"MTANBTries";
NSString *MTANBTrainingModeKey = @"MTANBTrainingMode";
NSString *MTANBVarRewardMeanKey = @"MTANBVarRewardMean";
NSString *MTANBVarRewardTCMSKey = @"MTANBVarRewardTCMS";

// Quest

NSString *MTANBQuestJitterPCKey = @"MTANBQuestJitterPC";
NSString *MTANBQuestGuessDegKey = @"MTANBQuestGuessDeg";
NSString *MTANBQuest0CriterionKey = @"MTANBQuest0Criterion";
NSString *MTANBQuest1CriterionKey = @"MTANBQuest1Criterion";
NSString *MTANBQuest2CriterionKey = @"MTANBQuest2Criterion";
NSString *MTANBQuest3CriterionKey = @"MTANBQuest3Criterion";
NSString *MTANBQuest4CriterionKey = @"MTANBQuest4Criterion";

// Stimulus settings dialog

// Stimulus Parameters

NSString *MTANBInterstimJitterPCKey = @"MTANBInterstimJitterPC";
NSString *MTANBInterstimMSKey = @"MTANBInterstimMS";
NSString *MTANBStimDurationMSKey = @"MTANBStimDurationMS";
NSString *MTANBStimJitterPCKey = @"MTANBStimJitterPC";
NSString *MTANBStimLeadMSKey = @"MTANBStimLeadMS";

// Visual Stimulus Parameters 

NSString *MTANBContrastFactorKey = @"MTANBContrastFactor";
NSString *MTANBContrastsKey = @"MTANBContrasts";
NSString *MTANBEccentricityDegKey = @"MTANBEccentricityDeg";
NSString *MTANBPolarAngleDegKey = @"MTANBPolarAngleDeg";
NSString *MTANBKdlPhiDegKey = @"MTANBKdlPhiDeg";
NSString *MTANBKdlThetaDegKey = @"MTANBKdlThetaDeg";
NSString *MTANBMaxContrastKey = @"MTANBMaxContrast";
NSString *MTANBDirectionDegKey = @"MTANBDirectionDeg";
NSString *MTANBRadiusDegKey = @"MTANBRadiusDeg";
NSString *MTANBSeparationDegKey = @"MTANBSeparationDeg";
NSString *MTANBSigmaDegKey = @"MTANBSigmaDeg";
NSString *MTANBSpatialFreqCPDKey = @"MTANBSpatialFreqCPD";
NSString *MTANBSpatialPhaseDegKey = @"MTANBSpatialPhaseDeg";

NSString *keyPaths[] = {@"values.MTANBTries", @"values.MTANBBlockLimit", @"values.MTANBRespTimeMS", 
					@"values.MTANBStimDurationMS", @"values.MTANBInterstimMS", @"values.MTANBContrasts", 
					@"values.MTANBMaxContrast", @"values.MTANBContrastFactor", @"values.MTANBStimRepsPerBlock",
					nil};

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;

LLDataDef questResultsDef[] = {
{@"long",	@"trials", 1, offsetof(QuestResults, trials)},
{@"float",	@"threshold", 1, offsetof(QuestResults, threshold)},
{@"float",	@"confidenceInterval", 1, offsetof(QuestResults, confidenceInterval)},
{nil}};

LLDataDef blockStatusDef[] = {
	{@"long",	@"attendState", 1, offsetof(BlockStatus, attendState)},
	{@"long",	@"attendLoc", 1, offsetof(BlockStatus, attendLoc)},
	{@"long",	@"instructsDone", 1, offsetof(BlockStatus, instructsDone)},
	{@"long",	@"presDoneThisState", 1, offsetof(BlockStatus, presDoneThisState)},
	{@"long",	@"presPerState", kNumStates, offsetof(BlockStatus, presPerState)},
	{@"long",	@"contrastsPerState", kNumStates, offsetof(BlockStatus, contrastsPerState)},
	{@"long",	@"statesPerBlock", 1, offsetof(BlockStatus, statesPerBlock)},
	{@"long",	@"statesDoneThisBlock", 1, offsetof(BlockStatus, statesDoneThisBlock)},
	{@"long",	@"doneStates", kNumStates, offsetof(BlockStatus, doneStates)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{nil}};
LLDataDef stimParamsDef[] = {
	{@"long",	@"levels", 1, offsetof(StimParams, levels)},
	{@"float",	@"maxValue", 1, offsetof(StimParams, maxValue)},
	{@"float",	@"factor", 1, offsetof(StimParams, factor)},
	{nil}};
LLDataDef stimDescDef[] = {
	{@"long",	@"attendState", 1, offsetof(StimDesc, attendState)},
	{@"long",	@"attendLoc", 1, offsetof(StimDesc, attendLoc)},
	{@"long",	@"stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
	{@"long",	@"stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
	{@"short",	@"types", kNumStim, offsetof(StimDesc, types)},
	{@"long",	@"dirTypes", kNumStim, offsetof(StimDesc, dirTypes)},
	{@"short",	@"contrastIndices", kNumStim, offsetof(StimDesc, contrastIndices)},
	{@"float",	@"contrastsPC", kNumStim, offsetof(StimDesc, contrastsPC)},
	{@"float",	@"directionsDeg", kNumStim, offsetof(StimDesc, directionsDeg)},
	{nil}};
LLDataDef trialDescDef[] = {
	{@"boolean",@"catchTrial", 1, offsetof(TrialDesc, catchTrial)},
	{@"boolean",@"instructTrial", 1, offsetof(TrialDesc, instructTrial)},
	{@"long",	@"attendState", 1, offsetof(TrialDesc, attendState)},
	{@"long",	@"attendLoc", 1, offsetof(TrialDesc, attendLoc)},
	{@"long",	@"numStim", 1, offsetof(TrialDesc, numStim)},
	{@"long",	@"rewardMS", 1, offsetof(TrialDesc, rewardMS)},
	{@"long",	@"targetIndices", kNumStim, offsetof(TrialDesc, targetIndices)},
	{@"long",	@"dirTypes", kNumStim, offsetof(TrialDesc, dirTypes)},
	{@"float",	@"targetDirectionChangesDeg", kNumStim, offsetof(TrialDesc, targetDirectionChangesDeg)},
//	{@"float",	@"targetDirectionsDeg", kNumDir, offsetof(TrialDesc, targetDirectionsDeg)},
	{@"float",	@"directionsDeg", kNumDir, offsetof(TrialDesc, directionsDeg)},
	{nil}};
	
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition MTANBEvents[] = {
// recorded at start of file
	{@"gabor",				sizeof(Gabor),			{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"eccentricityDeg",	sizeof(float),			{@"float"}},
	{@"polarAngleDeg",		sizeof(float),			{@"float"}},
	{@"separationDeg",		sizeof(float),			{@"float"}},
	{@"contrastStimParams", sizeof(StimParams),		{@"struct", @"contrastStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
// timing parameters
	{@"stimDurationMS",		sizeof(long),			{@"long"}},
	{@"interstimMS",		sizeof(long),			{@"long"}},
	{@"stimLeadMS",			sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
	{@"tries",				sizeof(long),			{@"long"}},
	{@"stimRepsPerBlock",	sizeof(long),			{@"long"}},
	{@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"fixWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},
	{@"relDistContrast",	sizeof(float),			{@"float"}},
// marking the course of each trial
	{@"cueOn",				0,						{@"no data"}},
	{@"preStimuli",			0,						{@"no data"}},
	{@"stimulus",			sizeof(StimDesc),		{@"struct", @"stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},
	{@"questResults",		sizeof(QuestResults),	{@"struct", @"questResults", 1, 0, sizeof(QuestResults), questResultsDef}},
	{@"extendedEOT", 		sizeof(long),			{@"long"}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

BlockStatus				blockStatus;
BOOL					brokeDuringStim;
MTANBDigitalOut			*digitalOut = nil;
long					stimDone[kNumStates][kMaxContrasts][kMaxContrasts] = {};
LLTaskPlugIn			*task = nil;
LLScheduleController	*scheduler = nil;
MTANBStimuli				*stimuli = nil;

@implementation MTAttendNormB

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
	
// Make sure that the task status is in the right state
    
    [taskStatus setMode:kTaskIdle];
    [taskStatus setDataFileOpen:NO];
	
// Erase the stimulus display

	[stimuli erase];
	
// Create on-line display windows

	
	[[controlPanel window] orderFront:self];
  
	behaviorController = [[MTANBBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

	spikeController = [[MTANBSpikeController alloc] init];
    [dataDoc addObserver:spikeController];

    eyeXYController = [[MTANBEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[MTANBSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[MTANBXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:MTANBEvents count:(sizeof(MTANBEvents) / sizeof(EventDefinition))];
	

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
	
// Put events for start of state system
	
	announceEvents();
	longValue = 0;
	[[task dataDoc] putEvent:@"reset" withData:&longValue];
	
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
		currentEyeDeg = [[task eyeCalibrator] degPointFromUnitPoint:currentEyeUnits];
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
    [rewardAverage release];
	[digitalOut release];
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

- (IBAction)doCueSettings:(id)sender;
{
	[stimuli doCueSettings];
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
	long juiceMS;
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [[task defaults] integerForKey:MTANBRewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:MTANBDoSoundsKey]) {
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

- (void)doRewardAverage:(NSString *)theString;
{
    [rewardAverageField setStringValue:theString];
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
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	[LLSystemUtil registerDefaultsFromFilePath:
			[[NSBundle bundleForClass:[self class]] pathForResource:@"UserDefaults" ofType:@"plist"] defaults:defaults];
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
	stimuli = [[MTANBStimuli alloc] init];
	digitalOut = [[MTANBDigitalOut alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"MTAttendNormB" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[MTANBStateSystem alloc] init];
    rewardAverage = [[LLNormDist alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"MTANBControlPanel"];
	[[controlPanel window] setFrameUsingName:@"MTANBControlPanel"];
	[[controlPanel window] setTitle:@"MTAttendNormB"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"MTAttendNormB";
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
	if ([key isEqualTo:MTANBTriesKey]) {
		longValue = [defaults integerForKey:MTANBTriesKey];
		[dataDoc putEvent:@"tries" withData:&longValue];
	}
	else if ([key isEqualTo:MTANBRespTimeMSKey]) {
		longValue = [defaults integerForKey:MTANBRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:MTANBStimDurationMSKey]) {
		longValue = [defaults integerForKey:MTANBStimDurationMSKey];
		[dataDoc putEvent:@"stimDurationMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MTANBInterstimMSKey]) {
		longValue = [defaults integerForKey:MTANBInterstimMSKey];
		[dataDoc putEvent:@"interstimMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MTANBContrastsKey] || [key isEqualTo:MTANBContrastFactorKey] ||
												[key isEqualTo:MTANBMaxContrastKey]) {
		[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams()];
		requestReset();
	}
	else if ([key isEqualTo:MTANBStimRepsPerBlockKey]) {
		longValue = [defaults integerForKey:MTANBContrastsKey];
		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
	}
}

- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 1024;
	displayMode.heightPix = 768;
	displayMode.pixelBits = 32;
	displayMode.frameRateHz = 100;
	return displayMode;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:MTANBTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:MTANBTaskStatusKey];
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

- (MTANBStimuli *)stimuli;
{
	return stimuli;
}
@end
