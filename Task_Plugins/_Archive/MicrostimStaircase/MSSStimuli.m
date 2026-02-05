/*
MSSStimuli.m
Stimulus generation for MicrostimStaircase
March 29, 2003 JHRM
*/

#import "MSS.h"
#import "MSSStimuli.h"
#import "UtilityFunctions.h"

#define kDefaultDisplayIndex	1		// Index of stim display when more than one display
#define kMainDisplayIndex		0		// Index of main stimulus display
#define kPixelDepthBits			32		// Depth of pixels in stimulus window
#define	stimWindowSizePix		250		// Height and width of stim window on main display

#define kTargetBlue				0.0
#define kTargetGreen			1.0
#define kMidGray				0.5
#define kPI						(atan(1) * 4)
#define kTargetRed				1.0
#define kDegPerRad				57.295779513

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"MicrostimStaircase Stimulus";

@implementation MSSStimuli

- (BOOL)backgroundReady;
{
	return !makingBackground;
}

- (void)blackScreen;
{
	[[task stimWindow] lock];
    glClearColor(0, 0, 0, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (void) dealloc;
{
	NSArray *gaborKeys;
	NSString *key;
	NSEnumerator *enumerator;
	
	gaborKeys = [NSArray arrayWithObjects:MSSAzimuthDegKey, MSSElevationDegKey, MSSKdlPhiDegKey, MSSKdlThetaDegKey, 
						MSSDirectionDegKey, MSSRadiusDegKey, MSSSigmaDegKey, MSSSpatialFreqCPDKey, MSSSpatialPhaseDegKey,
						MSSTemporalFreqHzKey, nil];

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
    [gabor release];
	[backgroundTexture release];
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
	if ([[task defaults] integerForKey:MSSBackgroundIndexKey] == kTextureBackground) {
		[backgroundTexture draw];
	}
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (DisplayParam *)displayParameters {

	return &display;
}

- (void)doMakeBackground;
{
    NSAutoreleasePool *threadPool;

    threadPool = [[NSAutoreleasePool alloc] init];			// create a threadPool for this thread

	[[task stimWindow] lock];
	[backgroundTexture setSeed:rand()];						// force a new texture
	[backgroundTexture updateNoiseTexture];
	[[task stimWindow] unlock];
	makingBackground = NO;
 
	[threadPool release];
}

- (void)doStimulusPresentation;
{
    NSAutoreleasePool *threadPool;
    long frame, stimFrames;

    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	[monitor reset]; 
	
// Set up the calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
	[gabor setContrast:contrast / 100.0];					// set new contrast
    [gabor setSpatialPhaseDeg:[[task defaults] floatForKey:MSSSpatialPhaseDegKey]];
	[gabor makeDisplayLists];								// use OpenGL display lists to speed things up
	if ([[task defaults] integerForKey:MSSBackgroundIndexKey] == kTextureBackground) {
		[backgroundTexture makeDisplayLists];
	}
	stimFrames = durationMS / 1000.0 * ((display.frameRateHz > 0) ? display.frameRateHz : 60.0);

	[gabor store];
    for (frame = 0; frame < stimFrames; frame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		if ([[task defaults] integerForKey:MSSBackgroundIndexKey] == kTextureBackground) {
			[backgroundTexture draw];
		}
		[gabor setFrame:[NSNumber numberWithLong:frame]];	// advance for temporal modulation
	
// A blank stimulus is visible on texture fields, so we skip that case

		if (contrast > 0 || [[task defaults] integerForKey:MSSBackgroundIndexKey] != kTextureBackground) {
			[gabor draw];
		}
		[fixTargets makeObjectsPerformSelector:@selector(draw)];
        [[NSOpenGLContext currentContext] flushBuffer];
        glFinish();
        [monitor recordEvent];
		if (frame == 0) {
			[[task dataDoc] putEvent:@"stimulusOn" withData:&frame];
		}
    }
	[gabor restore];

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
	if ([[task defaults] integerForKey:MSSBackgroundIndexKey] == kTextureBackground) {
		[backgroundTexture draw];
	}
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	[[task dataDoc] putEvent:@"stimulusOff" withData:&frame];

	[[task stimWindow] unlock];
	
// The temporal counterphase might have changed some settings.  We restore these here.

	stimulusOn = NO;
    [threadPool release];
}

- (void)erase;
{
	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
	[fixSpot setOnRed:1.0 green:1.0 blue:1.0];
	switch ([[task defaults] integerForKey:MSSBackgroundIndexKey]) {
	case kBlackBackground:
		glClearColor(0, 0, 0, 0);
		glClear(GL_COLOR_BUFFER_BIT);
		break;
	case kGrayBackground:
		glClearColor(kMidGray, kMidGray, kMidGray, 0);
		glClear(GL_COLOR_BUFFER_BIT);
		break;
	case kWhiteBackground:
		glClearColor(1.0, 1.0, 1.0, 0);
		[fixSpot setOnRed:0.0 green:0.0 blue:0.0];
		glClear(GL_COLOR_BUFFER_BIT);
		break;
	case kTextureBackground:
		glClearColor(kMidGray, kMidGray, kMidGray, 0);
		glClear(GL_COLOR_BUFFER_BIT);
		[backgroundTexture draw];
		break;
	}
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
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

	gaborKeys = [NSArray arrayWithObjects:MSSAzimuthDegKey, MSSElevationDegKey, MSSKdlPhiDegKey, MSSKdlThetaDegKey, 
						MSSDirectionDegKey, MSSRadiusDegKey, MSSSigmaDegKey, MSSSpatialFreqCPDKey, MSSSpatialPhaseDegKey,
						MSSTemporalFreqHzKey, nil];
						
	gabor = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	enumerator = [gaborKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[gabor setValue:[[task defaults] valueForKey:key] 
			forKey:[LLTextUtil stripPrefixAndDecapitalize:key prefix:@"MSS"]];
	}

// Create and initialize the background texture

	backgroundTexture = [[LLNoise alloc] init];
	[backgroundTexture setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	[backgroundTexture setNoiseType:kOneOverFNoise];
	[backgroundTexture setOrientationBandDeg:180.0];
	[backgroundTexture setRadiusDeg:45.0];
	[backgroundTexture setSigmaDeg:10000.0];
	[backgroundTexture setSpatialFreqBandOct:4.0];
	
// Set the middle of the texture spatial frequency band to the display's middle

//	[backgroundTexture setSpatialFreqCPD:
//		exp(logf([[[task stimWindow] displays] highestSpatialFreqCPD:[[task stimWindow] displayIndex]]) +
//		logf([[[task stimWindow] displays] lowestSpatialFreqCPD:[[task stimWindow] displayIndex]])) / 2.0];
	[backgroundTexture setSpatialFreqCPD:0.5];

//	[backgroundTexture setSpatialFreqCPD:0.125];
		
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

- (void)makeNewBackground;
{
	if ([[task defaults] integerForKey:MSSBackgroundIndexKey] != kTextureBackground) {
		return;
	}
	if (makingBackground) {
		return;
	}
	makingBackground = YES;
	[NSThread detachNewThreadSelector:@selector(doMakeBackground) toTarget:self
			withObject:nil];
}

- (LLIntervalMonitor *)monitor {

	return monitor;
}

// Respond to changes in the gabor parameters

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	NSString *key, *gaborKey;
	id value;

	key = [keyPath pathExtension];
	gaborKey = [LLTextUtil stripPrefixAndDecapitalize:key prefix:@"MSS"];
	value = [[task defaults] valueForKey:key];				// all gabor values are floats
	if ([value floatValue] != [[gabor valueForKey:gaborKey] floatValue]) {
		[gabor setValue:value forKey:gaborKey]; 
		[[task dataDoc] putEvent:@"gabor" withData:(char *)[gabor gaborData]];
		requestReset();
	}
}

- (void)runContrast:(double)stimContrast duration:(long)stimDurationMS {

	contrast = stimContrast;
	durationMS = stimDurationMS;

	if (stimulusOn) {
		return;
	}
	stimulusOn = YES;
	[self erase];
	[NSThread detachNewThreadSelector:@selector(doStimulusPresentation) toTarget:self
			withObject:nil];
}

- (void)setFixSpot:(BOOL)state {

	[fixSpot setState:state];
	if (state) {
		[fixSpot setOuterRadiusDeg:[[task defaults] floatForKey:MSSFixSpotSizeDegKey]];
		[self displayFixTargets];
	}
}

- (void)setTargets:(BOOL)state contrast0:(long)contrast0 contrast1:(long)contrast1 {

	double radiusDeg;
	
	[targetSpot0 setState:state];
	[targetSpot1 setState:state];
	if (state) {
		[targetSpot0 setOnRed:kAdjusted(kTargetRed, contrast0)  green:kAdjusted(kTargetGreen, contrast0)
					blue:kAdjusted(kTargetBlue, contrast0)];
		[targetSpot1 setOnRed:kAdjusted(kTargetRed, contrast1)  green:kAdjusted(kTargetGreen, contrast1)
					blue:kAdjusted(kTargetBlue, contrast1)];
		radiusDeg = [[task defaults] floatForKey:MSSRespSpotSizeDegKey];
		[targetSpot0 setOuterRadiusDeg:radiusDeg];
		[targetSpot0 setInnerRadiusDeg:radiusDeg / 2.0];
		[targetSpot0 setAzimuthDeg:[[task defaults] floatForKey:MSSRespWindow0AziKey]];
		[targetSpot0 setElevationDeg:[[task defaults] floatForKey:MSSRespWindow0EleKey]];
		[targetSpot1 setOuterRadiusDeg:radiusDeg];
		[targetSpot1 setInnerRadiusDeg:radiusDeg / 2.0];
		[targetSpot1 setAzimuthDeg:[[task defaults] floatForKey:MSSRespWindow1AziKey]];
		[targetSpot1 setElevationDeg:[[task defaults] floatForKey:MSSRespWindow1EleKey]];
		[self displayFixTargets];
	}
}

- (BOOL)stimulusOn;
{
	return stimulusOn;
}

@end
