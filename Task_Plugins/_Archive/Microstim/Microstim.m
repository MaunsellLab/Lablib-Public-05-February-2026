//
//  Microstim.m
//  Microstim
//
//  Created by John Maunsell on January 21, 2005.
//  Copyright 2005. All rights reserved.
//

#import "MS.h"
#import "Microstim.h"
#import "LLITC18StimTrainDevice.h"
#import "MSSummaryController.h"
#import "MSBehaviorController.h"
#import "MSXTController.h"
#import "UtilityFunctions.h"

// Behavioral parameters

NSString *MSAcquireMSKey = @"MSAcquireMS";
NSString *MSBlankScreenKey = @"MSBlankScreen";
NSString *MSBlockLimitKey = @"MSBlockLimit";
NSString *MSBreakPunishMSKey = @"MSBreakPunishMS";
NSString *MSColorCuePCKey = @"MSColorCuePC";
NSString *MSCountBreakKey = @"MSCountBreak";
NSString *MSDoSoundsKey = @"MSDoSounds";
NSString *MSFixateKey = @"MSFixate";
NSString *MSFixateMSKey = @"MSFixateMS";
NSString *MSFixGraceMSKey = @"MSFixGraceMS";
NSString *MSFixSpotSizeDegKey = @"MSFixSpotSizeDeg";
NSString *MSFixWindowWidthDegKey = @"MSFixWindowWidthDeg";
NSString *MSIntertrialMSKey = @"MSIntertrialMS";
NSString *MSNontargetContrastPCKey = @"MSNontargetContrastPC";
NSString *MSTaskStatusKey = @"MSTaskStatus";
NSString *MSRespSpotSizeDegKey = @"MSRespSpotSizeDeg";
NSString *MSRespTimeMSKey = @"MSRespTimeMS";
NSString *MSRespWindowWidthDegKey = @"MSRespWindowWidthDeg";
NSString *MSRespWindow0AziKey = @"MSRespWindow0Azi";
NSString *MSRespWindow0EleKey = @"MSRespWindow0Ele";
NSString *MSRespWindow1AziKey = @"MSRespWindow1Azi";
NSString *MSRespWindow1EleKey = @"MSRespWindow1Ele";
NSString *MSRewardJitterPCKey = @"MSRewardJitterPC";
NSString *MSRewardMSKey = @"MSRewardMS";
NSString *MSRewardFactorKey = @"MSRewardFactor";
NSString *MSSaccadeTimeMSKey = @"MSSaccadeTimeMS";
NSString *MSTooFastMSKey = @"MSTooFastMS";
NSString *MSTriesKey = @"MSTries";

// Stimulus Parameters

NSString *MSGapMSKey= @"MSGapMS";
NSString *MSIntervalMSKey= @"MSIntervalMS";
NSString *MSPostintervalMSKey= @"MSPostintervalMS";
NSString *MSPreintervalMSKey= @"MSPreintervalMS";
NSString *MSStimTypeKey = @"MSStimType";

// Visual Stimulus Parameters 

NSString *MSContrastFactorKey = @"MSContrastFactor";
NSString *MSContrastsKey = @"MSContrasts";
NSString *MSMaxContrastKey = @"MSMaxContrast";

NSString *MSAzimuthDegKey = @"MSAzimuthDeg";
NSString *MSElevationDegKey = @"MSElevationDeg";
NSString *MSKdlPhiDegKey = @"MSKdlPhiDeg";
NSString *MSKdlThetaDegKey = @"MSKdlThetaDeg";
NSString *MSDirectionDegKey = @"MSDirectionDeg";
NSString *MSRadiusDegKey = @"MSRadiusDeg";
NSString *MSSigmaDegKey = @"MSSigmaDeg";
NSString *MSSpatialFreqCPDKey = @"MSSpatialFreqCPD";
NSString *MSSpatialPhaseDegKey = @"MSSpatialPhaseDeg";
NSString *MSTemporalFreqHzKey = @"MSTemporalFreqHz";

// Electrical Stimulus Parameters

NSString *MSCurrentsKey = @"MSCurrents";
NSString *MSCurrentFactorKey = @"MSCurrentFactor";
NSString *MSDAChannelKey = @"MSDAChannel";
NSString *MSFrequencyHzKey = @"MSFrequencyHz";
NSString *MSGateBitKey = @"MSGateBit";
NSString *MSDoGateKey = @"MSDoGate";
NSString *MSPulseWidthUSKey = @"MSPulseWidthUS";
NSString *MSMarkerPulseBitKey = @"MSMarkerPulseBit";
NSString *MSDoMarkerPulsesKey = @"MSDoMarkerPulses";
NSString *MSMaxCurrentKey = @"MSMaxCurrent";
NSString *MSUAPerVKey = @"MSUAPerV";

NSString *keyPaths[] = {@"values.MSTries", @"values.MSBlockLimit", @"values.MSResponseTimeMS", @"values.MSGapMS",
					@"values.MSIntervalMS", @"values.MSPreintervalMS", @"values.MSPostintervalMS", @"values.MSStimType",
					@"values.MSContrasts", @"values.MSMaxContrast", @"values.MSContrastFactor", @"values.MSCurrents",
					@"values.MSMaxCurrent", @"values.MSCurrentFactor",
					nil};

LLScheduleController	*scheduler = nil;
MSStimuli				*stimuli = nil;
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
	
EventDefinition MSEvents[] = {
// recorded at start of file
	{@"stimulusType",		sizeof(long),			{@"long"}},
	{@"contrastStimParams", sizeof(StimParams),		{@"struct", @"contrastStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
	{@"gabor",				sizeof(Gabor),			{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"currentStimParams",  sizeof(StimParams),		{@"struct", @"currentStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},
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
	{@"blockLimit",			sizeof(long),			{@"long"}},
	{@"blockTrialsDone",	sizeof(long),			{@"long"}},
	{@"blocksDone",			sizeof(long),			{@"long"}},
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

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

LLTaskPlugIn	*task = nil;
long			stimType;
BOOL			brokeDuringStim;

@implementation Microstim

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
	stimTrainDevice = [[LLITC18StimTrainDevice alloc] initWithDevice:1];
	
// Create on-line display windows

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:MSEvents count:(sizeof(MSEvents) / sizeof(EventDefinition))];

	[[controlPanel window] orderFront:self];
  
	behaviorController = [[MSBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

    eyeXYController = [[MSEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[MSSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[MSXTController alloc] init];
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
		juiceMS = [[task defaults] integerForKey:MSRewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:MSDoSoundsKey]) {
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
	stimuli = [[MSStimuli alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"Microstim" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[MSStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"MSControlPanel"];
	[[controlPanel window] setFrameUsingName:@"MSControlPanel"];
	[[controlPanel window] setTitle:@"Microstimulate"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"Microstim";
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
	float maxCurrent;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:MSTriesKey]) {
		longValue = [defaults integerForKey:MSTriesKey];
		[dataDoc putEvent:@"tries" withData:&longValue];
	}
	else if ([key isEqualTo:MSBlockLimitKey]) {
		longValue = [defaults integerForKey:MSBlockLimitKey];
		[dataDoc putEvent:@"blockLimit" withData:&longValue];
	}
	else if ([key isEqualTo:MSRespTimeMSKey]) {
		longValue = [defaults integerForKey:MSRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:MSGapMSKey]) {
		longValue = [defaults integerForKey:MSGapMSKey];
		[dataDoc putEvent:@"gapMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSIntervalMSKey]) {
		longValue = [defaults integerForKey:MSIntervalMSKey];
		[dataDoc putEvent:@"intervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPreintervalMSKey]) {
		longValue = [defaults integerForKey:MSPreintervalMSKey];
		[dataDoc putEvent:@"preIntervalMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSPostintervalMSKey]) {
		longValue = [defaults integerForKey:MSPostintervalMSKey];
		[dataDoc putEvent:@"postStimuliMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSStimTypeKey]) {
		longValue = [defaults integerForKey:MSStimTypeKey];
		[dataDoc putEvent:@"stimulusType" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MSContrastFactorKey] || 
				[key isEqualTo:MSMaxContrastKey] ||
				[key isEqualTo:MSContrastsKey]) {
		[dataDoc putEvent:@"contrastStimParams" withData:getStimParams(kVisualStimulus)];
		requestReset();
	}
	else if ([key isEqualTo:MSCurrentFactorKey] || 
				[key isEqualTo:MSMaxCurrentKey] ||
				[key isEqualTo:MSCurrentsKey]) {
		if ([key isEqualTo:MSMaxCurrentKey]) {
			maxCurrent = [defaults floatForKey:MSMaxCurrentKey];
			uAPerV = [defaults integerForKey:MSUAPerVKey];
			if (maxCurrent > uAPerV * kLLITC18DAVoltageRangeV) {
				NSRunAlertPanel(@"StimulusSettings", 
					@"%.0f is more current than can be produced at %d uA per V", @"OK", nil, nil,
					maxCurrent, uAPerV);
				[defaults setFloat:(uAPerV * kLLITC18DAVoltageRangeV)  forKey:MSMaxCurrentKey];
			}
		}
		[dataDoc putEvent:@"currentStimParams" withData:getStimParams(kElectricalStimulus)];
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
	[defaults setInteger:[taskStatus status] forKey:MSTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:MSTaskStatusKey];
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

- (MSStimuli *)stimuli;
{
	return stimuli;
}
@end
