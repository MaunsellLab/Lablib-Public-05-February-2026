//
//  ChangeProbability.m
//  ChangeProbability
//
//  Copyright 2006. All rights reserved.
//

#import "CP.h"
#import "ChangeProbability.h"
#import "CPSummaryController.h"
#import "CPBehaviorController.h"
#import "CPXTController.h"
#import "CPUtilities.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *CPAcquireMSKey = @"CPAcquireMS";
NSString *CPBlockLimitKey = @"CPBlockLimit";
NSString *CPBreakPunishMSKey = @"CPBreakPunishMS";
NSString *CPChangeOriScaleKey = @"CPChangeOriScale";
NSString *CPChangeProbKey = @"CPChangeProb";
NSString *CPCueMSKey = @"CPCueMS";
NSString *CPDelayTimeMSKey = @"CPDelayTimeMS";
NSString *CPDoSoundsKey = @"CPDoSounds";
NSString *CPDoRewardMSKey = @"CPDoRewardMS";
NSString *CPDoVarRewardsKey = @"CPDoVarRewards";
NSString *CPEyeFilterKey = @"CPEyeFilter";
NSString *CPFixateKey = @"CPFixate";
NSString *CPFixateMSKey = @"CPFixateMS";
NSString *CPFixGraceMSKey = @"CPFixGraceMS";
NSString *CPFixWindowWidthDegKey = @"CPFixWindowWidthDeg";
NSString *CPIntertrialMSKey = @"CPIntertrialMS";
NSString *CPMaxOriChangeDegKey = @"CPMaxOriChangeDeg";
NSString *CPOriChangeArrayKey = @"CPOriChangeArray";
NSString *CPMinOriChangeDegKey = @"CPMinOriChangeDeg";
NSString *CPNumInstructTrialsKey = @"CPNumInstructTrials";
NSString *CPOriChangesKey = @"CPOriChanges";
NSString *CPPostTestTimeMSKey = @"CPPostTestTimeMS";
NSString *CPPrecueMSKey = @"CPPrecueMS";
NSString *CPPreSampleMSKey = @"CPPreSampleMS";
NSString *CPRespTimeMSKey = @"CPRespTimeMS";
NSString *CPRespWindowWidthDegKey = @"CPRespWindowWidthDeg";
NSString *CPRewardMSKey = @"CPRewardMS";
NSString *CPVarRewardMaxMSKey = @"CPVarRewardMaxMS";
NSString *CPVarRewardMinMSKey = @"CPVarRewardMinMS";
NSString *CPSaccadeTimeMSKey = @"CPSaccadeTimeMS";
NSString *CPSampleTimeMSKey = @"CPSampleTimeMS";
NSString *CPStartContrastPCKey = @"CPStartContrastPC";
NSString *CPStepDownPCKey = @"CPStepDownPC";
NSString *CPTaskStatusKey = @"CPTaskStatus";
NSString *CPTestTimeMSKey = @"CPTestTimeMS";
NSString *CPTooFastMSKey = @"CPTooFastMS";
NSString *CPVarRewardTCMSKey = @"CPVarRewardTCMS";

// Visual Stimulus Parameters 

NSString *CPKdlPhiDegKey = @"CPKdlPhiDeg";
NSString *CPKdlThetaDegKey = @"CPKdlThetaDeg";
NSString *CPSpatialPhaseDegKey = @"CPSpatialPhaseDeg";

// Keys for change array

NSString *CPChangeKey = @"change";
NSString *CPValidRepsKey = @"validReps";
NSString *CPInvalidRepsKey = @"invalidReps";

NSString *keyPaths[] = { @"values.CPBlockLimit", @"values.CPRespTimeMS", @"values.CPOriChanges",
    @"values.CPMinOriChangeDeg", @"values.CPMaxOriChangeDeg", @"values.CPChangeOriScale",
    @"values.CPOriChangeArray", nil};

LLDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef gaborStructDef[] = kLLGaborEventDesc;

LLDataDef blockStatusDef[] = {
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"statesPerBlock", 1, offsetof(BlockStatus, statesPerBlock)},
	{@"long",	@"currentState", 1, offsetof(BlockStatus, currentState)},
	{@"long",	@"instructsDone", 1, offsetof(BlockStatus, instructsDone)},
	{@"float",	@"changeProb", 1, offsetof(BlockStatus, changeProb)},
	{@"long",	@"numChanges", 1, offsetof(BlockStatus, numChanges)},
	{@"float",	@"changes", kMaxChanges, offsetof(BlockStatus, changes)},
	{@"long",	@"validReps", kMaxChanges, offsetof(BlockStatus, validReps)},
	{@"long",	@"validRepsDone", kMaxChanges, offsetof(BlockStatus, validRepsDone)},
	{@"long",	@"invalidReps", kMaxChanges, offsetof(BlockStatus, invalidReps)},
	{@"long",	@"invalidRepsDone", kMaxChanges, offsetof(BlockStatus, invalidRepsDone)},
	{@"long",	@"statesDoneThisBlock", 1, offsetof(BlockStatus, statesDoneThisBlock)},
	{@"long",	@"doneStates", kNumStates, offsetof(BlockStatus, doneStates)},
	{nil}};
LLDataDef stimDescDef[] = {
	{@"long",	@"attendState", 1, offsetof(StimDesc, attendState)},
	{@"long",	@"attendLoc", 1, offsetof(StimDesc, attendLoc)},
	{@"long",	@"stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
	{@"long",	@"stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
	{@"short",	@"listTypes", kStimLocs, offsetof(StimDesc, listTypes)},
	{@"long",	@"stimTypes", kStimLocs, offsetof(StimDesc, stimTypes)},
	{@"float",	@"contrasts", kStimLocs, offsetof(StimDesc, contrasts)},
	{@"float",	@"directionsDeg", kStimLocs, offsetof(StimDesc, directionsDeg)},
	{@"float",	@"centerContrast", kStimLocs, offsetof(StimDesc, centerContrast)},
	{nil}};
LLDataDef trialDescDef[] = {
	{@"boolean",@"instructTrial", 1, offsetof(TrialDesc, instructTrial)},
	{@"long",	@"rewardMS", 1, offsetof(TrialDesc, rewardMS)},
	{@"long",	@"trialCount", 1, offsetof(TrialDesc, trialCount)},
	{@"long",	@"currentState", 1, offsetof(TrialDesc, currentState)},
	{@"long",	@"relevantSide", 1, offsetof(TrialDesc, relevantSide)},
	{@"float",	@"relevantProb", 1, offsetof(TrialDesc, relevantProb)},
	{@"float",	@"changeProb", 1, offsetof(TrialDesc, changeProb)},
	{@"long",	@"probeSide", 1, offsetof(TrialDesc, probeSide)},
	{@"long",	@"changeIndex", 1, offsetof(TrialDesc, changeIndex)},
	{@"long",	@"sideChangeDeg", kStimLocs, offsetof(TrialDesc, sideChangeDeg)},
	{@"float",	@"sampleOrientation", kStimLocs, offsetof(TrialDesc, sampleOrientation)},
	{@"float",	@"testOrientation", kStimLocs, offsetof(TrialDesc, testOrientation)},
	{nil}};
	
DataAssignment eyeRXDataAssignment = {@"eyeRXData",     @"Synthetic", 2, 5.0};	
DataAssignment eyeRYDataAssignment = {@"eyeRYData",     @"Synthetic", 3, 5.0};	
DataAssignment eyeRPDataAssignment = {@"eyeRPData",     @"Synthetic", 4, 5.0};	
DataAssignment eyeLXDataAssignment = {@"eyeLXData",     @"Synthetic", 5, 5.0};	
DataAssignment eyeLYDataAssignment = {@"eyeLYData",     @"Synthetic", 6, 5.0};	
DataAssignment eyeLPDataAssignment = {@"eyeLPData",     @"Synthetic", 7, 5.0};	
DataAssignment spikeDataAssignment = {@"spikeData",     @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",       @"Synthetic", 1, 1};	
	
EventDefinition CPEvents[] = {
// recorded at start of file
	{@"gabor",				sizeof(Gabor),			{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
// timing parameters
	{@"stimDurationMS",		sizeof(long),			{@"long"}},
	{@"stimLeadMS",			sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
    {@"precueMS",		    sizeof(long),			{@"long"}},
    {@"preStimMS",		    sizeof(long),			{@"long"}},
	{@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0,
                                                        sizeof(BlockStatus), blockStatusDef}},
// declared at start of each trial
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	{@"trialCount",         sizeof(long),			{@"long"}},
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"fixWindowData", 1, 0, sizeof(FixWindowData), eyeWindowStructDef}},
	{@"relDistContrast",	sizeof(float),			{@"float"}},
// marking the course of each trial
	{@"cueOff",				0,						{@"no data"}},
	{@"cueOn",				0,						{@"no data"}},
	{@"preStimuli",			0,						{@"no data"}},
	{@"sampleStimulusOn",	0,						{@"no data"}},
	{@"sampleStimulusOff",	0,						{@"no data"}},
	{@"testStimulusOn",		0,						{@"no data"}},
	{@"testStimulusOff",	0,						{@"no data"}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"targetsOff",          0,						{@"no data"}},
	{@"targetsOn",          0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},
	{@"extendedEOT", 		sizeof(long),			{@"long"}},
	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

BlockStatus				blockStatus;
CPDigitalOut			*digitalOut = nil;
short                   keyboardDetect = -1;
NSDate                  *lastDataCollectionDate = nil;
LLTaskPlugIn			*task = nil;
LLScheduleController	*scheduler = nil;
CPStimuli				*stimuli = nil;

long xEventsPosted = 0;
long yEventsPosted = 0;
long xBytesPosted = 0;
long yBytesPosted = 0;
long xEventsReceived = 0;
long yEventsReceived = 0;
long xBytesReceived = 0;
long yBytesReceived = 0;

@implementation ChangeProbability

+ (NSInteger)version;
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

    [stimuli assignMonitorInterval];                    // frame rate might have changed
	[stimuli erase];
	
// Create on-line display windows

	
	[[controlPanel window] orderFront:self];
  
	behaviorController = [[CPBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

//	spikeController = [[CPSpikeController alloc] init];
//    [dataDoc addObserver:spikeController];

    eyeXYController = [[CPEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[CPSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[CPXTController alloc] init];
    [dataDoc addObserver:xtController];


// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents 
                                                                           countOfEventsWithDataDefs]];
	[dataDoc defineEvents:CPEvents count:(sizeof(CPEvents) / sizeof(EventDefinition))];
	

// Set up the data collector to handle our data types

	[dataController assignSampleData:eyeRXDataAssignment];
	[dataController assignSampleData:eyeRYDataAssignment];
	[dataController assignSampleData:eyeRPDataAssignment];
	[dataController assignSampleData:eyeLXDataAssignment];
	[dataController assignSampleData:eyeLYDataAssignment];
	[dataController assignSampleData:eyeLPDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];
    
    
	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.005 target:self selector:@selector(dataCollect:)
                userInfo:nil repeats:YES];
	[dataDoc addObserver:stateSystem];
    [stateSystem startWithCheckIntervalMS:5];				// Start the experiment state system	
	active = YES;
	
// Put events for start of state system
	
	[CPUtilities announceEvents];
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
    NSPoint newEyeDeg;
    float eyeFilter = [[task defaults] floatForKey:@"CPEyeFilter"];
    	
	if ((data = [dataController dataOfType:@"eyeLXData"]) != nil) {
		[dataDoc putEvent:@"eyeLXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kLeftEye].x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [dataController dataOfType:@"eyeLYData"]) != nil) {
        [dataDoc putEvent:@"eyeLYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kLeftEye].y = *(short *)([data bytes] + [data length] - sizeof(short));
		newEyeDeg = [[task eyeCalibrator] degPointFromUnitPoint:currentEyesUnits[kLeftEye] forEye:kLeftEye];
        currentEyesDeg[kLeftEye].x = newEyeDeg.x * eyeFilter + currentEyesDeg[kLeftEye].x * (1 - eyeFilter);
        currentEyesDeg[kLeftEye].y = newEyeDeg.y * eyeFilter + currentEyesDeg[kLeftEye].y * (1 - eyeFilter);
	}
	if ((data = [dataController dataOfType:@"eyeLPData"]) != nil) {
		[dataDoc putEvent:@"eyeLPData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"eyeRXData"]) != nil) {
		[dataDoc putEvent:@"eyeRXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kRightEye].x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [dataController dataOfType:@"eyeRYData"]) != nil) {
		[dataDoc putEvent:@"eyeRYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kRightEye].y = *(short *)([data bytes] + [data length] - sizeof(short));
		newEyeDeg = [[task eyeCalibrator] degPointFromUnitPoint:currentEyesUnits[kRightEye] forEye:kRightEye];
        currentEyesDeg[kRightEye].x = newEyeDeg.x * eyeFilter + currentEyesDeg[kRightEye].x * (1 - eyeFilter);
        currentEyesDeg[kRightEye].y = newEyeDeg.y * eyeFilter + currentEyesDeg[kRightEye].y * (1 - eyeFilter);
	}
	if ((data = [dataController dataOfType:@"eyeRPData"]) != nil) {
		[dataDoc putEvent:@"eyeRPData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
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
	long index;
    
    if (!active) {
		return;
	}
    [dataController setDataEnabled:[NSNumber numberWithBool:NO]];
    [stateSystem stop];
	[collectorTimer invalidate];
    [dataDoc removeObserver:stateSystem];
    [dataDoc removeObserver:behaviorController];
//    [dataDoc removeObserver:spikeController];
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
//    [spikeController close];
//    [spikeController release];
    [eyeXYController deactivate];			// requires a special call
    [eyeXYController release];
    [summaryController close];
    [summaryController release];
    [xtController close];
    [xtController release];
    [[controlPanel window] close];
    
    for (index = 0; index < kNumStates; index++) {
        [stateColors[index] release];
        stateColors[index] = nil;
    }

	active = NO;
}

- (void)dealloc;
{
	long index;
 
	while ([stateSystem running]) {
        [NSThread sleepForTimeInterval:(NSTimeInterval)0.005];
    };		// wait for state system to stop, then release it
	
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
	[taskStatus release];
    [topLevelObjects release];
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

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [[task defaults] integerForKey:CPRewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:CPDoSoundsKey]) {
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
    [CPUtilities requestReset];
}

- (void)doRewardAverage:(NSString *)averageString;
{
    [rewardAverageField setStringValue:averageString];
}

- (void)doRewardTrial:(NSString *)trialString;
{
    [rewardTrialField setStringValue:trialString];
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

- (IBAction)doStimSettings:(id)sender;
{
	[stimuli doStimSettings];
}

- (IBAction)doTargetSettings:(id)sender;
{
	[stimuli doTargetSettings];
}

#define kLeftArrowKey	123
#define kRightArrowKey	124

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise;

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
	long keyCode;
	
	if ([theEvent type] == NSKeyDown) {
//        if ([theEvent modifierFlags] & NSCommandKeyMask) {
            keyCode = [theEvent keyCode];
            if (keyCode == kLeftArrowKey || keyCode == kRightArrowKey) {
                keyboardDetect = keyCode - kLeftArrowKey;
                return YES;
            }
//        }
	}
	return NO;
}

- (BOOL)handlesEvents;
{
	return ![[task defaults] boolForKey:CPFixateKey];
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
	stimuli = [[CPStimuli alloc] init];
	digitalOut = [[CPDigitalOut alloc] init];

// Load the items in the nib

	[[NSBundle bundleForClass:[self class]] loadNibNamed:@"ChangeProbability" owner:self
                                         topLevelObjects:&topLevelObjects];
	[topLevelObjects retain];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[CPStateSystem alloc] init];
    rewardAverage = [[LLNormDist alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"CPControlPanel"];
	[[controlPanel window] setFrameUsingName:@"CPControlPanel"];
	[[controlPanel window] setTitle:@"ChangeProbability"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];

// Prepare the state colors

    stateColors[kLeftHigh] = [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.0 alpha:1.0];	// red
	stateColors[kLeftLow] = [NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.0 alpha:1.0];	// green
	stateColors[kRightHigh] = [NSColor colorWithDeviceRed:0.6 green:0.0 blue:0.8 alpha:1.0];	// blue
	stateColors[kRightLow] = [NSColor colorWithDeviceRed:0.6 green:0.0 blue:0.8 alpha:1.0];	// blue
    for (index = 0; index < kNumStates; index++) {
        [stateColors[index] retain];
    }
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"ChangeProbability";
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
	if ([key isEqualTo:CPRespTimeMSKey]) {
		longValue = [defaults integerForKey:CPRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:CPOriChangesKey] || [key isEqualTo:CPMaxOriChangeDegKey] ||
             [key isEqualTo:CPMinOriChangeDegKey] || [key isEqualTo:CPChangeOriScaleKey] ||
             [key isEqualTo:CPOriChangeArrayKey]) {
		[self updateChangeOriTable];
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
	[defaults setInteger:[taskStatus status] forKey:CPTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:CPTaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			[CPUtilities announceEvents];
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

- (CPStimuli *)stimuli;
{
	return stimuli;
}
// The change table (array) contains information about what changes will be tested and
// how often each change will be tested in the valid and invalid mode in each block

- (void)updateChangeOriTable;
{
	long index, changes, oldChanges;
	long changeScale;
	float minChange, maxChange;
	float logMinChange, logMaxChange;
	float newValue;
	NSMutableArray *changeArray;
	NSMutableDictionary *changeEntry;
    
	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.CPOriChangeArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:CPOriChangeArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:CPOriChangesKey];
    
	if (oldChanges > changes) {
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
	else if (changes > oldChanges) {
		changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       [NSNumber numberWithFloat:10.0], CPChangeKey,
                       [NSNumber numberWithLong:1], CPValidRepsKey,
                       [NSNumber numberWithLong:0], CPInvalidRepsKey,
                       nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}
	changeScale = [defaults integerForKey:CPChangeOriScaleKey];
	minChange = [defaults floatForKey:CPMinOriChangeDegKey];
	maxChange = [defaults floatForKey:CPMaxOriChangeDegKey];
	logMinChange = log(minChange);
	logMaxChange = log(maxChange);
	for (index = 0; index < changes; index++) {
        newValue = minChange;
		if (changes > 1) {
			if (changeScale == kLinear) {
				newValue = minChange + index * (maxChange - minChange) / (changes - 1);
			}
			else if (changeScale == kLogarithmic) {
				newValue = exp(logMinChange + index * (logMaxChange - logMinChange) / (changes - 1));
			}
		}
		changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
		[changeEntry setDictionary:[changeArray objectAtIndex:index]];
		[changeEntry setObject:[NSNumber numberWithFloat:newValue] forKey:CPChangeKey];
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}
	[defaults setObject:changeArray forKey:CPOriChangeArrayKey];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.CPOriChangeArray"
                                                                 options:NSKeyValueObservingOptionNew context:nil];
    [CPUtilities updateBlockStatus:&blockStatus];
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[CPUtilities requestReset];
    [stimuli updateRelevanceTextField];
}

@end
