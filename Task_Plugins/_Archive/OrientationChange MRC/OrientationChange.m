//
//  OrientationChange.m
//  OrientationChange
//
//  Copyright 2006. All rights reserved.
//

#import "OC.h"
#import "OrientationChange.h"
#import "OCSummaryController.h"
#import "OCBehaviorController.h"
#import "OCSpikeController.h"
#import "OCXTController.h"
#import "UtilityFunctions.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *OCAcquireMSKey = @"OCAcquireMS";
NSString *OCBlockLimitKey = @"OCBlockLimit";
NSString *OCBreakPunishMSKey = @"OCBreakPunishMS";
NSString *OCChangeScaleKey = @"OCChangeScale";
NSString *OCCatchTrialPCKey = @"OCCatchTrialPC";
NSString *OCCatchTrialMaxPCKey = @"OCCatchTrialMaxPC";
NSString *OCCueMSKey = @"OCCueMS";
NSString *OCDoSoundsKey = @"OCDoSounds";
NSString *OCFixateKey = @"OCFixate";
NSString *OCFixateMSKey = @"OCFixateMS";
NSString *OCFixGraceMSKey = @"OCFixGraceMS";
NSString *OCFixJitterPCKey = @"OCFixJitterPC";
NSString *OCFixWindowWidthDegKey = @"OCFixWindowWidthDeg";
NSString *OCInstructionTrialsKey = @"OCInstructionTrials";
NSString *OCIntertrialMSKey = @"OCIntertrialMS";
NSString *OCInvalidRewardFactorKey = @"OCInvalidRewardFactor";
NSString *OCMinTargetMSKey = @"OCMinTargetMS";
NSString *OCMaxTargetMSKey = @"OCMaxTargetMS";
NSString *OCMeanTargetMSKey = @"OCMeanTargetMS";
NSString *OCNontargetContrastPCKey = @"OCNontargetContrastPC";
NSString *OCRespSpotSizeDegKey = @"OCRespSpotSizeDeg";
NSString *OCRespTimeMSKey = @"OCRespTimeMS";
NSString *OCRespWindowWidthDegKey = @"OCRespWindowWidthDeg";
NSString *OCRewardMSKey = @"OCRewardMS";
NSString *OCMinRewardMSKey = @"OCMinRewardMS";
NSString *OCRewardScheduleKey = @"OCRewardSchedule";
NSString *OCSaccadeTimeMSKey = @"OCSaccadeTimeMS";
NSString *OCStimRepsPerBlockKey = @"OCStimRepsPerBlock";
NSString *OCStimDistributionKey = @"OCStimDistribution";
NSString *OCTaskStatusKey = @"OCTaskStatus";
NSString *OCTooFastMSKey = @"OCTooFastMS";

// Stimulus Parameters

NSString *OCInterstimJitterPCKey = @"OCInterstimJitterPC";
NSString *OCInterstimMSKey = @"OCInterstimMS";
NSString *OCStimDurationMSKey = @"OCStimDurationMS";
NSString *OCStimJitterPCKey = @"OCStimJitterPC";
NSString *OCOrientationChangesKey = @"OCOrientationChanges";
NSString *OCMaxDirChangeDegKey = @"OCMaxDirChangeDeg";
NSString *OCMinDirChangeDegKey = @"OCMinDirChangeDeg";
NSString *OCChangeRemainKey = @"OCChangeRemain";
NSString *OCChangeArrayKey = @"OCChangeArray";

// Visual Stimulus Parameters 

NSString*OCDistContrastPCKey = @"OCDistContrastPC";
NSString *OCSpatialPhaseDegKey = @"OCSpatialPhaseDeg";
NSString *OCTemporalFreqHzKey = @"OCTemporalFreqHz";

// Keys for change array

NSString *OCChangeKey = @"change";
NSString *OCValidRepsKey = @"validReps";
NSString *OCInvalidRepsKey = @"invalidReps";

NSString *keyPaths[] = {@"values.OCBlockLimit", @"values.OCRespTimeMS", 
					@"values.OCStimDurationMS", @"values.OCInterstimMS", @"values.OCOrientationChanges", 
					@"values.OCMinDirChangeDeg", @"values.OCMaxDirChangeDeg", @"values.OCStimRepsPerBlock",
					@"values.OCMinTargetMS", @"values.OCMaxTargetMS", @"values.OCChangeArray",
					@"values.OCChangeScale", @"values.OCMeanTargetMS", @"values.OCFixateMS",
					nil};

LLScheduleController	*scheduler = nil;
OCStimuli				*stimuli = nil;
OCDigitalOut			*digitalOut = nil;

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;

LLDataDef blockStatusDef[] = {
	{@"long",	@"changes", 1, offsetof(BlockStatus, changes)},
	{@"float",	@"orientationChangeDeg", kMaxOriChanges, offsetof(BlockStatus, orientationChangeDeg)},
	{@"long",	@"validReps", kMaxOriChanges, offsetof(BlockStatus, validReps)},
	{@"long",	@"validRepsDone", kMaxOriChanges, offsetof(BlockStatus, validRepsDone)},
	{@"long",	@"invalidReps", kMaxOriChanges, offsetof(BlockStatus, invalidReps)},
	{@"long",	@"invalidRepsDone", kMaxOriChanges, offsetof(BlockStatus, invalidRepsDone)},
	{@"long",	@"instructDone", 1, offsetof(BlockStatus, instructDone)},
	{@"long",	@"instructTrials", 1, offsetof(BlockStatus, instructTrials)},
	{@"long",	@"sidesDone", 1, offsetof(BlockStatus, sidesDone)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{nil}};

LLDataDef stimDescDef[] = {
	{@"long",	@"index", 1, offsetof(StimDesc, index)},
	{@"long",	@"stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
	{@"long",	@"stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
	{@"short",	@"stim0Type", 1, offsetof(StimDesc, stim0Type)},
	{@"short",	@"stim1Type", 1, offsetof(StimDesc, stim1Type)},
	{@"float",	@"contrast0PC", 1, offsetof(StimDesc, contrast0PC)},
	{@"float",	@"contrast1PC", 1, offsetof(StimDesc, contrast1PC)},
	{@"float",	@"direction0Deg", 1, offsetof(StimDesc, direction0Deg)},
	{@"float",	@"direction1Deg", 1, offsetof(StimDesc, direction1Deg)},
	{@"float",	@"orientationChangeDeg", 1, offsetof(StimDesc, orientationChangeDeg)},
	{nil}};

LLDataDef trialDescDef[] = {
	{@"boolean",@"instructTrial", 1, offsetof(TrialDesc, instructTrial)},
	{@"boolean",@"validTrial", 1, offsetof(TrialDesc, validTrial)},
	{@"boolean",@"catchTrial", 1, offsetof(TrialDesc, catchTrial)},
	{@"long",	@"attendLoc", 1, offsetof(TrialDesc, attendLoc)},
	{@"long",	@"correctLoc", 1, offsetof(TrialDesc, correctLoc)},
	{@"long",	@"numStim", 1, offsetof(TrialDesc, numStim)},
	{@"long",	@"targetIndex", 1, offsetof(TrialDesc, targetIndex)},
	{@"long",	@"targetOnTimeMS", 1, offsetof(TrialDesc, targetOnTimeMS)},
	{@"long",	@"orientationChangeIndex", 1, offsetof(TrialDesc, orientationChangeIndex)},
	{@"float",	@"orientationChangeDeg", 1, offsetof(TrialDesc, orientationChangeDeg)},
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
	{@"long",	@"changeScale", 1, offsetof(StimSetting, changeScale)},
	{@"long",	@"orientationChanges", 1, offsetof(StimSetting, orientationChanges)},
	{@"float",	@"maxChangeDeg", 1, offsetof(StimSetting, maxChangeDeg)},
	{@"float",	@"minChangeDeg", 1, offsetof(StimSetting, minChangeDeg)},
	{@"long",	@"changeRemains", 1, offsetof(StimSetting, changeRemains)},
	{nil}};

DataAssignment eyeRXDataAssignment = {@"eyeRXData",     @"Synthetic", 2, 5.0};
DataAssignment eyeRYDataAssignment = {@"eyeRYData",     @"Synthetic", 3, 5.0};
DataAssignment eyeRPDataAssignment = {@"eyeRPData",     @"Synthetic", 4, 5.0};
DataAssignment eyeLXDataAssignment = {@"eyeLXData",     @"Synthetic", 5, 5.0};
DataAssignment eyeLYDataAssignment = {@"eyeLYData",     @"Synthetic", 6, 5.0};
DataAssignment eyeLPDataAssignment = {@"eyeLPData",     @"Synthetic", 7, 5.0};
DataAssignment spikeDataAssignment = {@"spikeData",     @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",       @"Synthetic", 1, 1};

EventDefinition OCEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
	{@"gabor0",				sizeof(Gabor),			{@"struct", @"gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"gabor1",				sizeof(Gabor),			{@"struct", @"gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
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
//	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},
	{@"wrongWindow",		sizeof(FixWindowData),	{@"struct", @"wrongWindow", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},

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
	{@"myTrialEnd",			sizeof(long),			{@"long"}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

long			attendLoc = 0;
BlockStatus		blockStatus = {};
BOOL			brokeDuringStim = NO;
LLTaskPlugIn	*task = nil;


@implementation OrientationChange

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
  
	behaviorController = [[OCBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

	spikeController = [[OCSpikeController alloc] init];
    [dataDoc addObserver:spikeController];

    eyeXYController = [[OCEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[OCSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[OCXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:OCEvents count:(sizeof(OCEvents) / sizeof(EventDefinition))];
	announceEvents();
	longValue = 0;
	[[task dataDoc] putEvent:@"reset" withData:&longValue];
	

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
    NSPoint newEyeDeg;
    
    float eyeFilter = [[task defaults] floatForKey:@"OCEyeFilter"];
    
    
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
	[digitalOut release];
	[controlPanel release];
	[taskStatus dealloc];
	[super dealloc];
}

//-(OCDigitalOut *)digitalOut;
//{
//	return digitalOut;
//}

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

- (IBAction)doGabor0Settings:(id)sender;
{
	[stimuli doGabor0Settings];
}

- (IBAction)doGabor1Settings:(id)sender;
{
	[stimuli doGabor1Settings];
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
		juiceMS = [[task defaults] integerForKey:OCRewardMSKey];
	}

	rewardSchedule = [[task defaults] integerForKey:OCRewardScheduleKey];

	if (rewardSchedule == kRewardVariable) {
		minTargetMS = [[task defaults] integerForKey:OCMinTargetMSKey];
		maxTargetMS = [[task defaults] integerForKey:OCMaxTargetMSKey];
		
		minRewardMS = [[task defaults] integerForKey:OCMinRewardMSKey];;
		maxRewardMS = juiceMS * 2 - minRewardMS;
		
		beta = (float)(maxRewardMS - minRewardMS) / (float)(maxTargetMS - minTargetMS);
		alpha = minRewardMS - beta * minTargetMS;
		targetOnTimeMS = MIN(MAX(trial.targetOnTimeMS, minTargetMS), maxTargetMS);
		juiceMS = MAX(1, beta * targetOnTimeMS + alpha);
	}

// For invalid trials, apply invalid multiplier

	if (!trial.validTrial) {
		juiceMS *= [[task defaults] floatForKey:OCInvalidRewardFactorKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:OCDoSoundsKey]) {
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
			setValueTransformer:[[[OCRoundToStimCycle alloc] init] autorelease]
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
	stimuli = [[OCStimuli alloc] init];
	digitalOut = [[OCDigitalOut alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"OrientationChange" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[OCStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"OCControlPanel"];
	[[controlPanel window] setFrameUsingName:@"OCControlPanel"];
	[[controlPanel window] setTitle:@"OrientationChange"];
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
	return @"OrientationChange";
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
	if ([key isEqualTo:OCRespTimeMSKey]) {
		longValue = [defaults integerForKey:OCRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:OCStimDurationMSKey]) {
		longValue = [defaults integerForKey:OCStimDurationMSKey];
		[dataDoc putEvent:@"stimDurationMS" withData:&longValue];
		if ([[task defaults] integerForKey:OCStimDistributionKey] == kExponential) {
			updateCatchTrialPC();
		}
		requestReset();
	}
	else if ([key isEqualTo:OCMeanTargetMSKey]) {
		longValue = [defaults integerForKey:OCMeanTargetMSKey];
		[dataDoc putEvent:@"meanTargetTimeMS" withData:&longValue];
		if ([[task defaults] integerForKey:OCStimDistributionKey] == kExponential) {
			updateCatchTrialPC();
		}
//		requestReset();
	}
	else if ([key isEqualTo:OCMaxTargetMSKey]) {
		longValue = [defaults integerForKey:OCMaxTargetMSKey];
		[dataDoc putEvent:@"maxTargetTimeMS" withData:&longValue];
		if ([[task defaults] integerForKey:OCStimDistributionKey] == kUniform) {
			longValue = [defaults integerForKey:OCMinTargetMSKey] +
						([defaults integerForKey:OCMaxTargetMSKey] - [defaults integerForKey:OCMinTargetMSKey]) / 2.0;
//			[[task defaults] setInteger: longValue forKey: OCMeanTargetMSKey];
		}
		else updateCatchTrialPC();
		requestReset();
	}
	else if ([key isEqualTo:OCMinTargetMSKey]) {
		longValue = [defaults integerForKey:OCMinTargetMSKey];
		[dataDoc putEvent:@"minTargetTimeMS" withData:&longValue];
		if ([[task defaults] integerForKey:OCStimDistributionKey] == kUniform) {
			longValue = [defaults integerForKey:OCMinTargetMSKey] +
						([defaults integerForKey:OCMaxTargetMSKey] - [defaults integerForKey:OCMinTargetMSKey]) / 2.0;
//			[[task defaults] setInteger: longValue forKey: OCMeanTargetMSKey];
		}
		else updateCatchTrialPC();
		requestReset();
	}
	else if ([key isEqualTo:OCInterstimMSKey]) {
		longValue = [defaults integerForKey:OCInterstimMSKey];
		[dataDoc putEvent:@"interstimMS" withData:&longValue];
		if ([[task defaults] integerForKey:OCStimDistributionKey] == kExponential) {
			updateCatchTrialPC();
		}
		requestReset();
	}
	else if ([key isEqualTo:OCOrientationChangesKey] || [key isEqualTo:OCMaxDirChangeDegKey] ||
				[key isEqualTo:OCMinDirChangeDegKey] || [key isEqualTo:OCChangeScaleKey]) {
		[self updateChangeTable];
	}
	else if ([key isEqualTo:OCChangeArrayKey]) {
		updateBlockStatus();
		[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	}
	else if ([key isEqualTo:OCFixateMSKey]) {
		longValue = [defaults integerForKey:OCFixateMSKey];
		[[task dataDoc] putEvent:@"fixateMS" withData:&longValue];
	}
	else if ([key isEqualTo:OCStimRepsPerBlockKey]) {
		longValue = [defaults integerForKey:OCOrientationChangesKey];
		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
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
	[defaults setInteger:[taskStatus status] forKey:OCTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:OCTaskStatusKey];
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

- (OCStimuli *)stimuli;
{
	return stimuli;
}

// The change table (array) contains information about what changes will be tested and
// how often each change will be tested in the valid and invalid mode in each block

- (void)updateChangeTable;
{
	long index, changes, oldChanges;
	long changeScale;
	float minChange, maxChange;
	float logMinChange, logMaxChange;
	float newValue;
	NSMutableArray *changeArray;
	NSMutableDictionary *changeEntry;

	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.OCChangeArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:OCChangeArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:OCOrientationChangesKey];

	if (oldChanges > changes) {
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
	else if (changes > oldChanges) {
		changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
				[NSNumber numberWithFloat:10.0], OCChangeKey,
				[NSNumber numberWithLong:1], OCValidRepsKey,
				[NSNumber numberWithLong:0], OCInvalidRepsKey,
				nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}
/*
	changeSign = 0;
	minChange = [defaults floatForKey:OCMinDirChangeDegKey];
	maxChange = [defaults floatForKey:OCMaxDirChangeDegKey];
	
	changeScale = [defaults integerForKey:OCChangeScaleKey];
	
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
					[NSNumber numberWithFloat:maxChange], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
			break;

		case 2:
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:minChange], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
		
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:1 withObject:changeEntry];
			break;
		
		case 3:
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:minChange], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
		
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:guessThreshold], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:1 withObject:changeEntry];

			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:2 withObject:changeEntry];
			break;

		case 4:
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:minChange], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
		
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:guessThreshold], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:1 withObject:changeEntry];

			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
			[changeArray replaceObjectAtIndex:2 withObject:changeEntry];

			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
					[NSNumber numberWithFloat:maxChange * 1.5], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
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
					[NSNumber numberWithFloat:newValue], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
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
					[NSNumber numberWithFloat:newValue], OCChangeKey,
					[NSNumber numberWithLong:1], OCValidRepsKey,
					nil];
				[changeArray replaceObjectAtIndex:index withObject:changeEntry];
			}
			
			changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
				[NSNumber numberWithFloat:maxChange*1.5], OCChangeKey,
				[NSNumber numberWithLong:1], OCValidRepsKey,
				nil];

			[changeArray replaceObjectAtIndex:changes-1 withObject:changeEntry];
			break;
	}



	changeEntry = [NSDictionary dictionaryWithObjectsAndKeys:
			[NSNumber numberWithFloat:1.0*changeSign], OCChangeKey,
			[NSNumber numberWithLong:1], OCValidRepsKey,
			nil];

	[changeArray replaceObjectAtIndex:0 withObject:changeEntry];
*/
	changeScale = [defaults integerForKey:OCChangeScaleKey];
	minChange = [defaults floatForKey:OCMinDirChangeDegKey];
	maxChange = [defaults floatForKey:OCMaxDirChangeDegKey];
	logMinChange = log(minChange);
	logMaxChange = log(maxChange);
	for (index = 0; index < changes; index++) {
		if (changes <= 1) {
			newValue = minChange;
		}
		else {
			if (changeScale == kLinear) {
				newValue = minChange + index * (maxChange - minChange) / (changes - 1);
			}
			else if (changeScale == kLogarithmic) {
				newValue = exp(logMinChange + index * (logMaxChange - logMinChange) / (changes - 1));
			}
		}
		changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
		[changeEntry setDictionary:[changeArray objectAtIndex:index]];
		[changeEntry setObject:[NSNumber numberWithFloat:newValue] forKey:OCChangeKey];
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}

	[defaults setObject:changeArray forKey:OCChangeArrayKey];
	updateBlockStatus();
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	requestReset();
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.OCChangeArray"
				options:NSKeyValueObservingOptionNew context:nil];

}

@end
