/*
SDTStimuli.m
Stimulus generation for SignalDetection2
March 29, 2003 JHRM
*/

#import "SDT.h"
#import "SDTStimuli.h"
#import "SDTDigitalOut.h"
#import <unistd.h>

#define kDefaultDisplayIndex	1	 	// Index of stim display when more than one display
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

NSString *stimulusMonitorID = @"SignalDetection2 Stimulus";

@implementation SDTStimuli

- (void) dealloc;
{
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[stimList release];
	[fixSpot release];
    [gabor1 release];
    [gabor0 release];
    [targetSpot release];
    [super dealloc];
}

- (void)doFixSettings;
{
	[fixSpot runSettingsDialog];
}

- (void)doGabor0Settings;
{
	[gabor0 runSettingsDialog];
}

- (void)doGabor1Settings;
{
	[gabor1 runSettingsDialog];
}

- (void)doOneStimType;
{
    long gaborFrame, frameRateHz;
	float originalDirDeg0, originalDirDeg1;
	double lastFinish = -1;
	NSColor *targetColor = [[targetSpot foreColor]retain];
    NSAutoreleasePool *threadPool;
	
    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	
    // Set up the stimulus calibration, including the offset then present the stimulus sequence
    
	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
    
    // Set up the gabors
    
	//originalDirDeg0 = [gabor0 directionDeg];			// Save for restore
	//originalDirDeg1 = [gabor1 directionDeg];
    
    // *Temporary Change*
    
     originalDirDeg0 = rand() % 180; // Thomas wanted to randomize base orientations every trial (2013-11-21)
     originalDirDeg1 = rand() % 180;
    
	[self loadGaborsWithStimDesc:&stimDescs[stimType]];
	frameRateHz = [[task stimWindow] frameRateHz];
    [targetSpot setState:YES];
    for (gaborFrame = 0; !abortStimuli; gaborFrame++) {
		glClear(GL_COLOR_BUFFER_BIT);
        [gabor0 directSetFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
        [gabor0 draw];
        [gabor1 directSetFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
        [gabor1 draw];
        [fixSpot draw];
        
        // targetSpot
        if (stimDescs[stimType].isTarget[0]) {
            [targetSpot setAzimuthDeg:[gabor0 azimuthDeg] elevationDeg:[gabor0 elevationDeg]];
            [targetSpot setForeColor:[targetColor colorWithAlphaComponent:[[task defaults] floatForKey:SDTTargetSpotAlphaKey]]];
            [targetSpot setOuterRadiusDeg:(float) 0.23/0.33 * [gabor0 sigmaDeg]]; // set the target radius proportional to the Gabor size
            [targetSpot draw];
        }
        else if (stimDescs[stimType].isTarget[1]){
            [targetSpot setAzimuthDeg:[gabor1 azimuthDeg] elevationDeg:[gabor1 elevationDeg]];
            [targetSpot setForeColor:[targetColor colorWithAlphaComponent:[[task defaults] floatForKey:SDTTargetSpotAlphaKey]]];
            [targetSpot setOuterRadiusDeg:(float) 0.23/0.33 * [gabor1 sigmaDeg]];
            [targetSpot draw];
        }
        
		if (lastFinish > 0) {
			if ([LLSystemUtil getTimeS] - lastFinish < 0.002) {
				usleep(2000);
			}
		}
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		lastFinish = [LLSystemUtil getTimeS];
		if (gaborFrame == 0) {
			[monitor reset];
		}
		else {
			[monitor recordEvent];
		}
		if (gaborFrame == 0) {
			[[task dataDoc] putEvent:@"stimulusOn" withData:&stimType];
            [[task dataDoc] putEvent:@"stimulusOnTime"];
            [[task dataDoc] putEvent:@"stimulus" withData:&stimDescs[stimType]];
			[digitalOut outputEvent:kStimulusOnDigitOutCode withData:stimType];
		}
		else if (gaborFrame == stimDescs[stimType].stimFrames) {
			[[task dataDoc] putEvent:@"stimulusOff" withData:&stimType];
            [[task dataDoc] putEvent:@"stimulusOffTime"];
            [digitalOut outputEvent:kStimulusOffDigitOutCode withData:stimType];
            break;
		}
    }
    
    // Clear the display and leave the back buffer cleared
    
    glClear(GL_COLOR_BUFFER_BIT);
    [fixSpot draw];                                             // fix spot remains between samples and tests
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
    
	[[task stimWindow] unlock];
	
    // The temporal counterphase might have changed some settings.  We restore these here.
    
	[gabor0 setDirectionDeg:originalDirDeg0];					// Restore gabor directions
	[gabor1 setDirectionDeg:originalDirDeg1];
	stimulusOn = abortStimuli = NO;
    
    [threadPool release];
}

- (void)dumpStimList;
{
	long stim;
	
	NSLog(@"\nIndex Dir0 Dir1");
    for (stim = kSampleStim; stim < kStimTypes; stim++) {
		NSLog(@"%4ld:\t%3.0f \t%3.0f\n", stimDescs[stim].stimType, stimDescs[stim].directionDeg[0],
                                stimDescs[stim].directionDeg[1]);
	}
	NSLog(@"\n");
}

- (void)erase;
{
	[[task stimWindow] lock];
    glClearColor(kMidGray, kMidGray, kMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT);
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

- (LLGabor *)gaborWithIndex:(long)index;
{
	switch (index) {
	case 0:
		return gabor0;
		break;
	case 1:
		return gabor1;
		break;
	default:
		return nil;
		break;
	}
	return nil;
}

- (id)init;
{
	float frameRateHz = [[task stimWindow] frameRateHz]; 
	
	if (!(self = [super init])) {
		return nil;
	}
	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID
                                         description:@"Stimulus frame intervals"] autorelease];
	[[task monitorController] addMonitor:monitor];
	[monitor setTargetIntervalMS:1000.0 / frameRateHz];
	stimList = [[NSMutableArray alloc] init];
	
// Create and initialize the visual stimuli

	gabor0 = [self initGabor];
	gabor1 = [self initGabor];
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot bindValuesToKeysWithPrefix:@"SDTFix"];
    targetSpot = [[LLFixTarget alloc] init];
	[targetSpot bindValuesToKeysWithPrefix:@"SDTTargetSpot"];

// Register for notifications about changes to the gabor settings

	return self;
}

- (LLGabor *)initGabor;
{
	static long counter = 0;
	LLGabor *gabor;
	
	gabor = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
//	[gabor removeKeysFromBinding:[NSArray arrayWithObjects:LLGaborDirectionDegKey, 
//					LLGaborTemporalPhaseDegKey, LLGaborContrastKey,
//					LLGaborSpatialPhaseDegKey, LLGaborTemporalFreqHzKey, nil]];
	[gabor bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"SDT%ld", counter++]];
	return gabor;
}


- (void)makeStimuli:(TrialDesc *)pTrial; // assigning properties, but not actually drawing until 'doOneStimType'
{
	long stim, loc;
	long sampleFrames, testFrames, stimJitterPC, sampleJitterFrames;
	float frameRateHz;
    
    frameRateHz = [[task stimWindow] frameRateHz];
	sampleFrames = ceil([[task defaults] integerForKey:SDTSampleMSKey] / 1000.0 * frameRateHz);
    testFrames = ceil([[task defaults] integerForKey:SDTTestMSKey] / 1000.0 * frameRateHz);
	stimJitterPC = [[task defaults] integerForKey:SDTStimJitterPCKey];
	sampleJitterFrames = round(sampleFrames / 100.0 * stimJitterPC);
    
    for (loc = 0; loc < kLocations; loc++) {
        // only sample stimuli jitter
        if (sampleJitterFrames > 0) {
            stimDescs[kSampleStim].stimFrames = MAX(1, sampleFrames + (rand() % (sampleJitterFrames + 1)));
        }
        else {
            stimDescs[kSampleStim].stimFrames = MAX(1, sampleFrames);
        }
        
        // test stimuli never jitter
        stimDescs[kTest1Stim].stimFrames = MAX(1, testFrames);
        stimDescs[kTest2Stim].stimFrames = MAX(1, testFrames);
        
        //isTarget
        stimDescs[kSampleStim].isTarget[loc] = NO;
        if (loc == pTrial->correctLoc) {
            if (!pTrial->matchTrial) {
                stimDescs[kTest1Stim].isTarget[loc] = YES;
                stimDescs[kTest2Stim].isTarget[loc] = NO;
            }
            else {
                stimDescs[kTest1Stim].isTarget[loc] = NO;
                stimDescs[kTest2Stim].isTarget[loc] = YES;
            }
        }
        else {
            stimDescs[kTest1Stim].isTarget[loc] = NO;
            stimDescs[kTest2Stim].isTarget[loc] = NO;
        }
        
        // directionDeg (orientation)
        for (stim = kSampleStim; stim < kStimTypes; stim++) {
            stimDescs[stim].stimType = stim;
            stimDescs[stim].directionDeg[loc] = pTrial->trialSide[loc].oriDegs[stim] + ((loc == 0) ? [gabor0 directionDeg] : [gabor1 directionDeg]);
        }
        // contrast
        if (loc == pTrial->correctLoc) {
            stimDescs[kSampleStim].contrastPC[loc] = 100.0;
            stimDescs[kTest1Stim].contrastPC[loc] = 100.0;
            stimDescs[kTest2Stim].contrastPC[loc] = 100.0;
       }
        else {
            stimDescs[kSampleStim].contrastPC[loc] = (pTrial->instructTrial) ? 0.0 : 100.0;
            stimDescs[kTest1Stim].contrastPC[loc] = 0.0;
            stimDescs[kTest2Stim].contrastPC[loc] = 0.0;
        }
    }
//    [self dumpStimList];
    return;
}
	
- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
{
	[gabor0 directSetDirectionDeg:pSD->directionDeg[0]];
	[gabor0 directSetContrast:pSD->contrastPC[0] / 100.0];
	[gabor1 directSetDirectionDeg:pSD->directionDeg[1]];
	[gabor1 directSetContrast:pSD->contrastPC[1] / 100.0];
}

- (LLIntervalMonitor *)monitor;
{
	return monitor;
}

- (void)presentStimulus:(long)type;
{
	if (stimulusOn) {
		return;
	}
    stimType = type;
	stimulusOn = YES;
	[NSThread detachNewThreadSelector:@selector(doOneStimType) toTarget:self withObject:nil];
}

- (BOOL)stimulusOn;
{
	return stimulusOn;
}

- (void)setFixSpot:(BOOL)state;
{
    [fixSpot setState:state];
    if (state) {
        if (!stimulusOn) {
            [[task stimWindow] lock];
            [[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
            [[task stimWindow] scaleDisplay];
            glClear(GL_COLOR_BUFFER_BIT);
            [fixSpot draw];
            [[NSOpenGLContext currentContext] flushBuffer];
            [[task stimWindow] unlock];
        }
    }
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    [stimuli setFixSpot:NO];
	if (stimulusOn) {
		abortStimuli = YES;
		while (stimulusOn) {};
	}
	else {
		[self erase];
	}
}

@end
