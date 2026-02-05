/*
MSStimuli.m
Stimulus generation for Microstim
March 29, 2003 JHRM
*/

#import "MS.h"
#import "MSStimuli.h"
#import "UtilityFunctions.h"
#import "MSStateSystem.h"

#define kDefaultDisplayIndex	1		// Index of stim display when more than one display
#define kMainDisplayIndex		0		// Index of main stimulus display
#define kPixelDepthBits			32		// Depth of pixels in stimulus window
#define	stimWindowSizePix		250		// Height and width of stim window on main display

#define kMidGray				0.5//  I'm leaving this only b/c other parts of code (me not using) ask for it
#define kPI						(atan(1) * 4)
#define kTargetBlue				0.0
#define kTargetGreen			1.0
#define kTargetRed				1.0
#define kDegPerRad				57.295779513



#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

//sma: angle is defined in a trigonometrical manner (counterclockwise) 

NSString *stimulusMonitorID = @"Temporal Order";

@implementation MSStimuli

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
	long index,tiltIndex,pairIndex;
	NSArray *gaborKeys;
	NSString *key;
	NSEnumerator *enumerator;
	
	gaborKeys = [NSArray arrayWithObjects:MSAzimuthDegKey, MSElevationDegKey, MSKdlPhiDegKey, MSKdlThetaDegKey, 
						MSDirectionDegKey, MSRadiusDegKey, MSSigmaDegKey, MSSpatialFreqCPDKey, MSSpatialPhaseDegKey,
						MSTemporalFreqHzKey, nil];

	enumerator = [gaborKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self 
			forKeyPath:[NSString stringWithFormat:@"values.%@", key]];
	}
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[fixTargets release];
	[fixSpot release];
	 for (tiltIndex = 0; tiltIndex < 2; tiltIndex++) {
	   for (pairIndex = 0; pairIndex < 2; pairIndex++) {
		 for (index = 0; index < 2; index++) {
		 
			[stimuli[tiltIndex][pairIndex][index] release];
		   }
		}
	}
	[targetSpot0 release];
	[targetSpot1 release];
    [gabor release];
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
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (DisplayParam *)displayParameters {

	return &display;
}
/*
- (void) doStimulusPresentation;
{
    NSAutoreleasePool *threadPool;
    long frame, stimFrames, colorCuePC;

    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	
// Set up the calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

//	[gabor store];
//	[gabor setContrast:contrast / 100.0];					// set new contrast
//	colorCuePC = [[task defaults] integerForKey:MSColorCuePCKey];
//	[gabor setKdlThetaDeg:90.0 * (1 - colorCuePC / 100.0)];
//	if (colorCuePC == 0) {
//		[gabor setSpatialPhaseDeg:[[task defaults] floatForKey:MSSpatialPhaseDegKey]];
//	}
//	else {
//		[gabor setKdlPhiDeg:((stimulusInterval == 0) ? 0.0 : 180.0)];		// axis with red 0¡ and green 180¡ phase
//		[gabor setSpatialPhaseDeg:90.0];					// use bright phase
//	}
//	[gabor makeDisplayLists];								// use OpenGL display lists to speed things up

	stimFrames = durationMS / 1000.0 * ((display.frameRateHz > 0) ? display.frameRateHz : 60.0);

  
	for (frame = 0; frame < stimFrames; frame++) {
//		[gabor setFrame:[NSNumber numberWithLong:frame]];	// advance for temporal modulation
        [gabor draw];
		[fixTargets makeObjectsPerformSelector:@selector(draw)];
        [[NSOpenGLContext currentContext] flushBuffer];
        glFinish();
		if (frame == 0) {
			[[task dataDoc] putEvent:@"stimulusOn" withData:&frame];
		}
    }
	[gabor restore];

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	[[task dataDoc] putEvent:@"stimulusOff" withData:&frame];

	[[task stimWindow] unlock];
	
// The temporal counterphase might have changed some settings.  We restore these here.

	stimulusOn = NO;
	[threadPool release];
}
*/

- (void)drawStimuli; //simply draws the stimuli without tight control of the frames
{
	
    long index, pairIndex,tiltIndex;

// Set up the calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

    glClear(GL_COLOR_BUFFER_BIT);

	for (tiltIndex = 0; tiltIndex < 2; tiltIndex++) {
		for (pairIndex = 0; pairIndex < 2; pairIndex++) {
			for (index = 0; index < 2; index++) {
				[stimuli[tiltIndex][pairIndex][index] draw];
				
		   }
		}
	}
	
	if (eraseFP==NO) {
	  [fixTargets makeObjectsPerformSelector:@selector(draw)];
	}
	[[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	[[task stimWindow] unlock];
}


- (void)frameDrawStimuli; //draws stimulus 1 and stimulus 2 in a tight loop frame by frame
{
	
	NSAutoreleasePool *threadPool; 
    long index; 
	long pairIndex=trial.tiltAnglePairFirstLong;
	long tiltIndex;
	long stimFrames,frame;
	double flushTimeS[10], monitorTimeS[10], eventTimeS[10];
	//float fValue;
	
	threadPool = [[NSAutoreleasePool alloc] init];		
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	
	// Set up the calibration, including the offset then present the stimulus sequence
	
	[[task stimWindow] lock];
	
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
	
	stimFrames = ceil(abs(trial.SOAMS) / 1000.0 * display.frameRateHz);

// Kludge to stop the first frame and second frame from having too small an interval.
// Not well understood. (written by JHRM)
	
	glClear(GL_COLOR_BUFFER_BIT);//sma added 092309
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
	[[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	[monitor reset];
	
	for (frame = 0; frame < stimFrames; frame++) {
		glClear(GL_COLOR_BUFFER_BIT);//sma added 092309
		for (tiltIndex = 0; tiltIndex < 2; tiltIndex++) {
			for (index = 0; index < 2; index++) {
			  [stimuli[tiltIndex][pairIndex][index] draw];
			}
		}
		[fixTargets makeObjectsPerformSelector:@selector(draw)];
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		if (frame < 10) {
			flushTimeS[frame] = [LLSystemUtil getTimeS];
		}
		[monitor recordEvent];
		if (frame < 10) {
			monitorTimeS[frame] = [LLSystemUtil getTimeS];
		}
		if (frame == 0) {
			[[task dataDoc] putEvent:@"stimOneOn"];
		}
	//	lValue=frame;
//		[[task dataDoc] putEvent:@"frameOn"  withData:&lValue];
		[[task dataDoc] putEvent:@"frameOn"];
		if (frame < 10) {
				eventTimeS[frame] = [LLSystemUtil getTimeS];
		}
	}
	for (frame = 0; frame < 1; frame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		for (tiltIndex = 0; tiltIndex < 2; tiltIndex++) {
			for (index = 0; index < 2; index++) {
				[stimuli[tiltIndex][pairIndex][index] draw];
				[stimuli[tiltIndex][1-pairIndex][index] draw];
			}
		}
		[fixTargets makeObjectsPerformSelector:@selector(draw)];
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
	    [monitor recordEvent]; 
		[[task dataDoc] putEvent:@"stimTwoOn"]; 

	}
	NSLog(@"trial No is %d", myParameters.totalTrialsDone);
	/*
	for (frame = 0; frame < MIN(stimFrames, 10); frame++) {
		NSLog(@"Frame %d: Frame Inc MS %.1f, monitor Inc MS %.0f, eventTime Inc MS %.0f",
			  frame, 
			  (frame == 0) ? -1 : (flushTimeS[frame] - flushTimeS[frame - 1])  * 1000.0, 
			  (monitorTimeS[frame] - flushTimeS[frame]) * 1000.0, 
			  (eventTimeS[frame] - flushTimeS[frame]) * 1000.0);
	
		fValue=(frame == 0) ? -1 : (flushTimeS[frame] - flushTimeS[frame - 1])  * 1000.0;
		[[task dataDoc] putEvent:@"frameIncMS"  withData:&fValue];
		fValue= (monitorTimeS[frame] - flushTimeS[frame]) * 1000.0;
		[[task dataDoc] putEvent:@"monitorIncMS"  withData:&fValue];
		fValue=(eventTimeS[frame] - flushTimeS[frame]) * 1000.0;
		[[task dataDoc] putEvent:@"eventTimeIncMS"  withData:&fValue];
		
	  }	
	*/
//	[[task dataDoc] putEvent:@"stimOn"];//sma moved to here 091609
	[[task stimWindow] unlock];
	[threadPool release];
}

- (void)drawZeroSOA;
{
	
	NSAutoreleasePool *threadPool; 
    long index; 
	long tiltIndex;
	long frame;
	long pairIndex=trial.tiltAnglePairFirstLong;
	
	threadPool = [[NSAutoreleasePool alloc] init];		
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	
	// Set up the calibration, including the offset then present the stimulus sequence
	
	[[task stimWindow] lock];
	
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
	
	// Kludge to stop the first frame and second frame from having too small an interval.
	// Not well understood.
	
	glClear(GL_COLOR_BUFFER_BIT);//sma added 092309
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
	[[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	[monitor reset];
	
	for (frame = 0; frame < 2; frame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		for (tiltIndex = 0; tiltIndex < 2; tiltIndex++) {
			for (index = 0; index < 2; index++) {
				[stimuli[tiltIndex][pairIndex][index] draw];
				[stimuli[tiltIndex][1-pairIndex][index] draw];
				//stimuli[tiltIndex][pairIndex][index]
			}
		}
		[fixTargets makeObjectsPerformSelector:@selector(draw)];
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		[monitor recordEvent];
		if (frame == 0) {
			[[task dataDoc] putEvent:@"stimOneOn"];
	    	[[task dataDoc] putEvent:@"stimTwoOn"];
		}
	}
		
//	[[task dataDoc] putEvent:@"stimOn"];//sma moved to here 091609
	[[task stimWindow] unlock];
	[threadPool release];
}


- (void)erase;
{
	[[task stimWindow] lock];
	float colorGrayBackGroundFloat= [[task defaults] floatForKey:MSGrayBackGroundFractKey]; //sma added for changing the background color to black
	glClearColor(colorGrayBackGroundFloat, colorGrayBackGroundFloat, colorGrayBackGroundFloat, 0);
	// glClearColor(kMidGray, kMidGray, kMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (id)init;
{
	long tiltIndex, index, pairIndex;
	NSArray *gaborKeys;
	NSEnumerator *enumerator;
	NSString *key;
	 
	if (!(self = [super init])) {
		return nil;
	}
	display = [[[task stimWindow] displays] displayParameters:[[task stimWindow] displayIndex]];
	monitor= [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID
										description:@"Stimulus frame intervals"] autorelease];//sma added 09/17/09
	[[task monitorController] addMonitor:monitor];//sma added 09/17/09
	[monitor setTargetIntervalMS:1000.0 / display.frameRateHz];//sma added 09/17/09


// Create and initialize a gabor stimulus

	gaborKeys = [NSArray arrayWithObjects:MSAzimuthDegKey, MSElevationDegKey, MSKdlPhiDegKey, MSKdlThetaDegKey, 
						MSDirectionDegKey, MSRadiusDegKey, MSSigmaDegKey, MSSpatialFreqCPDKey, MSSpatialPhaseDegKey,
						MSTemporalFreqHzKey, nil];
						
	gabor = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	enumerator = [gaborKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[gabor setValue:[[task defaults] valueForKey:key] 
			forKey:[LLTextUtil stripPrefixAndDecapitalize:key prefix:@"MS"]];
	}
	for (tiltIndex = 0; tiltIndex < 2; tiltIndex++) {
		for (pairIndex = 0; pairIndex < 2; pairIndex++) {
			for (index = 0; index < 2; index++) {
				stimuli[tiltIndex][pairIndex][index] = [[LLFixTarget alloc] init];
		   }
		}
	}
	
	fixSpot = [[LLFixTarget alloc] init];
//	targetSpot0 = [[LLFixTarget alloc] init];
//	[targetSpot0 setAzimuthDeg:-2.0];  //sma: Amy-specific	
//	targetSpot1 = [[LLFixTarget alloc] init];
//	[targetSpot1 setAzimuthDeg:2.0];	//sma: Amy-specific
	
	fixTargets = [[NSArray alloc] initWithObjects:fixSpot, nil];

// Register for notifications about changes to the gabor settings

	enumerator = [gaborKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self 
			forKeyPath:[NSString stringWithFormat:@"values.%@", key]
			options:NSKeyValueObservingOptionNew context:nil];
	}
	return self;
}

- (LLIntervalMonitor *)monitor {

	return monitor; //sma added 09/17/09
}

// Respond to changes in the gabor parameters

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	NSString *key, *gaborKey;
	id value;

	key = [keyPath pathExtension];
	gaborKey = [LLTextUtil stripPrefixAndDecapitalize:key prefix:@"MS"];
	value = [[task defaults] valueForKey:key];				// all gabor values are floats
	if ([value floatValue] != [[gabor valueForKey:gaborKey] floatValue]) {
		[gabor setValue:value forKey:gaborKey]; 
		[[task dataDoc] putEvent:@"gabor" withData:(char *)[gabor gaborData]];
		requestReset();
	}
}

- (void)runContrast:(double)stimContrast duration:(long)stimDurationMS interval:(long)interval;
{
	contrast = stimContrast;
	durationMS = stimDurationMS;
	stimulusInterval = interval;
	
	if (stimulusOn) {
		return;
	}
	stimulusOn = YES;
   [NSThread detachNewThreadSelector:@selector(doStimulusPresentation) toTarget:self
				withObject:nil];
}

- (void)setFixSpot:(BOOL)state {

	[fixSpot setState:state];
	if (state) {
		[fixSpot setOuterRadiusDeg:[[task defaults] floatForKey:MSFixSpotSizeDegKey]];
		[fixSpot setOnRed:0.0  green:1.0  blue:0.0];
		
		[self displayFixTargets];
	}
	else {
		[fixSpot setOuterRadiusDeg:0];
		[self displayFixTargets];	
	}
		
}

- (void)setStimuli:(long)pairIndex whichTilt:(long)tiltIndex toColor:(NSColor *)newColor;
{
	long index;
	
	for (index = 0; index < 2; index++) {
		[stimuli[tiltIndex][pairIndex][index] setForeColor:newColor];
	}
	
	//- (void)setFixTargetColor:(NSColor *)newColor;

}

-(void)configureStimuli;

{
	long index;
	long pairIndex, tiltIndex,tiltsUsed;
	float newRadius = [[task defaults] floatForKey:MSStimRadiusDegKey];
	float dist= [[task defaults] floatForKey:MSDistDegKey];
	float Xc= [[task defaults] floatForKey:MSStimCenterAzimuthDegKey];
	float Yc= [[task defaults] floatForKey:MSStimCenterElevDegKey];
	float tiltDeg= [[task defaults] floatForKey:MSStimTiltDegKey];
	float tiltRadian = tiltDeg * kPI/180; 
	float tilt;

	for (tiltIndex = 0; tiltIndex < 2; tiltIndex++) {	
		for (pairIndex = 0; pairIndex < 2; pairIndex++) {
			for (index = 0; index < 2; index++) {
				[stimuli[tiltIndex][pairIndex][index] setInnerRadiusDeg:0.0];
				[stimuli[tiltIndex][pairIndex][index] setOuterRadiusDeg:newRadius];
			 }
		}
	}
		
	if  ([[task defaults] boolForKey:MSUsePiFourthRotatedStimulusPairKey]) {
		tiltsUsed=1;
	//	stimDesc.usePiFourthRotatedStimulusPair=0;
	  //  tiltsUsed=2;
	 //	stimDesc.usePiFourthRotatedStimulusPair=1;
	}
	else {
		tiltsUsed=1;
	//	stimDesc.usePiFourthRotatedStimulusPair=0;
	}
	
	myParameters.tiltsUsed=tiltsUsed;
	//NSLog(@"myParameters.tiltsUsed  hastesh mosaaviye %d",myParameters.tiltsUsed);

	for (index = 0; index <  2; index++) {
		tilt= tiltRadian +  (float)index * kPI/4;
		myParameters.tiltArray[index]=tilt;
		
		[stimuli[index][0][0] setAzimuthDeg: Xc + dist*cos(tilt)];
		[stimuli[index][0][1] setAzimuthDeg: Xc + dist*cos(tilt + kPI)];
		[stimuli[index][0][0] setElevationDeg: Yc + dist*sin(tilt)];
		[stimuli[index][0][1] setElevationDeg: Yc + dist*sin(tilt + kPI)];
						
		[stimuli[index][1][0] setAzimuthDeg: Xc +  dist*cos(tilt + kPI/2)];
		[stimuli[index][1][1] setAzimuthDeg: Xc +  dist*cos(tilt + 3*kPI/2)];
		[stimuli[index][1][0] setElevationDeg: Yc + dist*sin(tilt + kPI/2)];
		[stimuli[index][1][1] setElevationDeg: Yc + dist*sin(tilt + 3*kPI/2)];
	}
stimDesc.stimRadiusDeg=	newRadius;
stimDesc.distDeg=  dist;
stimDesc.stimCenterAzimuthDeg= Xc;
stimDesc.stimCenterElevDeg= Yc;
stimDesc.stimTiltDeg= tiltDeg;
//stimDesc.stimColGreenFract=colorGreenFloat;
//stimDesc.stimColWhiteFract=colorWhiteFloat;
//stimDesc.stimColDimGreenFract=colorDimGreenFloat;
//stimDesc.stimColDimBackGroundFract=colorDimBackGroundFloat;

}

- (void)setStimuli:(long)pairIndex whichTilt:(long)tiltIndex toState:(BOOL)state;
{
	long index;
	
	for (index = 0; index < 2; index++) {
		[stimuli[tiltIndex][pairIndex][index] setState:state];
	}
}

- (void)setTargets:(BOOL)state contrast0:(long)contrast0 contrast1:(long)contrast1 {

	double radiusDeg;

	[targetSpot0 setState:state];
	[targetSpot1 setState:state];
	if (state) {
		if ([[task defaults] boolForKey:MSColorCuePCKey]) {			// red & green targets when color cued
			[targetSpot0 setOnRed:kAdjusted(kTargetRed, contrast0)  green:kAdjusted(0, contrast0)
						blue:kAdjusted(0, contrast0)];
			[targetSpot1 setOnRed:kAdjusted(0, contrast1)  green:kAdjusted(kTargetGreen * 0.90, contrast1)
						blue:kAdjusted(0, contrast1)];
		}
		else {													// just contrast adjusted, otherwise
			[targetSpot0 setOnRed:kAdjusted(kTargetRed, contrast0)  green:kAdjusted(kTargetGreen, contrast0)
						blue:kAdjusted(kTargetBlue, contrast0)];
			[targetSpot1 setOnRed:kAdjusted(kTargetRed, contrast1)  green:kAdjusted(kTargetGreen, contrast1)
						blue:kAdjusted(kTargetBlue, contrast1)];
		}
		radiusDeg = [[task defaults] floatForKey:MSRespSpotSizeDegKey];
		[targetSpot0 setOuterRadiusDeg:radiusDeg];
		[targetSpot0 setInnerRadiusDeg:radiusDeg / 2.0];
		[targetSpot0 setAzimuthDeg:[[task defaults] floatForKey:MSRespWindow0AziKey]]; 
		[targetSpot0 setElevationDeg:[[task defaults] floatForKey:MSRespWindow0EleKey]]; 
		[targetSpot1 setOuterRadiusDeg:radiusDeg];
		[targetSpot1 setInnerRadiusDeg:radiusDeg / 2.0];
		[targetSpot1 setAzimuthDeg:[[task defaults] floatForKey:MSRespWindow1AziKey]]; 
		[targetSpot1 setElevationDeg:[[task defaults] floatForKey:MSRespWindow1EleKey]]; 
		[self displayFixTargets]; 
	}
}

- (BOOL)stimulusOn;
{
	return stimulusOn;
}

@end
