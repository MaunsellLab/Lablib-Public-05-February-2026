//
//  MTFeature.m
//  MTFeature
//
//  Copyright 2006. All rights reserved.
//

#import "MTF.h"
#import "MTFeature.h"
#import "MTFSummaryController.h"
#import "MTFBehaviorController.h"
#import "MTFSpikeController.h"
#import "MTFXTController.h"
#import "UtilityFunctions.h"
#import "MTFStateSystem.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *MTFAcquireMSKey = @"MTFAcquireMS";
NSString *MTFBlockLimitKey = @"MTFBlockLimit";
NSString *MTFBreakPunishMSKey = @"MTFBreakPunishMS";
NSString *MTFCohThresholdGuessPCKey = @"MTFCohThresholdGuessPC";
NSString *MTFCueMSKey = @"MTFCueMS";
NSString *MTFDirThresholdGuessKey = @"MTFDirThresholdGuess";
NSString *MTFDoSoundsKey = @"MTFDoSounds";
NSString *MTFFixateKey = @"MTFFixate";
NSString *MTFFixateMSKey = @"MTFFixateMS";
NSString *MTFFixGraceMSKey = @"MTFFixGraceMS";
NSString *MTFFixWindowWidthDegKey = @"MTFFixWindowWidthDeg";
NSString *MTFIntertrialMSKey = @"MTFIntertrialMS";
NSString *MTFMaxCoherencePCKey = @"MTFMaxCoherencePC";
NSString *MTFMaxDirChangeDegKey = @"MTFMaxDirChangeDeg";
NSString *MTFMaxTargetMSKey = @"MTFMaxTargetMS";
NSString *MTFMeanTargetMSKey = @"MTFMeanTargetMS";
NSString *MTFMinCoherencePCKey = @"MTFMinCoherencePC";
NSString *MTFMinDirChangeDegKey = @"MTFMinDirChangeDeg";
NSString *MTFNontargetContrastPCKey = @"MTFNontargetContrastPC";
NSString *MTFNumInstructTrialsKey = @"MTFNumInstructTrials";
NSString *MTFPrecueMSKey = @"MTFPrecueMS";
NSString *MTFRespSpotSizeDegKey = @"MTFRespSpotSizeDeg";
NSString *MTFRespTimeMSKey = @"MTFRespTimeMS";
NSString *MTFRespWindowWidthDegKey = @"MTFRespWindowWidthDeg";
NSString *MTFRewardMSKey = @"MTFRewardMS";
NSString *MTFSaccadeTimeMSKey = @"MTFSaccadeTimeMS";
NSString *MTFStimRepsPerDirKey = @"MTFStimRepsPerDir";
NSString *MTFTaskStatusKey = @"MTFTaskStatus";
NSString *MTFTestJitterDownPCKey = @"MTFTestJitterDownPC";
NSString *MTFTestJitterUpPCKey = @"MTFTestJitterUpPC";
NSString *MTFTooFastMSKey = @"MTFTooFastMS";
NSString *MTFTriesKey = @"MTFTries";
NSString *MTFVarRewardOnKey = @"MTFVarRewardOn";
NSString *MTFVarRewardMinMSKey = @"MTFVarRewardMinMS";
NSString *MTFVarRewardMaxMSKey = @"MTFVarRewardMaxMS";
NSString *MTFVarRewardTCKey = @"MTFVarRewardTC";
NSString *MTFVarRewardMeanKey = @"MTFVarRewardMean";

// Stimulus Parameters

NSString *MTFExpTypeKey = @"MTFExpType";
NSString *MTFInterstimJitterPCKey = @"MTFInterstimJitterPC";
NSString *MTFInterstimMSKey = @"MTFInterstimMS";
NSString *MTFStimDurationMSKey = @"MTFStimDurationMS";
NSString *MTFStimJitterPCKey = @"MTFStimJitterPC";
NSString *MTFStimLeadMSKey = @"MTFStimLeadMS";

// Visual Stimulus Parameters 

NSString *MTFContrastFactorKey = @"MTFContrastFactor";
NSString *MTFContrastsKey = @"MTFContrasts";
NSString *MTFAzimuthDegKey = @"MTFAzimuthDeg";
NSString *MTFElevationDegKey = @"MTFElevationDeg";
NSString *MTFMaxContrastKey = @"MTFMaxContrast";
NSString *MTFDirectionDegKey = @"MTFDirectionDeg";
NSString *MTFSpatialPhaseDegKey = @"MTFSpatialPhaseDeg";
NSString *MTFTemporalFreqHzKey = @"MTFTemporalFreqHz";


NSString *keyPaths[] = {@"values.MTFTries", @"values.MTFBlockLimit", @"values.MTFRespTimeMS", 
					@"values.MTFStimDurationMS", @"values.MTFInterstimMS", @"values.MTFContrasts", 
					@"values.MTFMaxContrast", @"values.MTFContrastFactor", @"values.MTFStimRepsPerDir",
					@"values.MTFExpType", @"values.MTFMaxDirChangeDeg", @"values.MTFMaxCoherencePC", 
					nil};

LLScheduleController	*scheduler = nil;
MTFStimuli				*stimuli = nil;

LLDataDef randomDotsStructDef[] = kLLRandomDotsEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef blockStatusDef[] = {
	{@"long",	@"instructsDone", 1, offsetof(BlockStatus, instructsDone)},
	{@"long",	@"presentationsPerDir", 1, offsetof(BlockStatus, presentationsPerDir)},
	{@"long",	@"presentationsDoneThisDir", 1, offsetof(BlockStatus, presentationsDoneThisDir)},
	{@"long",	@"dirsPerBlock", 1, offsetof(BlockStatus, dirsPerBlock)},
	{@"long",	@"dirsDoneThisBlock", 1, offsetof(BlockStatus, dirsDoneThisBlock)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{nil}};
LLDataDef questResultsDef[] = {
	{@"long",	@"trials", 1, offsetof(QuestResults, trials)},
	{@"float",	@"threshold", 1, offsetof(QuestResults, threshold)},
	{@"float",	@"confidenceInterval", 1, offsetof(QuestResults, confidenceInterval)},
	{nil}};
LLDataDef stimParamsDef[] = {
	{@"long",	@"levels", 1, offsetof(StimParams, levels)},
	{@"float",	@"maxValue", 1, offsetof(StimParams, maxValue)},
	{@"float",	@"factor", 1, offsetof(StimParams, factor)},
	{nil}};
LLDataDef stimDescDef[] = {
	{@"long",	@"stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
	{@"long",	@"stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
	{@"short",	@"typePreferred", 1, offsetof(StimDesc, typePreferred)},
	{@"short",	@"typeNull", 1, offsetof(StimDesc, typeNull)},
	{@"short",	@"typeAttended", 1, offsetof(StimDesc, typeAttended)},	
	{@"short",	@"contrastPreferredIndex", 1, offsetof(StimDesc, contrastPreferredIndex)},
	{@"short",	@"contrastNullIndex", 1, offsetof(StimDesc, contrastNullIndex)},
	{@"float",	@"contrastPreferredPC", 1, offsetof(StimDesc, contrastPreferredPC)},
	{@"float",	@"contrastNullPC", 1, offsetof(StimDesc, contrastNullPC)},
	{@"float",	@"directionPreferredDeg", 1, offsetof(StimDesc, directionPreferredDeg)},
	{@"float",	@"directionNullDeg", 1, offsetof(StimDesc, directionNullDeg)},
	{@"float",	@"directionAttendDeg", 1, offsetof(StimDesc, directionAttendDeg)},	
	{@"float",	@"coherencePreferred", 1, offsetof(StimDesc, coherencePreferred)},
	{@"float",	@"coherenceNull", 1, offsetof(StimDesc, coherenceNull)},
	{@"float",	@"coherenceAttend", 1, offsetof(StimDesc, coherenceAttend)},	
	{nil}};
LLDataDef trialDescDef[] = {
	{@"boolean",@"catchTrial", 1, offsetof(TrialDesc, catchTrial)},
	{@"boolean",@"instructTrial", 1, offsetof(TrialDesc, instructTrial)},
	{@"long",	@"experimentType", 1, offsetof(TrialDesc, experimentType)},
	{@"long",	@"numStim", 1, offsetof(TrialDesc, numStim)},
	{@"long",	@"targetIndex", 1, offsetof(TrialDesc, targetIndex)},
	{@"long",	@"directionIndex", 1, offsetof(TrialDesc, directionIndex)},
	{@"float",	@"directionDeg", 1, offsetof(TrialDesc, directionDeg)},
	{@"float",	@"directionChangeDeg", 1, offsetof(TrialDesc, directionChangeDeg)},
	{@"float",	@"targetCoherencePC", 1, offsetof(TrialDesc, targetCoherencePC)},
	{nil}};	
	
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition MTFEvents[] = {
// recorded at start of file
	{@"randomDots",			sizeof(RandomDots),		{@"struct", @"randomDots", 1, 0, sizeof(RandomDots), randomDotsStructDef}},
	{@"azimuthDeg",			sizeof(float),			{@"float"}},
	{@"elevationDeg",		sizeof(float),			{@"float"}},
	{@"contrastStimParams", sizeof(StimParams),		{@"struct", @"contrastStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
	{@"maxDirChangeDeg",	sizeof(float),			{@"float"}},
	{@"maxCoherencePC",		sizeof(float),			{@"float"}},

// timing parameters
	{@"expType",			sizeof(long),			{@"long"}},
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
// marking the course of each trial
	{@"cueOn",				0,						{@"no data"}},
	{@"preStimuli",			0,						{@"no data"}},
	{@"stimulus",			sizeof(StimDesc),		{@"struct", @"stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"break",			0,							{@"no data"}},	
	{@"saccade",			0,						{@"no data"}},
	{@"questResults",		sizeof(QuestResults),	{@"struct", @"questResults", 1, 0, sizeof(QuestResults), questResultsDef}},
	{@"visualStimsOn",		0,						{@"no data"}},
	{@"targetOn",		0,							{@"no data"}},
	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
	{@"multiplier",			sizeof(float),			{@"float"}},
};

BOOL			brokeDuringStim;
BlockStatus		blockStatus;
MTFDigitalOut	*digitalOut = nil;
long			stimDone[kMaxContrasts][kMaxContrasts] = {};
LLTaskPlugIn	*task = nil;
NSTimeInterval	tooFastExpire;

@implementation MTFeature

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
  
	behaviorController = [[MTFBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

	spikeController = [[MTFSpikeController alloc] init];
	[dataDoc addObserver:spikeController];

    eyeXYController = [[MTFEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[MTFSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[MTFXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:MTFEvents count:(sizeof(MTFEvents) / sizeof(EventDefinition))];
	[dataDoc addObserver:[task stateSystem]];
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
	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.010 target:self 
			selector:@selector(dataCollect:) userInfo:nil repeats:YES];

	[[self stateSystem] startWithCheckIntervalMS:5];				// Start the experiment state system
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
    [[self stateSystem] stop];
	[collectorTimer invalidate];
    [dataDoc removeObserver:[self stateSystem]];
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
 
	while ([[self stateSystem] running]) {};		// wait for state system to stop, then release it
	
	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
	}
	[[NSNotificationCenter defaultCenter] removeObserver:self]; 

    [[task dataDoc] removeObserver:[self stateSystem]];
    [[self stateSystem] release];
	
	[actionsMenuItem release];
	[settingsMenuItem release];
	[scheduler release];
	[stimuli release];
	[digitalOut release];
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

- (IBAction)doDotsSettings:(id)sender;
{
	[stimuli doDotsSettings];
}

- (IBAction)doFixSettings:(id)sender;
{
	[stimuli doFixSettings];
}

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [[task defaults] integerForKey:MTFRewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:MTFDoSoundsKey]) {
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
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	ourBundle = [NSBundle bundleForClass:[self class]];
	userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]] 
						pathForResource:@"UserDefaults" ofType:@"plist"];
	userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
	[[task defaults] registerDefaults:userDefaultsValuesDict];
	[NSValueTransformer  setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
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
	stimuli = [[MTFStimuli alloc] init];
	digitalOut = [[MTFDigitalOut alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"MTFeature" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[MTFStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"MTFControlPanel"];
	[[controlPanel window] setFrameUsingName:@"MTFControlPanel"];
	[[controlPanel window] setTitle:@"MTFeature"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"MTFeature";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
	static BOOL tested = NO;
	NSString *key;
	id newValue;
	float floatValue;
	long longValue;
	
	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:MTFTriesKey]) {
		longValue = [defaults integerForKey:MTFTriesKey];
		[dataDoc putEvent:@"tries" withData:&longValue];
	}
	else if ([key isEqualTo:MTFRespTimeMSKey]) {
		longValue = [defaults integerForKey:MTFRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:MTFStimDurationMSKey]) {
		longValue = [defaults integerForKey:MTFStimDurationMSKey];
		[dataDoc putEvent:@"stimDurationMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MTFInterstimMSKey]) {
		longValue = [defaults integerForKey:MTFInterstimMSKey];
		[dataDoc putEvent:@"interstimMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MTFContrastsKey] || [key isEqualTo:MTFContrastFactorKey] ||
												[key isEqualTo:MTFMaxContrastKey]) {
		[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams()];
		requestReset();
	}
	else if ([key isEqualTo:MTFStimRepsPerDirKey]) {
		longValue = [defaults integerForKey:MTFContrastsKey];
		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
	}
	else if ([key isEqualTo:MTFMaxDirChangeDegKey]) {
		floatValue = [defaults floatForKey:MTFMaxDirChangeDegKey];
		[dataDoc putEvent:@"maxDirChangeDeg" withData:&floatValue];
	}
	else if ([key isEqualTo:MTFMaxCoherencePCKey]) {
		floatValue = [defaults floatForKey:MTFMaxCoherencePCKey];
		[dataDoc putEvent:@"maxCoherencePC" withData:&floatValue];
	}
	else if ([key isEqualTo:MTFExpTypeKey]) {
		longValue = [defaults integerForKey:MTFExpTypeKey];
		[dataDoc putEvent:@"expType" withData:&longValue];
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self 
											forKeyPath:@"values.MTFContrasts"];
		[defaults setInteger:((longValue == kExpAttend) ? 2 : 3) forKey:MTFContrastsKey];
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.MTFContrasts"
											options:NSKeyValueObservingOptionNew context:nil];
		[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams()];
		requestReset();
	}	
}

- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 1024;
	displayMode.heightPix = 768;
	displayMode.pixelBits = 32;
	displayMode.frameRateHz = 85;
	return displayMode;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:MTFTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:MTFTaskStatusKey];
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

- (MTFStimuli *)stimuli;
{
	return stimuli;
}
@end
