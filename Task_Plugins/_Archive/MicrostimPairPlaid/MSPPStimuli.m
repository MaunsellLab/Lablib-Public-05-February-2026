/*
MSPPStimuli.m
Stimulus generation for MicrostimPair
March 29, 2003 JHRM
*/

#import "MSPP.h"
#import "MSPPStimuli.h"
#import "MSPPStateSystem.h"
#import "UtilityFunctions.h"

#define kDefaultDisplayIndex	1		// Index of stim display when more than one display
#define kMainDisplayIndex		0		// Index of main stimulus display
#define kPixelDepthBits			32		// Depth of pixels in stimulus window
#define	stimWindowSizePix		250		// Height and width of stim window on main display

#define kMidGray				0.5
#define kPI						(atan(1) * 4)
#define kTargetBlue				0.0
#define kTargetGreen			1.0
#define kTargetRed				1.0
#define kDegPerRad				57.295779513

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"MicrostimPair Plaid Stimulus";

@implementation MSPPStimuli

- (void)abort;
{
	if (stimulusOn) {
		abortFlag = YES;
		while (stimulusOn) {};
	}
}
- (void)blackScreen;
{
	[[task stimWindow] lock];
    glClearColor(0, 0, 0, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (void)dealloc;
{
	NSArray *gaborKeys;
	NSString *key;
	NSEnumerator *enumerator;
	
	gaborKeys = [NSArray arrayWithObjects:
				 MSPP0AzimuthDegKey, MSPP0ElevationDegKey, MSPP0KdlPhiDegKey, MSPP0KdlThetaDegKey, 
				 MSPP0DirectionDegKey, MSPP0RadiusDegKey, MSPP0SigmaDegKey, MSPP0SpatialFreqCPDKey, 
				 MSPP0SpatialPhaseDegKey, MSPP0TemporalFreqHzKey, 
				 MSPP1AzimuthDegKey, MSPP1ElevationDegKey, MSPP1KdlPhiDegKey, MSPP1KdlThetaDegKey, 
				 MSPP1DirectionDegKey, MSPP1RadiusDegKey, MSPP1SigmaDegKey, MSPP1SpatialFreqCPDKey, 
				 MSPP1SpatialPhaseDegKey, MSPP1TemporalFreqHzKey, 
				 nil];

	enumerator = [gaborKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self 
			forKeyPath:[NSString stringWithFormat:@"values.%@", key]];
	}
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[fixTargets release];
	[fixSpot release];
	[targetSpot0 release];
	[targetSpot1 release];
    [gabor0 release];
    [gabor1 release];
	[plaid release];
    [super dealloc];
}

// Turn on the fixation targets.  This is the only OpenGL drawing we do other than running the stimulus
// sequence.  We must make sure that we don't ever clobber the stimulus sequence. 

- (void)displayFixTargets {

	if (stimulusOn) {
		return;
	}
	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
    glClear(GL_COLOR_BUFFER_BIT);
	[self loadPlaidValues];
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (DisplayParam *)displayParameters {

	return &display;
}

- (void)doStimulation;
{
    NSAutoreleasePool *threadPool;
    long frame, stim0StartFrame, stim1StartFrame, gapStartFrame, postStartFrame, endFrame;
	long plaidPeriodFrames;
	float framePeriodMS, stimulusValue0;
	NSNumber *frameNumber;
	
    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	[monitor reset]; 
	
	// Set up the calibration, including the offset then present the stimulus sequence
	
	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

	[gabor0 store];
	[gabor1 store];
	[self loadGaborsForInterval:0];
	[self loadPlaidValues];
	[plaid store];
	
	framePeriodMS = 1000.0 / ((display.frameRateHz > 0) ? display.frameRateHz : 60.0);
	plaidPeriodFrames = 1000.0 / [[task defaults] integerForKey:MSPP2TemporalFreqHzKey] / framePeriodMS;
	stim0StartFrame = [[task defaults] integerForKey:MSPPPreintervalMSKey] / framePeriodMS;
	//Increment stim0 start until a whole plaid cycle is past
	while ((stim0StartFrame % plaidPeriodFrames) != 0) {
		stim0StartFrame++;
	}
	
	gapStartFrame = stim0StartFrame + [[task defaults] integerForKey:MSPPIntervalMSKey] / framePeriodMS;
	stim1StartFrame = gapStartFrame + [[task defaults] integerForKey:MSPPGapMSKey] / framePeriodMS;
	//Increment stim1 start until a whole plaid cycle is past
	while ((stim1StartFrame % plaidPeriodFrames) != 0) {
		stim1StartFrame++;
	}
	postStartFrame = stim1StartFrame + [[task defaults] integerForKey:MSPPIntervalMSKey] / framePeriodMS;
	endFrame = postStartFrame + [[task defaults] integerForKey:MSPPPostintervalMSKey]  / framePeriodMS;
	NSLog(@"Plaid period frame %2.1d, Actual stim0 start %3.2f. Actual gap %3.2f", 
		  plaidPeriodFrames, stim0StartFrame * framePeriodMS, (stim1StartFrame - gapStartFrame) * framePeriodMS);
	
    for (frame = 0; frame < endFrame; frame++) {
		frameNumber = [NSNumber numberWithLong:frame];
		glClear(GL_COLOR_BUFFER_BIT);
		[plaid setFrame:frameNumber];
		[plaid draw];
		if (frame == 0) {
			[[task dataDoc] putEvent:@"preStimuli"];
			[digitalOut outputEvent:CER_MSPP_plaid_start withData:trial_tally_this_file]; //Modification to drop event stamps into Cerebus system
		}
		else if (frame >= stim0StartFrame && frame < gapStartFrame) {
			if ([gabor0 contrast] > 0) {
				[gabor0 setFrame:frameNumber];	// advance for temporal modulation
				[gabor0 draw];
			}
			if ([gabor1 contrast] > 0) {
				[gabor1 setFrame:frameNumber];	// advance for temporal modulation
				[gabor1 draw];
			}
			if (frame == stim0StartFrame) {
				stimulusValue0 = (trial.stimulusInterval == kFirstInterval) ? trial.stimulusValue0 : 0;
				[[task dataDoc] putEvent:@"intervalOne" withData:&stimulusValue0];
				[[task dataDoc] putEvent:@"stimulusOn" withData:&frame];
				[digitalOut outputEvent:CER_MSPP_stim0_start withData:trial_tally_this_file]; //Modification to drop event stamps into Cerebus system				
			}
		}
		else if (frame == gapStartFrame) {
			[[task dataDoc] putEvent:@"stimulusOff" withData:&frame];
			[[task dataDoc] putEvent:@"gap"];
			[gabor0 restore];
			[gabor1 restore];
			[self loadGaborsForInterval:kSecondInterval];
			[gabor0 store];
			[gabor1 store];
		}
		else if (frame >= stim1StartFrame && frame < postStartFrame) {
			if ([gabor0 contrast] > 0) {
				[gabor0 setFrame:frameNumber];	// advance for temporal modulation
				[gabor0 draw];
			}
			if ([gabor1 contrast] > 0) {
				[gabor1 setFrame:frameNumber];	// advance for temporal modulation
				[gabor1 draw];
			}
			if (frame == stim1StartFrame) {
				stimulusValue0 = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue0 : 0;
				[[task dataDoc] putEvent:@"intervalTwo" withData:&stimulusValue0];
				[[task dataDoc] putEvent:@"stimulusOn" withData:&frame];
				[digitalOut outputEvent:CER_MSPP_stim1_start withData:trial_tally_this_file]; //Modification to drop event stamps into Cerebus system
			}
		}
		else if (frame == postStartFrame) {
			[[task dataDoc] putEvent:@"stimulusOff" withData:&frame];
			[[task dataDoc] putEvent:@"postStimuli"];
		}
		[fixTargets makeObjectsPerformSelector:@selector(draw)];
        [[NSOpenGLContext currentContext] flushBuffer];
        glFinish();
        [monitor recordEvent];
		if (abortFlag) {
			break;
		}
    }
	[gabor0 restore];
	[gabor1 restore];
	[plaid restore];
	
	// Clear the display and leave the back buffer cleared
	
    glClear(GL_COLOR_BUFFER_BIT);
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	
	[[task stimWindow] unlock];
	
	// The temporal counterphase might have changed some settings.  We restore these here.
	
	stimulusOn = abortFlag = NO;
    [threadPool release];
}

/*
- (void)doStimulusPresentation;
{
    NSAutoreleasePool *threadPool;
    long frame, stimFrames, colorCuePC;

    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	[monitor reset]; 
	
// Set up the calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

	[gabor0 store];
	[gabor1 store];
	[plaid store];
//	[gabor0 setContrast:contrast0 / 100.0];					// set new contrast
//	[gabor1 setContrast:contrast1 / 100.0];					// set new contrast
	colorCuePC = [[task defaults] integerForKey:MSPPColorCuePCKey];
	[gabor0 setKdlThetaDeg:90.0 * (1 - colorCuePC / 100.0)];
	[gabor1 setKdlThetaDeg:90.0 * (1 - colorCuePC / 100.0)];
	if (colorCuePC == 0) {
		[gabor0 setSpatialPhaseDeg:[[task defaults] floatForKey:MSPP0SpatialPhaseDegKey]];
		[gabor1 setSpatialPhaseDeg:[[task defaults] floatForKey:MSPP1SpatialPhaseDegKey]];
	}
	else {
		[gabor0 setKdlPhiDeg:((stimulusInterval == 0) ? 0.0 : 180.0)];		// axis with red 0¡ and green 180¡ phase
		[gabor1 setKdlPhiDeg:((stimulusInterval == 0) ? 0.0 : 180.0)];		// axis with red 0¡ and green 180¡ phase
		[gabor0 setSpatialPhaseDeg:90.0];					// use bright phase
		[gabor1 setSpatialPhaseDeg:90.0];					// use bright phase
	}
	[gabor0 makeDisplayLists];								// use OpenGL display lists to speed things up
	[gabor1 makeDisplayLists];								// use OpenGL display lists to speed things up
	[self loadPlaidValues];
	 
	stimFrames = durationMS / 1000.0 * ((display.frameRateHz > 0) ? display.frameRateHz : 60.0);

    for (frame = 0; frame < stimFrames; frame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		[plaid setFrame:[NSNumber numberWithLong:frame]];
		[plaid draw];
		if ([gabor0 contrast] > 0) {
			[gabor0 setFrame:[NSNumber numberWithLong:frame]];	// advance for temporal modulation
			[gabor0 draw];
		}
		if ([gabor1 contrast] > 0) {
			[gabor1 setFrame:[NSNumber numberWithLong:frame]];	// advance for temporal modulation
			[gabor1 draw];
		}
		[fixTargets makeObjectsPerformSelector:@selector(draw)];
        [[NSOpenGLContext currentContext] flushBuffer];
        glFinish();
        [monitor recordEvent];
		if (frame == 0) {
			[[task dataDoc] putEvent:@"stimulusOn" withData:&frame];
		}
		if (abortFlag) {
			break;
		}
    }
	[gabor0 restore];
	[gabor1 restore];
	[plaid restore];

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
	[plaid draw];
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	[[task dataDoc] putEvent:@"stimulusOff" withData:&frame];

	[[task stimWindow] unlock];
	
// The temporal counterphase might have changed some settings.  We restore these here.

	stimulusOn = abortFlag = NO;
    [threadPool release];
}
*/
- (void)erase;
{
	[[task stimWindow] lock];
    glClearColor(kMidGray, kMidGray, kMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[self loadPlaidValues];
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (LLGabor *)gabor0;
{
	return gabor0;
}

- (LLGabor *)gabor1;
{
	return gabor1;
}

- (id)init;
{
	NSArray *gaborKeys;
	NSEnumerator *enumerator;
	NSString *key;
	 
	if (!(self = [super init])) {
		return nil;
	}
	display = [[[task stimWindow] displays] displayParameters:[[task stimWindow] displayIndex]];
	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID 
					description:@"Stimulus frame intervals"] autorelease];
	[[task monitorController] addMonitor:monitor];
	[monitor setTargetIntervalMS:1000.0 / display.frameRateHz];

// Create and initialize a gabor stimulus

	gaborKeys = [NSArray arrayWithObjects:
				 MSPP0AzimuthDegKey, MSPP0ElevationDegKey, MSPP0KdlPhiDegKey, MSPP0KdlThetaDegKey, 
				 MSPP0DirectionDegKey, MSPP0RadiusDegKey, MSPP0SigmaDegKey, MSPP0SpatialFreqCPDKey, 
				 MSPP0SpatialPhaseDegKey, MSPP0TemporalFreqHzKey, 
				 MSPP1AzimuthDegKey, MSPP1ElevationDegKey, MSPP1KdlPhiDegKey, MSPP1KdlThetaDegKey, 
				 MSPP1DirectionDegKey, MSPP1RadiusDegKey, MSPP1SigmaDegKey, MSPP1SpatialFreqCPDKey, 
				 MSPP1SpatialPhaseDegKey, MSPP1TemporalFreqHzKey, 
				 nil];
						
	gabor0 = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor0 setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	enumerator = [gaborKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		if ([key hasPrefix:@"MSPP0"]) {
			[gabor0 setValue:[[task defaults] valueForKey:key] 
					 forKey:[LLTextUtil stripPrefixAndDecapitalize:key prefix:@"MSPP0"]];
		}
	}
	gabor1 = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor1 setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	enumerator = [gaborKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		if ([key hasPrefix:@"MSPP1"]) {
			[gabor1 setValue:[[task defaults] valueForKey:key] 
					  forKey:[LLTextUtil stripPrefixAndDecapitalize:key prefix:@"MSPP1"]];
		}
	}
	plaid = [[LLPlaid alloc] init];
	[plaid setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	[plaid setAzimuthDeg:0.0 elevationDeg:0.0];
	[plaid setRadiusDeg:100.0];
	[plaid setSigmaDeg:100.0];
	[plaid setTemporalModulation0:kLLPlaidCounterPhase];
	[plaid setTemporalModulation1:kLLPlaidCounterPhase];
	[self loadPlaidValues];

	fixSpot = [[LLFixTarget alloc] init];
	targetSpot0 = [[LLFixTarget alloc] init];
	[targetSpot0 setAzimuthDeg:-2.0];				// move off center of screen;
	targetSpot1 = [[LLFixTarget alloc] init];
	[targetSpot1 setAzimuthDeg:2.0];				// move off center of screen;
	fixTargets = [[NSArray alloc] initWithObjects:fixSpot, targetSpot0, targetSpot1, nil];

// Register for notifications about changes to the gabor settings

	enumerator = [gaborKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self 
			forKeyPath:[NSString stringWithFormat:@"values.%@", key]
			options:NSKeyValueObservingOptionNew context:nil];
	}
	return self;
}

- (void)loadGaborsForInterval:(long)interval;
{
	long contrast0, contrast1;
	
	contrast0 = (trial.stimulusInterval == interval) ? trial.stimulusValue0 : 0;
	contrast1 = (trial.stimulusInterval == interval) ? trial.stimulusValue1 : 0;
	[gabor0 setContrast:contrast0 / 100.0];					// set new contrast
	[gabor1 setContrast:contrast1 / 100.0];					// set new contrast
	[gabor0 setSpatialPhaseDeg:90.0];						// use bright phase
	[gabor1 setSpatialPhaseDeg:90.0];						// use bright phase
	[gabor0 makeDisplayLists];								// use OpenGL display lists to speed things up
	[gabor1 makeDisplayLists];								// use OpenGL display lists to speed things up
}

- (void)loadPlaidValues; 
{
	[plaid setContrast0:([[task defaults] floatForKey:MSPP2ContrastKey] / 100.0)];
	[plaid setContrast1:([[task defaults] floatForKey:MSPP2ContrastKey] / 100.0)];
	[plaid setSpatialFreqCPD0:[[task defaults] floatForKey:MSPP2SpatialFreqCPDKey]];
	[plaid setSpatialFreqCPD1:[[task defaults] floatForKey:MSPP2SpatialFreqCPDKey]];
	[plaid setDirectionDeg0:[[task defaults] floatForKey:MSPP2DirectionDegKey]];
	[plaid setDirectionDeg1:([[task defaults] floatForKey:MSPP2DirectionDegKey] + 90.0)];
	[plaid setTemporalFreqHz0:[[task defaults] floatForKey:MSPP2TemporalFreqHzKey]];
	[plaid setTemporalFreqHz1:[[task defaults] floatForKey:MSPP2TemporalFreqHzKey]];
	[plaid setSpatialPhaseDeg0:90.0];						// Put fixation on bright plaid peak
	[plaid setSpatialPhaseDeg1:90.0];	
}

- (LLIntervalMonitor *)monitor {

	return monitor;
}

// Respond to changes in the gabor parameters

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	NSString *key, *gaborKey, *prefix, *event;
	LLGabor *gPtr;
	unichar c;
	id value;
	
	key = [keyPath pathExtension];
	c = [key characterAtIndex:4];					// Gabor 1 or Gabor 0?
	if (c == '0') {
		prefix = @"MSPP0";
		event = @"gabor0";
		gPtr = [stimuli gabor0];
	}
	else if (c == '1') {
		prefix = @"MSPP1";
		event = @"gabor1";
		gPtr = [stimuli gabor1];
	}
	else {
		return;
	}
	gaborKey = [LLTextUtil stripPrefixAndDecapitalize:key prefix:prefix];
	value = [[task defaults] valueForKey:key];				// all gabor values are floats
	if ([value floatValue] != [[gPtr valueForKey:gaborKey] floatValue]) {
		[gPtr setValue:value forKey:gaborKey]; 
		[[task dataDoc] putEvent:event withData:(char *)[gPtr gaborData]];
		requestReset();
	}
}

- (void)runStimuli;
{
	if (stimulusOn) {
		return;
	}
	stimulusOn = YES;
	[NSThread detachNewThreadSelector:@selector(doStimulation) toTarget:self
						   withObject:nil];
}

/*
- (void)runContrast0:(double)stimContrast0 contrast1:(double)stimContrast1 duration:(long)stimDurationMS 
			interval:(long)interval;
{
//	contrast0 = stimContrast0;
//contrast1 = stimContrast1;
	durationMS = stimDurationMS;
	stimulusInterval = interval;
	
	if (stimulusOn) {
		return;
	}
	stimulusOn = YES;
   [NSThread detachNewThreadSelector:@selector(doStimulusPresentation) toTarget:self
				withObject:nil];
}
*/
- (void)setFixSpot:(BOOL)state {

	[fixSpot setState:state];
	if (state) {
		[fixSpot setOuterRadiusDeg:[[task defaults] floatForKey:MSPPFixSpotSizeDegKey]];
		[self displayFixTargets];
	}
}

- (void)setTargets:(BOOL)state contrast0:(long)targetContrast0 contrast1:(long)targetContrast1;
{
	double radiusDeg;
	
	[targetSpot0 setState:state];
	[targetSpot1 setState:state];
	if (state) {
		if ([[task defaults] boolForKey:MSPPColorCuePCKey]) {			// red & green targets when color cued
			[targetSpot0 setOnRed:kAdjusted(kTargetRed, targetContrast0)  green:kAdjusted(0, targetContrast0)
						blue:kAdjusted(0, targetContrast0)];
			[targetSpot1 setOnRed:kAdjusted(0, targetContrast1)  green:kAdjusted(kTargetGreen * 0.90, targetContrast1)
						blue:kAdjusted(0, targetContrast1)];
		}
		else {													// just contrast adjusted, otherwise
			[targetSpot0 setOnRed:kAdjusted(kTargetRed, targetContrast0)  green:kAdjusted(kTargetGreen, targetContrast0)
						blue:kAdjusted(kTargetBlue, targetContrast0)];
			[targetSpot1 setOnRed:kAdjusted(kTargetRed, targetContrast1)  green:kAdjusted(kTargetGreen, targetContrast1)
						blue:kAdjusted(kTargetBlue, targetContrast1)];
		}
		radiusDeg = [[task defaults] floatForKey:MSPPRespSpotSizeDegKey];
		[targetSpot0 setOuterRadiusDeg:radiusDeg];
		[targetSpot0 setInnerRadiusDeg:radiusDeg / 2.0];
		[targetSpot0 setAzimuthDeg:[[task defaults] floatForKey:MSPPRespWindow0AziKey]];
		[targetSpot0 setElevationDeg:[[task defaults] floatForKey:MSPPRespWindow0EleKey]];
		[targetSpot1 setOuterRadiusDeg:radiusDeg];
		[targetSpot1 setInnerRadiusDeg:radiusDeg / 2.0];
		[targetSpot1 setAzimuthDeg:[[task defaults] floatForKey:MSPPRespWindow1AziKey]];
		[targetSpot1 setElevationDeg:[[task defaults] floatForKey:MSPPRespWindow1EleKey]];
		[self displayFixTargets];
	}
}

- (BOOL)stimulusOn;
{
	return stimulusOn;
}

@end
