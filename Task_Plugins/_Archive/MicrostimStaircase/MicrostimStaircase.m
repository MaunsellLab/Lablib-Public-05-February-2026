//
//  MicrostimStaircase.m
//  MicrostimStaircase
//
//  Created by John Maunsell on January 21, 2005.
//  Copyright 2005. All rights reserved.
//

#import "MSS.h"
#import "MicrostimStaircase.h"
#import "LLITC18StimTrainDevice.h"
#import "MSSSummaryController.h"
#import "MSSBehaviorController.h"
#import "MSSXTController.h"
#import "UtilityFunctions.h"

// Behavioral parameters

NSString *MSSAcquireMSKey = @"MSSAcquireMS";
NSString *MSSBlankScreenKey = @"MSSBlankScreen";
NSString *MSSBlockLimitKey = @"MSSBlockLimit";
NSString *MSSBreakPunishMSKey = @"MSSBreakPunishMS";
NSString *MSSCountBreakKey = @"MSSCountBreak";
NSString *MSSDoSoundsKey = @"MSSDoSounds";
NSString *MSSFixateKey = @"MSSFixate";
NSString *MSSFixateMSKey = @"MSSFixateMS";
NSString *MSSFixGraceMSKey = @"MSSFixGraceMS";
NSString *MSSFixSpotSizeDegKey = @"MSSFixSpotSizeDeg";
NSString *MSSFixWindowWidthDegKey = @"MSSFixWindowWidthDeg";
NSString *MSSIntertrialMSKey = @"MSSIntertrialMS";
NSString *MSSNontargetContrastPCKey = @"MSSNontargetContrastPC";
NSString *MSSTaskStatusKey = @"MSSTaskStatus";
NSString *MSSRespSpotSizeDegKey = @"MSSRespSpotSizeDeg";
NSString *MSSRespTimeMSKey = @"MSSRespTimeMS";
NSString *MSSRespWindowWidthDegKey = @"MSSRespWindowWidthDeg";
NSString *MSSRespWindow0AziKey = @"MSSRespWindow0Azi";
NSString *MSSRespWindow0EleKey = @"MSSRespWindow0Ele";
NSString *MSSRespWindow1AziKey = @"MSSRespWindow1Azi";
NSString *MSSRespWindow1EleKey = @"MSSRespWindow1Ele";
NSString *MSSRewardMSKey = @"MSSRewardMS";
NSString *MSSRewardJitterPCKey = @"MSSRewardJitterPC";
NSString *MSSSaccadeTimeMSKey = @"MSSSaccadeTimeMS";
NSString *MSSTooFastMSKey = @"MSSTooFastMS";
NSString *MSSTriesKey = @"MSSTries";

// Staircase settings dialog

NSString *MSSTestJitterPCKey = @"MSSTestJitterPC";
NSString *MSSThresholdGuessKey = @"MSSThresholdGuess";
NSString *MSSTrialLimitKey = @"MSSTrialLimit";

// Stimulus Parameters

NSString *MSSGapMSKey= @"MSSGapMS";
NSString *MSSIntervalMSKey= @"MSSIntervalMS";
NSString *MSSPostintervalMSKey= @"MSSPostintervalMS";
NSString *MSSPreintervalMSKey= @"MSSPreintervalMS";
NSString *MSSStimTypeKey = @"MSSStimType";

// Visual Stimulus Parameters 

NSString *MSSMaxContrastKey = @"MSSMaxContrast";
NSString *MSSMinContrastKey = @"MSSMinContrast";
NSString *MSSBackgroundIndexKey = @"MSSBackgroundIndex";

NSString *MSSAzimuthDegKey = @"MSSAzimuthDeg";
NSString *MSSElevationDegKey = @"MSSElevationDeg";
NSString *MSSKdlPhiDegKey = @"MSSKdlPhiDeg";
NSString *MSSKdlThetaDegKey = @"MSSKdlThetaDeg";
NSString *MSSDirectionDegKey = @"MSSDirectionDeg";
NSString *MSSRadiusDegKey = @"MSSRadiusDeg";
NSString *MSSSigmaDegKey = @"MSSSigmaDeg";
NSString *MSSSpatialFreqCPDKey = @"MSSSpatialFreqCPD";
NSString *MSSSpatialPhaseDegKey = @"MSSSpatialPhaseDeg";
NSString *MSSTemporalFreqHzKey = @"MSSTemporalFreqHz";

// Electrical Stimulus Parameters

NSString *MSSDAChannelKey = @"MSSDAChannel";
NSString *MSSFrequencyHzKey = @"MSSFrequencyHz";
NSString *MSSGateBitKey = @"MSSGateBit";
NSString *MSSDoGateKey = @"MSSDoGate";
NSString *MSSPulseWidthUSKey = @"MSSPulseWidthUS";
NSString *MSSMarkerPulseBitKey = @"MSSMarkerPulseBit";
NSString *MSSDoMarkerPulsesKey = @"MSSDoMarkerPulses";
NSString *MSSMaxCurrentKey = @"MSSMaxCurrent";
NSString *MSSMinCurrentKey = @"MSSMinCurrent";
NSString *MSSUAPerVKey = @"MSSUAPerV";

NSString *keyPaths[] = {@"values.MSSTries", @"values.MSSTrialLimit", @"values.MSSResponseTimeMS", @"values.MSSGapMS",
					@"values.MSSIntervalMS", @"values.MSSPreintervalMS", @"values.MSSPostintervalMS", @"values.MSSStimType",
					@"values.MSSMaxContrast", @"values.MSSMinContrast", 
					@"values.MSSMaxCurrent", @"values.MSSMinCurrent", 
					nil};

LLScheduleController	*scheduler = nil;
MSSStimuli				*stimuli = nil;
NSSound					*sound200Hz100msSq = nil;
NSSound					*sound200Hz200msSq = nil;
NSSound					*sound200Hz300msSq = nil;
NSSound					*sound200Hz400msSq = nil;
NSSound					*sound200Hz500msSq = nil;

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef trialDescDef[] = {
	{@"long",	@"stimulusType", 1, offsetof(TrialDesc, stimulusType)},
	{@"long",	@"stimulusIndex", 1, offsetof(TrialDesc, stimulusIndex)},
	{@"float",	@"stimulusValue", 1, offsetof(TrialDesc, stimulusValue)},
	{@"long",	@"stimulusInterval", 1, offsetof(TrialDesc, stimulusInterval)},
	{@"float",	@"respAziDeg", 1, offsetof(TrialDesc, respAziDeg)},
	{@"float",	@"respEleDeg", 1, offsetof(TrialDesc, respEleDeg)},
	{nil}};
LLDataDef questResultsDef[] = {
	{@"long",	@"trials", 1, offsetof(QuestResults, trials)},
	{@"float",	@"threshold", 1, offsetof(QuestResults, threshold)},
	{@"float",	@"confidenceInterval", 1, offsetof(QuestResults, confidenceInterval)},
	{nil}};

//DataAssignment eyeDataAssignment[] = {{@"eyeData",	@"Synthetic", 0, 5.0},
//									 {nil,			@"Synthetic", 1, 5.0}};
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment leverDataAssignment = {@"leverData",	@"Synthetic", 0, 1};	
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
	
EventDefinition MSSEvents[] = {
// recorded at start of file
	{@"stimulusType",		sizeof(long),			{@"long"}},
	{@"maxContrast",		sizeof(float),			{@"float"}},
	{@"minContrast",		sizeof(float),			{@"float"}},
	{@"maxCurrent",			sizeof(float),			{@"float"}},
	{@"minCurrent",			sizeof(float),			{@"float"}},
	{@"gabor",				sizeof(Gabor),			{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"frequencyHz",		sizeof(float),			{@"float"}},
	{@"pulseWidthUS",		sizeof(long),			{@"long"}},
	{@"uAPerV",				sizeof(long),			{@"long"}},
	{@"voltageRangeV",		sizeof(float),			{@"float"}},
// timing parameters
	{@"preIntervalMS",		sizeof(long),			{@"long"}},
	{@"intervalMS",			sizeof(long),			{@"long"}},
	{@"gapMS",				sizeof(long),			{@"long"}},
	{@"postStimuliMS",		sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
	{@"tries",				sizeof(long),			{@"long"}},
	{@"trialLimit",			sizeof(long),			{@"long"}},

// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),	{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},
// marking the course of each trial
	{@"preStimuli",			0,						{@"no data"}},
	{@"intervalOne",		sizeof(float),			{@"float"}},
	{@"gap",				0,						{@"no data"}},
	{@"intervalTwo",		sizeof(float),			{@"float"}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"targetsOn",			0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},
	{@"questResults",		sizeof(QuestResults),	{@"struct", @"questResults", 1, 0, sizeof(QuestResults), questResultsDef}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

LLTaskPlugIn	*task = nil;
long			stimType;
BOOL			brokeDuringStim;
BOOL            resetFlag;
id<LLStimTrainDevice>        stimTrainDevice;            // Device for electrical stimulation

@implementation MicrostimStaircase

+ (long)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
	NSMenu *mainMenu;
	
	if (self.active) {
		return;
	}

// Insert Actions and Settings menus into menu bar
	 
	mainMenu = [NSApp mainMenu];
	[mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	[mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	
// Erase the stimulus display

	[stimuli erase];
	stimTrainDevice = [[LLITC18StimTrainDevice alloc] initWithDevice:1];
	
// Create on-line display windows

	[self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[self.dataDoc defineEvents:MSSEvents count:(sizeof(MSSEvents) / sizeof(EventDefinition))];

	[[controlPanel window] orderFront:self];
  
	behaviorController = [[MSSBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    eyeXYController = [[MSSEyeXYController alloc] init];
    [self.dataDoc addObserver:eyeXYController];

    summaryController = [[MSSSummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];
 
	xtController = [[MSSXTController alloc] init];
    [self.dataDoc addObserver:xtController];

// Set up the data collector to handle our data types

	[self.dataController assignSampleData:eyeXDataAssignment];
	[self.dataController assignSampleData:eyeYDataAssignment];
	[self.dataController assignTimestampData:leverDataAssignment];
	[self.dataController assignTimestampData:VBLDataAssignment];
	[self.dataController assignTimestampData:spikeDataAssignment];
	[self.dataController assignDigitalInputDevice:@"Synthetic"];
	[self.dataController assignDigitalOutputDevice:@"Synthetic"];
	self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:kSamplePeriodS target:self
			selector:@selector(dataCollect:) userInfo:nil repeats:YES];
	[self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];				// Start the experiment state system
	
	self.active = YES;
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
	
	if ((data = [self.dataController dataOfType:@"eyeXData"]) != nil) {
		[self.dataDoc putEvent:@"eyeXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [self.dataController dataOfType:@"eyeYData"]) != nil) {
		[self.dataDoc putEvent:@"eyeYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.y = *(short *)([data bytes] + [data length] - sizeof(short));
		self.currentEyeDeg = [self.eyeCalibrator degPointFromUnitPoint:currentEyeUnits];
	}
	if ((data = [self.dataController dataOfType:@"VBLData"]) != nil) {
		[self.dataDoc putEvent:@"VBLData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [self.dataController dataOfType:@"spikeData"]) != nil) {
		[self.dataDoc putEvent:@"spikeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
}
	
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
	if (!self.active) {
		return;
	}
    [self.dataController setDataEnabled:@NO];
    [self.stateSystem stop];
	[stimTrainDevice release];
	[self.collectorTimer invalidate];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc removeObserver:xtController];
	[self.dataDoc clearEventDefinitions];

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
	
	self.active = NO;
}

- (void)dealloc;
{
	long index;
 
	while ([self.stateSystem running]) {};		// wait for state system to stop, then release it
	
	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
	}
	[[NSNotificationCenter defaultCenter] removeObserver:self]; 

    [self.dataDoc removeObserver:self.stateSystem];
    [self.stateSystem release];
	
	[actionsMenuItem release];
	[settingsMenuItem release];
	[scheduler release];
	[stimuli release];
	[controlPanel release];
	[taskStatus dealloc];
    [topLevelObjects release];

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
    SEL selector = NSSelectorFromString(@"juiceMS");

	if ([sender respondsToSelector:selector]) {
		juiceMS = (long)[sender performSelector:selector];
	}
	else {
		juiceMS = [self.defaults integerForKey:MSSRewardMSKey];
	}
	[self.dataController digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([self.defaults boolForKey:MSSDoSoundsKey]) {
		juiceSound = [NSSound soundNamed:@"Correct"];
		if ([juiceSound isPlaying]) {   // won't play again if it's still playing
			[juiceSound stop];
		}
		[juiceSound play];			// play juice sound
	}
}

- (void)doJuiceOff;
{
	[self.dataController digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
    requestReset();
}

- (IBAction)doRFMap:(id)sender;
{
    SEL selector = NSSelectorFromString(@"switchToTaskWithName:");

    [self.host performSelector:selector withObject:@"RFMap"];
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
// self.defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
//    NSBundle *ourBundle = [NSBundle bundleForClass:[self class]];

	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to self.defaults

	[LLSystemUtil registerDefaultsFromFilePath:
			[[NSBundle bundleForClass:[self class]] pathForResource:@"UserDefaults" ofType:@"plist"] defaults:self.defaults];
//    sound200Hz100msSq = [[NSSound alloc]
//            initWithContentsOfFile:[ourBundle pathForResource:@"200Hz100msSq" ofType:@"aiff"]
//            byReference:YES];
//    sound200Hz200msSq = [[NSSound alloc]
//            initWithContentsOfFile:[ourBundle pathForResource:@"200Hz200msSq" ofType:@"aiff"]
//            byReference:YES];
//    sound200Hz300msSq = [[NSSound alloc]
//            initWithContentsOfFile:[ourBundle pathForResource:@"200Hz300msSq" ofType:@"aiff"]
//            byReference:YES];
//    sound200Hz400msSq = [[NSSound alloc]
//            initWithContentsOfFile:[ourBundle pathForResource:@"200Hz400msSq" ofType:@"aiff"]
//            byReference:YES];
//    sound200Hz500msSq = [[NSSound alloc]
//            initWithContentsOfFile:[ourBundle pathForResource:@"200Hz500msSq" ofType:@"aiff"]
//            byReference:YES];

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
// to set the mode, because the value in self.defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[MSSStimuli alloc] init];

// Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"MicrostimStaircase" owner:self
                                         topLevelObjects:&topLevelObjects];
    [topLevelObjects retain];

// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	self.stateSystem = [[MSSStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"MSSControlPanel"];
	[[controlPanel window] setFrameUsingName:@"MSSControlPanel"];
	[[controlPanel window] setTitle:@"Microstim Staircase"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"Microstim Staircase";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   THis means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	static BOOL tested = NO;
	NSString *key;
	id newValue;
	long longValue;
	long uAPerV;
	float floatValue;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:MSSTriesKey]) {
		longValue = [self.defaults integerForKey:MSSTriesKey];
		[self.dataDoc putEvent:@"tries" withData:&longValue];
	}
	else if ([key isEqualTo:MSSTrialLimitKey]) {
		longValue = [self.defaults integerForKey:MSSTrialLimitKey];
		[self.dataDoc putEvent:@"trialLimit" withData:&longValue];
	}
	else if ([key isEqualTo:MSSRespTimeMSKey]) {
		longValue = [self.defaults integerForKey:MSSRespTimeMSKey];
		[self.dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:MSSGapMSKey]) {
		longValue = [self.defaults integerForKey:MSSGapMSKey];
		[self.dataDoc putEvent:@"gapMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSSIntervalMSKey]) {
		longValue = [self.defaults integerForKey:MSSIntervalMSKey];
		[self.dataDoc putEvent:@"intervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSSPreintervalMSKey]) {
		longValue = [self.defaults integerForKey:MSSPreintervalMSKey];
		[self.dataDoc putEvent:@"preIntervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSSPostintervalMSKey]) {
		longValue = [self.defaults integerForKey:MSSPostintervalMSKey];
		[self.dataDoc putEvent:@"postStimuliMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSSStimTypeKey]) {
		longValue = [self.defaults integerForKey:MSSStimTypeKey];
		[self.dataDoc putEvent:@"stimulusType" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSSMaxContrastKey]) {
		floatValue = [self.defaults floatForKey:MSSMaxContrastKey];
		[self.dataDoc putEvent:@"maxContrast" withData:&floatValue];
		requestReset();
	}
	else if ([key isEqualTo:MSSMinContrastKey]) {
		floatValue = [self.defaults floatForKey:MSSMinContrastKey];
		[self.dataDoc putEvent:@"minContrast" withData:&floatValue];
		requestReset();
	}
	else if ([key isEqualTo:MSSMaxCurrentKey] || [key isEqualTo:MSSMinCurrentKey]) {
		floatValue = [self.defaults floatForKey:key];
		uAPerV = [self.defaults integerForKey:MSSUAPerVKey];
		if (floatValue > uAPerV * kLLITC18DAVoltageRangeV) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             [NSString stringWithFormat:@"%.0f is more current than can be produced at %ld uA per V", floatValue, uAPerV]];
		}
		else {
			if ([key isEqualTo:MSSMaxCurrentKey]) {
				[self.dataDoc putEvent:@"maxCurrent" withData:&floatValue];
			}
			else if ([key isEqualTo:MSSMinCurrentKey]) {
				[self.dataDoc putEvent:@"minCurrent" withData:&floatValue];
			}
			requestReset();
		}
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
	[self.defaults setInteger:[taskStatus status] forKey:MSSTaskStatusKey];
	[controlPanel setTaskMode:[taskStatus mode]];
	[self.dataDoc putEvent:@"taskMode" withData:&newMode];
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
		[self.defaults setInteger:[taskStatus status] forKey:MSSTaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			announceEvents();
			[controlPanel displayFileName:[[[self.dataDoc filePath] lastPathComponent]
												stringByDeletingPathExtension]];
			[controlPanel setResetButtonEnabled:NO];
		}
		else {
			[controlPanel displayFileName:@""];
			[controlPanel setResetButtonEnabled:YES];
		}
	}
}

- (MSSStimuli *)stimuli;
{
	return stimuli;
}
@end
