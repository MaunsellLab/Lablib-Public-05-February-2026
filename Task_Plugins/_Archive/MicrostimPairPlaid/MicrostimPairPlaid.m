//
//  MicrostimPair.m
//  MicrostimPair
//
//  Created by John Maunsell on January 21, 2005.
//  Copyright 2005. All rights reserved.
//

#import "MSPP.h"
#import "MicrostimPairPlaid.h"
#import "LLITC18PulseTrainDevice.h"
#import "MSPPSummaryController.h"
#import "MSPPBehaviorController.h"
#import "MSPPXTController.h"
#import "UtilityFunctions.h"

// Behavioral parameters

NSString *MSPPAcquireMSKey = @"MSPPAcquireMS";
NSString *MSPPBlankScreenKey = @"MSPPBlankScreen";
NSString *MSPPBlockLimitKey = @"MSPPBlockLimit";
NSString *MSPPBreakPunishMSKey = @"MSPPBreakPunishMS";
NSString *MSPPColorCuePCKey = @"MSPPColorCuePC";
NSString *MSPPCountBreakKey = @"MSPPCountBreak";
NSString *MSPPDoSoundsKey = @"MSPPDoSounds";
NSString *MSPPEyeFilterWeightKey = @"MSPPEyeFilterWeight";
NSString *MSPPFixateKey = @"MSPPFixate";
NSString *MSPPFixateMSKey = @"MSPPFixateMS";
NSString *MSPPFixGraceMSKey = @"MSPPFixGraceMS";
NSString *MSPPFixSpotSizeDegKey = @"MSPPFixSpotSizeDeg";
NSString *MSPPFixWindowWidthDegKey = @"MSPPFixWindowWidthDeg";
NSString *MSPPIntertrialMSKey = @"MSPPIntertrialMS";
NSString *MSPPIntervalProbKey = @"MSPPIntervalProb";
NSString *MSPPKeyResponsesKey = @"MSPPKeyResponses";
NSString *MSPPStimLocBiasFactorKey = @"MSPPStimLocBiasFactor";
NSString *MSPPNontargetContrastPCKey = @"MSPPNontargetContrastPC";
NSString *MSPPTaskStatusKey = @"MSPPTaskStatus";
NSString *MSPPRespSpotSizeDegKey = @"MSPPRespSpotSizeDeg";
NSString *MSPPRespTimeMSKey = @"MSPPRespTimeMS";
NSString *MSPPRespWindowWidthDegKey = @"MSPPRespWindowWidthDeg";
NSString *MSPPRespWindow0AziKey = @"MSPPRespWindow0Azi";
NSString *MSPPRespWindow0EleKey = @"MSPPRespWindow0Ele";
NSString *MSPPRespWindow1AziKey = @"MSPPRespWindow1Azi";
NSString *MSPPRespWindow1EleKey = @"MSPPRespWindow1Ele";
NSString *MSPPRewardJitterPCKey = @"MSPPRewardJitterPC";
NSString *MSPPRewardMSKey = @"MSPPRewardMS";
NSString *MSPPRewardFactorKey = @"MSPPRewardFactor";
NSString *MSPPSaccadeTimeMSKey = @"MSPPSaccadeTimeMS";
NSString *MSPPTooFastMSKey = @"MSPPTooFastMS";
NSString *MSPPTriesKey = @"MSPPTries";

// Stimulus Parameters

NSString *MSPPGapMSKey = @"MSPPGapMS";
NSString *MSPPIntervalMSKey = @"MSPPIntervalMS";
NSString *MSPPPostintervalMSKey = @"MSPPPostintervalMS";
NSString *MSPPPreintervalMSKey = @"MSPPPreintervalMS";
NSString *MSPPStimTypeKey = @"MSPPStimType";

// Visual Stimulus Parameters 

NSString *MSPP0ContrastFactorKey = @"MSPP0ContrastFactor";
NSString *MSPP0ContrastsKey = @"MSPP0Contrasts";
NSString *MSPP0MaxContrastKey = @"MSPP0MaxContrast";

NSString *MSPP1ContrastFactorKey = @"MSPP1ContrastFactor";
NSString *MSPP1ContrastsKey = @"MSPP1Contrasts";
NSString *MSPP1MaxContrastKey = @"MSPP1MaxContrast";

NSString *MSPP0AzimuthDegKey = @"MSPP0AzimuthDeg";
NSString *MSPP0ElevationDegKey = @"MSPP0ElevationDeg";
NSString *MSPP0KdlPhiDegKey = @"MSPP0KdlPhiDeg";
NSString *MSPP0KdlThetaDegKey = @"MSPP0KdlThetaDeg";
NSString *MSPP0DirectionDegKey = @"MSPP0DirectionDeg";
NSString *MSPP0RadiusDegKey = @"MSPP0RadiusDeg";
NSString *MSPP0SigmaDegKey = @"MSPP0SigmaDeg";
NSString *MSPP0SpatialFreqCPDKey = @"MSPP0SpatialFreqCPD";
NSString *MSPP0SpatialPhaseDegKey = @"MSPP0SpatialPhaseDeg";
NSString *MSPP0TemporalFreqHzKey = @"MSPP0TemporalFreqHz";

NSString *MSPP1AzimuthDegKey = @"MSPP1AzimuthDeg";
NSString *MSPP1ElevationDegKey = @"MSPP1ElevationDeg";
NSString *MSPP1KdlPhiDegKey = @"MSPP1KdlPhiDeg";
NSString *MSPP1KdlThetaDegKey = @"MSPP1KdlThetaDeg";
NSString *MSPP1DirectionDegKey = @"MSPP1DirectionDeg";
NSString *MSPP1RadiusDegKey = @"MSPP1RadiusDeg";
NSString *MSPP1SigmaDegKey = @"MSPP1SigmaDeg";
NSString *MSPP1SpatialFreqCPDKey = @"MSPP1SpatialFreqCPD";
NSString *MSPP1SpatialPhaseDegKey = @"MSPP1SpatialPhaseDeg";
NSString *MSPP1TemporalFreqHzKey = @"MSPP1TemporalFreqHz";

// Background Stimulus Parameters

NSString *MSPP2ContrastKey = @"MSPP2Contrast";
NSString *MSPP2DirectionDegKey = @"MSPP2DirectionDeg";
NSString *MSPP2SpatialFreqCPDKey = @"MSPP2SpatialFreqCPD";
NSString *MSPP2TemporalFreqHzKey = @"MSPP2TemporalFreqHz";

// Electrical Stimulus Parameters

NSString *MSPP0CurrentsKey = @"MSPP0Currents";
NSString *MSPP0CurrentFactorKey = @"MSPP0CurrentFactor";
NSString *MSPP0DAChannelKey = @"MSPP0DAChannel";
NSString *MSPP0MaxCurrentKey = @"MSPP0MaxCurrent";

NSString *MSPP1CurrentsKey = @"MSPP1Currents";
NSString *MSPP1CurrentFactorKey = @"MSPP1CurrentFactor";
NSString *MSPP1DAChannelKey = @"MSPP1DAChannel";
NSString *MSPP1MaxCurrentKey = @"MSPP1MaxCurrent";

NSString *MSPPFrequencyHzKey = @"MSPPFrequencyHz";
NSString *MSPPGateBitKey = @"MSPPGateBit";
NSString *MSPPDoGateKey = @"MSPPDoGate";
NSString *MSPPPulseWidthUSKey = @"MSPPPulseWidthUS";
NSString *MSPPMarkerPulseBitKey = @"MSPPMarkerPulseBit";
NSString *MSPPDoMarkerPulsesKey = @"MSPPDoMarkerPulses";
NSString *MSPPUAPerVKey = @"MSPPUAPerV";

NSString *keyPaths[] = {@"values.MSPPTries", @"values.MSPPBlockLimit", @"values.MSPPResponseTimeMS", @"values.MSPPGapMS",
		@"values.MSPPIntervalMS", @"values.MSPPPreintervalMS", @"values.MSPPPostintervalMS", @"values.MSPPStimType",
		@"values.MSPPEyeFilterWeight",
		@"values.MSPP0Contrasts", @"values.MSPP0MaxContrast", @"values.MSPP0ContrastFactor", @"values.MSPP0Currents",
		@"values.MSPP0MaxCurrent", @"values.MSPP0CurrentFactor",
		@"values.MSPP1Contrasts", @"values.MSPP1MaxContrast", @"values.MSPP1ContrastFactor", @"values.MSPP1Currents",
		@"values.MSPP1MaxCurrent", @"values.MSPP1CurrentFactor",
		@"values.MSPPUAPerV",	nil};

MSPPDigitalOut			*digitalOut = nil;

LLScheduleController	*scheduler = nil;
long					selectedInterval = 0L;
MSPPStimuli				*stimuli = nil;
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
	{@"long",	@"trialNumber", 1, offsetof(TrialDesc, trialNumber)},
	{nil}};
	
//DataAssignment eyeDataAssignment[] = {{@"eyeData",	@"Synthetic", 0, 5.0},
//									 {nil,			@"Synthetic", 1, 5.0}};
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment eyePDataAssignment = {@"eyePData",	@"Synthetic", 2, 5.0};	
DataAssignment leverDataAssignment = {@"leverData",	@"Synthetic", 0, 1};	
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
	
EventDefinition MSPPEvents[] = {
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

@implementation MicrostimPairPlaid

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
	[dataDoc defineEvents:MSPPEvents count:(sizeof(MSPPEvents) / sizeof(EventDefinition))];

	[[controlPanel window] orderFront:self];
  
	behaviorController = [[MSPPBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

    eyeXYController = [[MSPPEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[MSPPSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[MSPPXTController alloc] init];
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
	[xFilter setStepWeight:(1.0 - [defaults floatForKey:MSPPEyeFilterWeightKey])];
	yFilter = [[LLFilterExp alloc] init];
	[yFilter setStepWeight:(1.0 - [defaults floatForKey:MSPPEyeFilterWeightKey])];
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
	
	if ([defaults floatForKey:MSPP0MaxCurrentKey] > currentLimitUA || 
								[defaults floatForKey:MSPP1MaxCurrentKey] > currentLimitUA) {
		stimType = [defaults integerForKey:MSPPStimTypeKey];
		if (stimType == kElectricalStimulus && [taskStatus mode] != kTaskIdle) {
			[self setMode:kTaskIdle];
		}
		if (alwaysAlertUser || stimType == kElectricalStimulus) {
			NSRunAlertPanel(@"MicrostimPair", 
						@"The maximum current for one (or both) stimuli is more than can be produce at %d uA per V", 
						@"OK", nil, nil, [[task defaults] integerForKey:MSPPUAPerVKey]);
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
		juiceMS = [[task defaults] integerForKey:MSPPRewardMSKey];
	}
    total_juice_for_session_ms += juiceMS;
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	[[task dataDoc] putEvent:@"juice" withData:&juiceMS];
	if ([[task defaults] boolForKey:MSPPDoSoundsKey]) {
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
	stimuli = [[MSPPStimuli alloc] init];
	digitalOut = [[MSPPDigitalOut alloc] init];
	
// Load the items in the nib

	[NSBundle loadNibNamed:@"MicrostimPairPlaid" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[MSPPStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"MSPPControlPanel"];
	[[controlPanel window] setFrameUsingName:@"MSPPControlPanel"];
	[[controlPanel window] setTitle:@"Microstim Pair"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
	
// Set the limits on the current
	
	[self setCurrentLimitUA:kLLITC18DAVoltageRangeV * [defaults integerForKey:MSPPUAPerVKey]];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"MicrostimPairPlaid";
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
	if ([key isEqualTo:MSPPTriesKey]) {
		longValue = [defaults integerForKey:MSPPTriesKey];
		[dataDoc putEvent:@"tries" withData:&longValue];
	}
	else if ([key isEqualTo:MSPPBlockLimitKey]) {
		longValue = [defaults integerForKey:MSPPBlockLimitKey];
		[dataDoc putEvent:@"blockLimit" withData:&longValue];
	}
	else if ([key isEqualTo:MSPPRespTimeMSKey]) {
		longValue = [defaults integerForKey:MSPPRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:MSPPGapMSKey]) {
		longValue = [defaults integerForKey:MSPPGapMSKey];
		[dataDoc putEvent:@"gapMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPPIntervalMSKey]) {
		longValue = [defaults integerForKey:MSPPIntervalMSKey];
		[dataDoc putEvent:@"intervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPPPreintervalMSKey]) {
		longValue = [defaults integerForKey:MSPPPreintervalMSKey];
		[dataDoc putEvent:@"preIntervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPPPostintervalMSKey]) {
		longValue = [defaults integerForKey:MSPPPostintervalMSKey];
		[dataDoc putEvent:@"postStimuliMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPPStimTypeKey]) {
		longValue = [defaults integerForKey:MSPPStimTypeKey];
		[dataDoc putEvent:@"stimulusType" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPPEyeFilterWeightKey]) {
		[xFilter setStepWeight:(1.0 - [defaults floatForKey:MSPPEyeFilterWeightKey])];
		[yFilter setStepWeight:(1.0 - [defaults floatForKey:MSPPEyeFilterWeightKey])];
	}
	else if ([key isEqualTo:MSPP0ContrastFactorKey] || 
			[key isEqualTo:MSPP0MaxContrastKey] ||
			[key isEqualTo:MSPP0ContrastsKey] ||
			[key isEqualTo:MSPP1ContrastFactorKey] || 
			[key isEqualTo:MSPP1MaxContrastKey] ||
			 [key isEqualTo:MSPP1ContrastsKey]) {
		[dataDoc putEvent:@"contrastStimParams" withData:getStimParams(kVisualStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:MSPP0CurrentFactorKey] || [key isEqualTo:MSPP0MaxCurrentKey] ||
			 [key isEqualTo:MSPP0CurrentsKey]) {
//		maxCurrent = [defaults floatForKey:MSPP0MaxCurrentKey];
//		uAPerV = [defaults integerForKey:MSPPUAPerVKey];
/*		if (maxCurrent > uAPerV * kLLITC18DAVoltageRangeV) {
			NSRunAlertPanel(@"StimulusSettings", 
							@"%.0f is more current than can be produced at %d uA per V", @"OK", nil, nil,
							maxCurrent, uAPerV);
			[[NSUserDefaultsController sharedUserDefaultsController] 
					removeObserver:self forKeyPath:@"values.MSPP0MaxCurrent"];
			[defaults setFloat:(uAPerV * kLLITC18DAVoltageRangeV)  forKey:MSPP0MaxCurrentKey];
			[[NSUserDefaultsController sharedUserDefaultsController] 
							addObserver:self forKeyPath:@"values.MSPP0MaxCurrent"
							options:(NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld) context:nil];
		} */
		[dataDoc putEvent:@"currentStimParams" withData:getStimParams(kElectricalStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:MSPP1CurrentFactorKey] || [key isEqualTo:MSPP1MaxCurrentKey] || 
			 [key isEqualTo:MSPP1CurrentsKey]) {
/*		if ([key isEqualTo:MSPP1MaxCurrentKey]) {
			maxCurrent = [defaults floatForKey:MSPP1MaxCurrentKey];
			uAPerV = [defaults integerForKey:MSPPUAPerVKey];
			if (maxCurrent > uAPerV * kLLITC18DAVoltageRangeV) {
				NSRunAlertPanel(@"StimulusSettings", 
								@"%.0f is more current than can be produced at %d uA per V", @"OK", nil, nil,
								maxCurrent, uAPerV);
				[[NSUserDefaultsController sharedUserDefaultsController] 
						removeObserver:self forKeyPath:@"values.MSPP1MaxCurrent"];
				[defaults setFloat:(uAPerV * kLLITC18DAVoltageRangeV)  forKey:MSPP1MaxCurrentKey];
				[[NSUserDefaultsController sharedUserDefaultsController] 
							addObserver:self forKeyPath:@"values.MSPP1MaxCurrent"
							options:(NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld) context:nil];
			}
		} */
		[dataDoc putEvent:@"currentStimParams" withData:getStimParams(kElectricalStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:MSPPUAPerVKey]) {
		[self setCurrentLimitUA:kLLITC18DAVoltageRangeV * [defaults integerForKey:MSPPUAPerVKey]];
		[self checkCurrentLimits:YES];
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

// We must use this approach so that the binding to currentLimitUA (max value for dialog entries) will work

- (void)setCurrentLimitUA:(float)newLimit;
{
	currentLimitUA = newLimit;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:MSPPTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:MSPPTaskStatusKey];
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

- (MSPPStimuli *)stimuli;
{
	return stimuli;
}
@end
