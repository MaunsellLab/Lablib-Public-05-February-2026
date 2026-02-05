//
//  MicrostimPair.m
//  MicrostimPair
//
//  Created by John Maunsell on January 21, 2005.
//  Copyright 2005. All rights reserved.
//

#import "MSP.h"
#import "MicrostimPair.h"
#import "LLITC18PulseTrainDevice.h"
#import "MSPSummaryController.h"
#import "MSPBehaviorController.h"
#import "MSPXTController.h"
#import "UtilityFunctions.h"

// Behavioral parameters

NSString *MSPAcquireMSKey = @"MSPAcquireMS";
NSString *MSPBlankScreenKey = @"MSPBlankScreen";
NSString *MSPBlockLimitKey = @"MSPBlockLimit";
NSString *MSPBreakPunishMSKey = @"MSPBreakPunishMS";
NSString *MSPColorCuePCKey = @"MSPColorCuePC";
NSString *MSPCountBreakKey = @"MSPCountBreak";
NSString *MSPDoSoundsKey = @"MSPDoSounds";
NSString *MSPEyeFilterWeightKey = @"MSPEyeFilterWeight";
NSString *MSPFixateKey = @"MSPFixate";
NSString *MSPFixateMSKey = @"MSPFixateMS";
NSString *MSPFixGraceMSKey = @"MSPFixGraceMS";
NSString *MSPFixSpotSizeDegKey = @"MSPFixSpotSizeDeg";
NSString *MSPFixWindowWidthDegKey = @"MSPFixWindowWidthDeg";
NSString *MSPIntertrialMSKey = @"MSPIntertrialMS";
NSString *MSPIntervalProbKey = @"MSPIntervalProb";
NSString *MSPKeyResponsesKey = @"MSPKeyResponses";
NSString *MSPStimLocBiasFactorKey = @"MSPStimLocBiasFactor";
NSString *MSPNontargetContrastPCKey = @"MSPNontargetContrastPC";
NSString *MSPTaskStatusKey = @"MSPTaskStatus";
NSString *MSPRespSpotSizeDegKey = @"MSPRespSpotSizeDeg";
NSString *MSPRespTimeMSKey = @"MSPRespTimeMS";
NSString *MSPRespWindowWidthDegKey = @"MSPRespWindowWidthDeg";
NSString *MSPRespWindow0AziKey = @"MSPRespWindow0Azi";
NSString *MSPRespWindow0EleKey = @"MSPRespWindow0Ele";
NSString *MSPRespWindow1AziKey = @"MSPRespWindow1Azi";
NSString *MSPRespWindow1EleKey = @"MSPRespWindow1Ele";
NSString *MSPRewardJitterPCKey = @"MSPRewardJitterPC";
NSString *MSPRewardMSKey = @"MSPRewardMS";
NSString *MSPRewardFactorKey = @"MSPRewardFactor";
NSString *MSPSaccadeTimeMSKey = @"MSPSaccadeTimeMS";
NSString *MSPTooFastMSKey = @"MSPTooFastMS";
NSString *MSPTriesKey = @"MSPTries";

// Stimulus Parameters

NSString *MSPGapMSKey = @"MSPGapMS";
NSString *MSPIntervalMSKey = @"MSPIntervalMS";
NSString *MSPPostintervalMSKey = @"MSPPostintervalMS";
NSString *MSPPreintervalMSKey = @"MSPPreintervalMS";
NSString *MSPStimTypeKey = @"MSPStimType";

// Visual Stimulus Parameters 

NSString *MSP0ContrastFactorKey = @"MSP0ContrastFactor";
NSString *MSP0ContrastsKey = @"MSP0Contrasts";
NSString *MSP0MaxContrastKey = @"MSP0MaxContrast";

NSString *MSP1ContrastFactorKey = @"MSP1ContrastFactor";
NSString *MSP1ContrastsKey = @"MSP1Contrasts";
NSString *MSP1MaxContrastKey = @"MSP1MaxContrast";

NSString *MSP0AzimuthDegKey = @"MSP0AzimuthDeg";
NSString *MSP0ElevationDegKey = @"MSP0ElevationDeg";
NSString *MSP0KdlPhiDegKey = @"MSP0KdlPhiDeg";
NSString *MSP0KdlThetaDegKey = @"MSP0KdlThetaDeg";
NSString *MSP0DirectionDegKey = @"MSP0DirectionDeg";
NSString *MSP0RadiusDegKey = @"MSP0RadiusDeg";
NSString *MSP0SigmaDegKey = @"MSP0SigmaDeg";
NSString *MSP0SpatialFreqCPDKey = @"MSP0SpatialFreqCPD";
NSString *MSP0SpatialPhaseDegKey = @"MSP0SpatialPhaseDeg";
NSString *MSP0TemporalFreqHzKey = @"MSP0TemporalFreqHz";

NSString *MSP1AzimuthDegKey = @"MSP1AzimuthDeg";
NSString *MSP1ElevationDegKey = @"MSP1ElevationDeg";
NSString *MSP1KdlPhiDegKey = @"MSP1KdlPhiDeg";
NSString *MSP1KdlThetaDegKey = @"MSP1KdlThetaDeg";
NSString *MSP1DirectionDegKey = @"MSP1DirectionDeg";
NSString *MSP1RadiusDegKey = @"MSP1RadiusDeg";
NSString *MSP1SigmaDegKey = @"MSP1SigmaDeg";
NSString *MSP1SpatialFreqCPDKey = @"MSP1SpatialFreqCPD";
NSString *MSP1SpatialPhaseDegKey = @"MSP1SpatialPhaseDeg";
NSString *MSP1TemporalFreqHzKey = @"MSP1TemporalFreqHz";

// Background Stimulus Parameters

NSString *MSP2ContrastKey = @"MSP2Contrast";
NSString *MSP2SpatialFreqCPDKey = @"MSP2SpatialFreqCPD";
NSString *MSP2DirectionDegKey = @"MSP2DirectionDeg";

// Electrical Stimulus Parameters

NSString *MSP0CurrentsKey = @"MSP0Currents";
NSString *MSP0CurrentFactorKey = @"MSP0CurrentFactor";
NSString *MSP0DAChannelKey = @"MSP0DAChannel";
NSString *MSP0MaxCurrentKey = @"MSP0MaxCurrent";

NSString *MSP1CurrentsKey = @"MSP1Currents";
NSString *MSP1CurrentFactorKey = @"MSP1CurrentFactor";
NSString *MSP1DAChannelKey = @"MSP1DAChannel";
NSString *MSP1MaxCurrentKey = @"MSP1MaxCurrent";

NSString *MSPFrequencyHzKey = @"MSPFrequencyHz";
NSString *MSPGateBitKey = @"MSPGateBit";
NSString *MSPDoGateKey = @"MSPDoGate";
NSString *MSPPulseWidthUSKey = @"MSPPulseWidthUS";
NSString *MSPMarkerPulseBitKey = @"MSPMarkerPulseBit";
NSString *MSPDoMarkerPulsesKey = @"MSPDoMarkerPulses";
NSString *MSPUAPerVKey = @"MSPUAPerV";

NSString *keyPaths[] = {@"values.MSPTries", @"values.MSPBlockLimit", @"values.MSPResponseTimeMS", @"values.MSPGapMS",
		@"values.MSPIntervalMS", @"values.MSPPreintervalMS", @"values.MSPPostintervalMS", @"values.MSPStimType",
		@"values.MSPEyeFilterWeight",
		@"values.MSP0Contrasts", @"values.MSP0MaxContrast", @"values.MSP0ContrastFactor", @"values.MSP0Currents",
		@"values.MSP0MaxCurrent", @"values.MSP0CurrentFactor",
		@"values.MSP1Contrasts", @"values.MSP1MaxContrast", @"values.MSP1ContrastFactor", @"values.MSP1Currents",
		@"values.MSP1MaxCurrent", @"values.MSP1CurrentFactor",
		@"values.MSPUAPerV",	nil};

LLScheduleController	*scheduler = nil;
long					selectedInterval = 0L;
MSPStimuli				*stimuli = nil;
NSSound					*sound200Hz100msSq = nil;
NSSound					*sound200Hz200msSq = nil;
NSSound					*sound200Hz300msSq = nil;
NSSound					*sound200Hz400msSq = nil;
NSSound					*sound200Hz500msSq = nil;

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef stimParamsDef[] = {
	{@"long",	@"levels", 1, offsetof(StimParams, levels)},
	{@"float",	@"maxValue", 1, offsetof(StimParams, maxValue)},
	{@"float",	@"factor", 1, offsetof(StimParams, factor)},
	{nil}};
LLDataDef trialDescDef[] = {
	{@"long",	@"stimulusType", 1, offsetof(TrialDesc, stimulusType)},
	{@"long",	@"stimulusIndex", 1, offsetof(TrialDesc, stimulusIndex)},
	{@"long",	@"stimulusIndex0", 1, offsetof(TrialDesc, stimulusIndex0)},
	{@"long",	@"stimulusIndex1", 1, offsetof(TrialDesc, stimulusIndex1)},
	{@"long",	@"dominantIndex", 1, offsetof(TrialDesc, dominantIndex)},
	{@"float",	@"stimulusValue0", 1, offsetof(TrialDesc, stimulusValue0)},
	{@"float",	@"stimulusValue1", 1, offsetof(TrialDesc, stimulusValue1)},
	{@"long",	@"stimulusInterval", 1, offsetof(TrialDesc, stimulusInterval)},
	{@"float",	@"respAziDeg", 1, offsetof(TrialDesc, respAziDeg)},
	{@"float",	@"respEleDeg", 1, offsetof(TrialDesc, respEleDeg)},
	{nil}};
	
//DataAssignment eyeDataAssignment[] = {{@"eyeData",	@"Synthetic", 0, 5.0},
//									 {nil,			@"Synthetic", 1, 5.0}};
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment eyePDataAssignment = {@"eyePData",	@"Synthetic", 2, 5.0};	
DataAssignment leverDataAssignment = {@"leverData",	@"Synthetic", 0, 1};	
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
	
EventDefinition MSPEvents[] = {
// recorded at start of file
	{@"stimulusType",		sizeof(long),			{@"long"}},
	{@"contrastStimParams", sizeof(StimParams),		{@"struct", @"contrastStimParams", 2, 0, sizeof(StimParams), stimParamsDef}},
	{@"gabor0",				sizeof(Gabor),			{@"struct", @"gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"gabor1",				sizeof(Gabor),			{@"struct", @"gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"currentStimParams",  sizeof(StimParams),		{@"struct", @"currentStimParams", 2, 0, sizeof(StimParams), stimParamsDef}},
	{@"frequencyHz",		sizeof(float),			{@"float"}},
	{@"pulseWidthUS",		sizeof(long),			{@"long"}},
	{@"uAPerV",				sizeof(long),			{@"long"}},
	{@"voltageRangeV",		sizeof(float),			{@"float"}},
	{@"stimSamplePeriodUS",	sizeof(float),			{@"float"}},

// timing parameters
	{@"preIntervalMS",		sizeof(long),			{@"long"}},
	{@"intervalMS",			sizeof(long),			{@"long"}},
	{@"gapMS",				sizeof(long),			{@"long"}},
	{@"postStimuliMS",		sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
	{@"tries",				sizeof(long),			{@"long"}},
	{@"blockLimit",			sizeof(long),			{@"long"}},
	{@"blockTrialsDone",	sizeof(long),			{@"long"}},
	{@"blocksDone",			sizeof(long),			{@"long"}},
// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),	{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},
// marking the course of each trial
	{@"preStimuli",			0,						{@"no data"}},
	{@"intervalOne",		sizeof(float),			{@"float"}},
	{@"intervalOneSamples",	sizeof(short),			{@"short", @"intervalOneSamples", -1}},

	{@"gap",				0,						{@"no data"}},
	{@"intervalTwo",		sizeof(float),			{@"float"}},
	{@"intervalTwoSamples",	sizeof(short),			{@"short", @"intervalTwoSamples", -1}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"targetsOn",			0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},
	{@"juice",				sizeof(long),			{@"long"}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

LLTaskPlugIn	*task = nil;
long			stimType;
BOOL			brokeDuringStim;

@implementation MicrostimPair

+ (int)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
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
	stimTrainDevice = [[LLITC18PulseTrainDevice alloc] initWithDevice:1];
	
// Create on-line display windows

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:MSPEvents count:(sizeof(MSPEvents) / sizeof(EventDefinition))];

	[[controlPanel window] orderFront:self];
  
	behaviorController = [[MSPBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

    eyeXYController = [[MSPEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[MSPSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[MSPXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up the data collector to handle our data types

	[dataController assignSampleData:eyeXDataAssignment];
	[dataController assignSampleData:eyeYDataAssignment];
	[dataController assignSampleData:eyePDataAssignment];
	[dataController assignTimestampData:leverDataAssignment];
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];
	xFilter = [[LLFilterExp alloc] init];
	[xFilter setStepWeight:(1.0 - [defaults floatForKey:MSPEyeFilterWeightKey])];
	yFilter = [[LLFilterExp alloc] init];
	[yFilter setStepWeight:(1.0 - [defaults floatForKey:MSPEyeFilterWeightKey])];
	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:kSamplePeriodS target:self 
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

- (void)checkCurrentLimits:(BOOL)alwaysAlertUser;
{
	long stimType;
	
	if ([defaults floatForKey:MSP0MaxCurrentKey] > currentLimitUA || 
								[defaults floatForKey:MSP1MaxCurrentKey] > currentLimitUA) {
		stimType = [defaults integerForKey:MSPStimTypeKey];
		if (stimType == kElectricalStimulus && [taskStatus mode] != kTaskIdle) {
			[self setMode:kTaskIdle];
		}
		if (alwaysAlertUser || stimType == kElectricalStimulus) {
			NSRunAlertPanel(@"MicrostimPair", 
						@"The maximum current for one (or both) stimuli is more than can be produce at %d uA per V", 
						@"OK", nil, nil, [[task defaults] integerForKey:MSPUAPerVKey]);
		}
	}
}


- (float)currentLimitUA;
{
	return currentLimitUA;
}

- (void)dataCollect:(NSTimer *)timer;
{
	NSData *data;
	
	if ((data = [dataController dataOfType:@"eyeXData"]) != nil) {
		data = [xFilter filteredValues:data];
		[dataDoc putEvent:@"eyeXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [dataController dataOfType:@"eyeYData"]) != nil) {
		data = [yFilter filteredValues:data];
		[dataDoc putEvent:@"eyeYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.y = *(short *)([data bytes] + [data length] - sizeof(short));
		currentEyeDeg = [eyeCalibrator degPointFromUnitPoint:currentEyeUnits];
	}
	if ((data = [dataController dataOfType:@"eyePData"]) != nil) {
		[dataDoc putEvent:@"eyePData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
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
	[stimuli abort];
	[stimTrainDevice release];
	[collectorTimer invalidate];
	[xFilter release];
	[yFilter release];
    [dataDoc removeObserver:stateSystem];
    [dataDoc removeObserver:behaviorController];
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
		juiceMS = [[task defaults] integerForKey:MSPRewardMSKey];
	}
    total_juice_for_session_ms += juiceMS;
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	[[task dataDoc] putEvent:@"juice" withData:&juiceMS];
	if ([[task defaults] boolForKey:MSPDoSoundsKey]) {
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

#define kLeftArrowKey	123
#define kRightArrowKey	124

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise;

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
	long keyCode;
	
	if ([theEvent type] == NSKeyDown) {
		if ([theEvent modifierFlags] & NSCommandKeyMask) {
			keyCode = [theEvent keyCode];
			if (keyCode == kLeftArrowKey || keyCode == kRightArrowKey) {
				selectedInterval = keyCode - kLeftArrowKey;
				return YES;
			}
		}
	}
	return NO;
}

- (BOOL)handlesEvents;
{
	return YES;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	NSBundle *ourBundle = [NSBundle bundleForClass:[self class]];
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	[LLSystemUtil registerDefaultsFromFilePath:
			[[NSBundle bundleForClass:[self class]] pathForResource:@"UserDefaults" ofType:@"plist"] defaults:defaults];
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
				options:(NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld) context:nil];
	}
		
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[MSPStimuli alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"MicrostimPair" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[MSPStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"MSPControlPanel"];
	[[controlPanel window] setFrameUsingName:@"MSPControlPanel"];
	[[controlPanel window] setTitle:@"Microstim Pair"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
	
// Set the limits on the current
	
	[self setCurrentLimitUA:kLLITC18DAVoltageRangeV * [defaults integerForKey:MSPUAPerVKey]];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"MicrostimPair";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   THis means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	static BOOL tested = NO;
	NSString *key;
	id newValue;
	long longValue;
//	long uAPerV;
//	float maxCurrent;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:MSPTriesKey]) {
		longValue = [defaults integerForKey:MSPTriesKey];
		[dataDoc putEvent:@"tries" withData:&longValue];
	}
	else if ([key isEqualTo:MSPBlockLimitKey]) {
		longValue = [defaults integerForKey:MSPBlockLimitKey];
		[dataDoc putEvent:@"blockLimit" withData:&longValue];
	}
	else if ([key isEqualTo:MSPRespTimeMSKey]) {
		longValue = [defaults integerForKey:MSPRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:MSPGapMSKey]) {
		longValue = [defaults integerForKey:MSPGapMSKey];
		[dataDoc putEvent:@"gapMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPIntervalMSKey]) {
		longValue = [defaults integerForKey:MSPIntervalMSKey];
		[dataDoc putEvent:@"intervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPPreintervalMSKey]) {
		longValue = [defaults integerForKey:MSPPreintervalMSKey];
		[dataDoc putEvent:@"preIntervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPPostintervalMSKey]) {
		longValue = [defaults integerForKey:MSPPostintervalMSKey];
		[dataDoc putEvent:@"postStimuliMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPStimTypeKey]) {
		longValue = [defaults integerForKey:MSPStimTypeKey];
		[dataDoc putEvent:@"stimulusType" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPEyeFilterWeightKey]) {
		[xFilter setStepWeight:(1.0 - [defaults floatForKey:MSPEyeFilterWeightKey])];
		[yFilter setStepWeight:(1.0 - [defaults floatForKey:MSPEyeFilterWeightKey])];
	}
	else if ([key isEqualTo:MSP0ContrastFactorKey] || 
			[key isEqualTo:MSP0MaxContrastKey] ||
			[key isEqualTo:MSP0ContrastsKey] ||
			[key isEqualTo:MSP1ContrastFactorKey] || 
			[key isEqualTo:MSP1MaxContrastKey] ||
			 [key isEqualTo:MSP1ContrastsKey]) {
		[dataDoc putEvent:@"contrastStimParams" withData:getStimParams(kVisualStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:MSP0CurrentFactorKey] || [key isEqualTo:MSP0MaxCurrentKey] ||
			 [key isEqualTo:MSP0CurrentsKey]) {
//		maxCurrent = [defaults floatForKey:MSP0MaxCurrentKey];
//		uAPerV = [defaults integerForKey:MSPUAPerVKey];
/*		if (maxCurrent > uAPerV * kLLITC18DAVoltageRangeV) {
			NSRunAlertPanel(@"StimulusSettings", 
							@"%.0f is more current than can be produced at %d uA per V", @"OK", nil, nil,
							maxCurrent, uAPerV);
			[[NSUserDefaultsController sharedUserDefaultsController] 
					removeObserver:self forKeyPath:@"values.MSP0MaxCurrent"];
			[defaults setFloat:(uAPerV * kLLITC18DAVoltageRangeV)  forKey:MSP0MaxCurrentKey];
			[[NSUserDefaultsController sharedUserDefaultsController] 
							addObserver:self forKeyPath:@"values.MSP0MaxCurrent"
							options:(NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld) context:nil];
		} */
		[dataDoc putEvent:@"currentStimParams" withData:getStimParams(kElectricalStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:MSP1CurrentFactorKey] || [key isEqualTo:MSP1MaxCurrentKey] || 
			 [key isEqualTo:MSP1CurrentsKey]) {
/*		if ([key isEqualTo:MSP1MaxCurrentKey]) {
			maxCurrent = [defaults floatForKey:MSP1MaxCurrentKey];
			uAPerV = [defaults integerForKey:MSPUAPerVKey];
			if (maxCurrent > uAPerV * kLLITC18DAVoltageRangeV) {
				NSRunAlertPanel(@"StimulusSettings", 
								@"%.0f is more current than can be produced at %d uA per V", @"OK", nil, nil,
								maxCurrent, uAPerV);
				[[NSUserDefaultsController sharedUserDefaultsController] 
						removeObserver:self forKeyPath:@"values.MSP1MaxCurrent"];
				[defaults setFloat:(uAPerV * kLLITC18DAVoltageRangeV)  forKey:MSP1MaxCurrentKey];
				[[NSUserDefaultsController sharedUserDefaultsController] 
							addObserver:self forKeyPath:@"values.MSP1MaxCurrent"
							options:(NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld) context:nil];
			}
		} */
		[dataDoc putEvent:@"currentStimParams" withData:getStimParams(kElectricalStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:MSPUAPerVKey]) {
		[self setCurrentLimitUA:kLLITC18DAVoltageRangeV * [defaults integerForKey:MSPUAPerVKey]];
		[self checkCurrentLimits:YES];
	}
}

- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 1280;
	displayMode.heightPix = 1024;
	displayMode.pixelBits = 32;
	displayMode.frameRateHz = 75;
	return displayMode;
}

// We must use this approach so that the binding to currentLimitUA (max value for dialog entries) will work

- (void)setCurrentLimitUA:(float)newLimit;
{
	currentLimitUA = newLimit;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:MSPTaskStatusKey];
	[controlPanel setTaskMode:[taskStatus mode]];
	[dataDoc putEvent:@"taskMode" withData:&newMode];
	switch ([taskStatus mode]) {
	case kTaskRunning:
	case kTaskStopping:
			[self checkCurrentLimits:NO];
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
		[defaults setInteger:[taskStatus status] forKey:MSPTaskStatusKey];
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

- (MSPStimuli *)stimuli;
{
	return stimuli;
}
@end
