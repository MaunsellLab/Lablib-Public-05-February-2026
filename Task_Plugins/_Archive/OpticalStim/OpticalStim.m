//
//  OpticalStim.m
//  OpticalStim
//
//  Created by John Maunsell on January 21, 2005.
//  Copyright 2005. All rights reserved.
//

#import "OS.h"
#import "OpticalStim.h"
#import "LLITC18PulseTrainDevice.h"
#import "OSSummaryController.h"
#import "OSBehaviorController.h"
#import "OSXTController.h"
#import "UtilityFunctions.h"

// Behavioral parameters

NSString *OSAcquireMSKey = @"OSAcquireMS";
NSString *OSBlankScreenKey = @"OSBlankScreen";
NSString *OSBlockLimitKey = @"OSBlockLimit";
NSString *OSBreakPunishMSKey = @"OSBreakPunishMS";
NSString *OSColorCuePCKey = @"OSColorCuePC";
NSString *OSCountBreakKey = @"OSCountBreak";
NSString *OSDoSoundsKey = @"OSDoSounds";
NSString *OSFixateKey = @"OSFixate";
NSString *OSFixateMSKey = @"OSFixateMS";
NSString *OSFixGraceMSKey = @"OSFixGraceMS";
NSString *OSFixSpotSizeDegKey = @"OSFixSpotSizeDeg";
NSString *OSFixWindowWidthDegKey = @"OSFixWindowWidthDeg";
NSString *OSIntertrialMSKey = @"OSIntertrialMS";
NSString *OSNontargetContrastPCKey = @"OSNontargetContrastPC";
NSString *OSTaskStatusKey = @"OSTaskStatus";
NSString *OSRespSpotSizeDegKey = @"OSRespSpotSizeDeg";
NSString *OSRespTimeMSKey = @"OSRespTimeMS";
NSString *OSRespWindowWidthDegKey = @"OSRespWindowWidthDeg";
NSString *OSRespWindow0AziKey = @"OSRespWindow0Azi";
NSString *OSRespWindow0EleKey = @"OSRespWindow0Ele";
NSString *OSRespWindow1AziKey = @"OSRespWindow1Azi";
NSString *OSRespWindow1EleKey = @"OSRespWindow1Ele";
NSString *OSRewardJitterPCKey = @"OSRewardJitterPC";
NSString *OSRewardMSKey = @"OSRewardMS";
NSString *OSRewardFactorKey = @"OSRewardFactor";
NSString *OSSaccadeTimeMSKey = @"OSSaccadeTimeMS";
NSString *OSTooFastMSKey = @"OSTooFastMS";
NSString *OSTriesKey = @"OSTries";

// Stimulus Parameters

NSString *OSGapMSKey= @"OSGapMS";
NSString *OSIntervalMSKey= @"OSIntervalMS";
NSString *OSPostintervalMSKey= @"OSPostintervalMS";
NSString *OSPreintervalMSKey= @"OSPreintervalMS";
NSString *OSStimTypeKey = @"OSStimType";

// Visual Stimulus Parameters 

NSString *OSContrastFactorKey = @"OSContrastFactor";
NSString *OSContrastsKey = @"OSContrasts";
NSString *OSMaxContrastKey = @"OSMaxContrast";

NSString *OSAzimuthDegKey = @"OSAzimuthDeg";
NSString *OSElevationDegKey = @"OSElevationDeg";
NSString *OSKdlPhiDegKey = @"OSKdlPhiDeg";
NSString *OSKdlThetaDegKey = @"OSKdlThetaDeg";
NSString *OSDirectionDegKey = @"OSDirectionDeg";
NSString *OSRadiusDegKey = @"OSRadiusDeg";
NSString *OSSigmaDegKey = @"OSSigmaDeg";
NSString *OSSpatialFreqCPDKey = @"OSSpatialFreqCPD";
NSString *OSSpatialPhaseDegKey = @"OSSpatialPhaseDeg";
NSString *OSTemporalFreqHzKey = @"OSTemporalFreqHz";

// Electrical Stimulus Parameters

NSString *OSCurrentsKey = @"OSCurrents";
NSString *OSCurrentFactorKey = @"OSCurrentFactor";
NSString *OSDAChannelKey = @"OSDAChannel";
NSString *OSFrequencyHzKey = @"OSFrequencyHz";
NSString *OSGateBitKey = @"OSGateBit";
NSString *OSDoGateKey = @"OSDoGate";
NSString *OSPulseWidthUSKey = @"OSPulseWidthUS";
NSString *OSMarkerPulseBitKey = @"OSMarkerPulseBit";
NSString *OSDoMarkerPulsesKey = @"OSDoMarkerPulses";
NSString *OSMaxCurrentKey = @"OSMaxCurrent";
NSString *OSUAPerVKey = @"OSUAPerV";

// Optical Stimulus Parameters

NSString *OSOptLevelsKey = @"OSOptLevels";
NSString *OSOptLevelFactorKey = @"OSOptLevelFactor";
NSString *OSOptDAChannelKey = @"OSOptDAChannel";
NSString *OSOptFrequencyHzKey = @"OSOptFrequencyHz";
NSString *OSOptGateBitKey = @"OSOptGateBit";
NSString *OSOptDoGateKey = @"OSOptDoGate";
NSString *OSOptPulseWidthUSKey = @"OSOptPulseWidthUS";
NSString *OSOptMarkerPulseBitKey = @"OSOptMarkerPulseBit";
NSString *OSOptDoMarkerPulsesKey = @"OSOptDoMarkerPulses";
NSString *OSMaxLevelMWKey = @"OSMaxLevelMW";

NSString *keyPaths[] = {@"values.OSTries", @"values.OSBlockLimit", @"values.OSResponseTimeMS", @"values.OSGapMS",
					@"values.OSIntervalMS", @"values.OSPreintervalMS", @"values.OSPostintervalMS", @"values.OSStimType",
					@"values.OSContrasts", @"values.OSMaxContrast", @"values.OSContrastFactor", @"values.OSCurrents",
					@"values.OSMaxCurrent", @"values.OSCurrentFactor",@"values.OSOptLevels",
					@"values.OSMaxLevelMW", @"values.OSOptLevelFactor",
					nil};

LLScheduleController	*scheduler = nil;
OSStimuli				*stimuli = nil;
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
	{@"float",	@"stimulusValue", 1, offsetof(TrialDesc, stimulusValue)},
	{@"long",	@"stimulusInterval", 1, offsetof(TrialDesc, stimulusInterval)},
	{@"float",	@"respAziDeg", 1, offsetof(TrialDesc, respAziDeg)},
	{@"float",	@"respEleDeg", 1, offsetof(TrialDesc, respEleDeg)},
	{nil}};
	
//DataAssignment eyeDataAssignment[] = {{@"eyeData",	@"Synthetic", 0, 5.0},
//									 {nil,			@"Synthetic", 1, 5.0}};
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment leverDataAssignment = {@"leverData",	@"Synthetic", 0, 1};	
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
	
EventDefinition OSEvents[] = {
// recorded at start of file
	{@"stimulusType",		sizeof(long),			{@"long"}},
	{@"contrastStimParams", sizeof(StimParams),		{@"struct", @"contrastStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
	{@"gabor",				sizeof(Gabor),			{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"currentStimParams",  sizeof(StimParams),		{@"struct", @"currentStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
	{@"opticalStimParams",  sizeof(StimParams),		{@"struct", @"opticalStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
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

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

OpticalStim		*task = nil;
long			stimType;
BOOL			brokeDuringStim;

@implementation OpticalStim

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
	[dataDoc defineEvents:OSEvents count:(sizeof(OSEvents) / sizeof(EventDefinition))];

	[[controlPanel window] orderFront:self];
  
	behaviorController = [[OSBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

    eyeXYController = [[OSEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[OSSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[OSXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up the data collector to handle our data types

	[dataController assignSampleData:eyeXDataAssignment];
	[dataController assignSampleData:eyeYDataAssignment];
	[dataController assignTimestampData:leverDataAssignment];
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];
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

- (float)calibratedValueFor:(float)inputMW;
{
	return [laserCalibrator calibratedValueFor:inputMW];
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
	[stimTrainDevice release];
	[collectorTimer invalidate];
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
	[laserCalibrator release];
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
		juiceMS = [[task defaults] integerForKey:OSRewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:OSDoSoundsKey]) {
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

- (IBAction)doLaserCalibrator:(id)sender;
{
	float maxVoltage;
	
	[laserCalibrator doDialog];
	while ((maxVoltage = [laserCalibrator calibratedValueFor:[laserCalibrator maximumMW]]) > kLLITC18DAVoltageRangeV) {
		NSRunAlertPanel(@"OpticalStim", 
							@"Calibration includes voltage out of range (%.2f). Maximum is %.2f",
							@"OK", nil, nil, maxVoltage, kLLITC18DAVoltageRangeV);
			[laserCalibrator doDialog];
	}
	[maxMWTextField setStringValue:[NSString stringWithFormat:@"Maximum Power %.2f mW", [laserCalibrator maximumMW]]];
	if ([defaults floatForKey:OSMaxLevelMWKey] > [laserCalibrator maximumMW]) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self 
																	 forKeyPath:@"values.OSMaxLevelMW"];
		[defaults setFloat:[laserCalibrator maximumMW] forKey:OSMaxLevelMWKey];
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self 
								forKeyPath:@"values.OSMaxLevelMW" options:NSKeyValueObservingOptionNew context:nil];
	}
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
				options:NSKeyValueObservingOptionNew context:nil];
	}
		
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[OSStimuli alloc] init];
	laserCalibrator = [[LLLaserCalibrator alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"OpticalStim" owner:self];
	[maxMWTextField setStringValue:[NSString stringWithFormat:@"Maximum Power %.2f mW", [laserCalibrator maximumMW]]];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[OSStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"OSControlPanel"];
	[[controlPanel window] setFrameUsingName:@"OSControlPanel"];
	[[controlPanel window] setTitle:@"OpticalStimulate"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"OpticalStim";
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
	float maxCurrent, maxMW;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:OSTriesKey]) {
		longValue = [defaults integerForKey:OSTriesKey];
		[dataDoc putEvent:@"tries" withData:&longValue];
	}
	else if ([key isEqualTo:OSBlockLimitKey]) {
		longValue = [defaults integerForKey:OSBlockLimitKey];
		[dataDoc putEvent:@"blockLimit" withData:&longValue];
	}
	else if ([key isEqualTo:OSRespTimeMSKey]) {
		longValue = [defaults integerForKey:OSRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:OSGapMSKey]) {
		longValue = [defaults integerForKey:OSGapMSKey];
		[dataDoc putEvent:@"gapMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:OSIntervalMSKey]) {
		longValue = [defaults integerForKey:OSIntervalMSKey];
		[dataDoc putEvent:@"intervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:OSPreintervalMSKey]) {
		longValue = [defaults integerForKey:OSPreintervalMSKey];
		[dataDoc putEvent:@"preIntervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:OSPostintervalMSKey]) {
		longValue = [defaults integerForKey:OSPostintervalMSKey];
		[dataDoc putEvent:@"postStimuliMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:OSStimTypeKey]) {
		longValue = [defaults integerForKey:OSStimTypeKey];
		[dataDoc putEvent:@"stimulusType" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:OSContrastFactorKey] || 
				[key isEqualTo:OSMaxContrastKey] ||
				[key isEqualTo:OSContrastsKey]) {
		[dataDoc putEvent:@"contrastStimParams" withData:getStimParams(kVisualStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:OSCurrentFactorKey] || 
			 [key isEqualTo:OSMaxCurrentKey] ||
			 [key isEqualTo:OSCurrentsKey]) {
		if ([key isEqualTo:OSMaxCurrentKey]) {
			maxCurrent = [defaults floatForKey:OSMaxCurrentKey];
			uAPerV = [defaults integerForKey:OSUAPerVKey];
			if (maxCurrent > uAPerV * kLLITC18DAVoltageRangeV) {
				NSRunAlertPanel(@"StimulusSettings", 
								@"%.0f is more current than can be produced at %d uA per V", @"OK", nil, nil,
								maxCurrent, uAPerV);
				[defaults setFloat:(uAPerV * kLLITC18DAVoltageRangeV)  forKey:OSMaxCurrentKey];
			}
		}
		[dataDoc putEvent:@"currentStimParams" withData:getStimParams(kElectricalStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:OSOptLevelFactorKey] || [key isEqualTo:OSMaxLevelMWKey] || [key isEqualTo:OSOptLevelsKey]) {
		if ([key isEqualTo:OSMaxLevelMWKey]) {
			maxMW = [defaults floatForKey:OSMaxLevelMWKey];
			if (maxMW > [laserCalibrator maximumMW]) {
				NSRunAlertPanel(@"OpticalStim",@"%.0f is greater than the maximum possible mW", @"OK", nil, nil,
								maxMW);
				[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self 
																				forKeyPath:@"values.OSMaxLevelMW"];
				[defaults setFloat:maxMW forKey:OSMaxLevelMWKey];
				[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self 
								forKeyPath:@"values.OSMaxLevelMW" options:NSKeyValueObservingOptionNew context:nil];
			}
		}
		[dataDoc putEvent:@"opticalStimParams" withData:getStimParams(kOpticalStimulus)];
		requestReset();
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
	[defaults setInteger:[taskStatus status] forKey:OSTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:OSTaskStatusKey];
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

- (OSStimuli *)stimuli;
{
	return stimuli;
}
@end
