//
//  OCEyeLinkXYController.m
//  Experiment
//
//  XY Display of eye position.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

#import "OCEyeLinkXYController.h"

#define kCircleRadiusDeg	0.15
#define kCrossArmDeg		0.25
#define kLineWidthDeg		0.02

NSString *OCEyeLinkXYDoGridKey = @"OCEyeLinkXYDoGrid";
NSString *OCEyeLinkXYDoTicksKey = @"OCEyeLinkXYDoTicks";
NSString *OCEyeLinkXYSamplesSavedKey = @"OCEyeLinkXYSamplesSaved";
NSString *OCEyeLinkXYDotSizeDegKey = @"OCEyeLinkXYDotSizeDeg";
NSString *OCEyeLinkXYDrawCalKey = @"OCEyeLinkXYDrawCal";
NSString *OCEyeLinkXYLEyeColorKey = @"OCEyeLinkXYLEyeColor";
NSString *OCEyeLinkXYREyeColorKey = @"OCEyeLinkXYREyeColor";
NSString *OCEyeLinkXYFadeDotsKey = @"OCEyeLinkXYFadeDots";
NSString *OCEyeLinkXYGridDegKey = @"OCEyeLinkXYGridDeg";
NSString *OCEyeLinkXYHScrollKey = @"OCEyeLinkXYHScroll";
NSString *OCEyeLinkXYMagKey = @"OCEyeLinkXYMag";
NSString *OCEyeLinkXYOneInNKey = @"OCEyeLinkXYOneInN";
NSString *OCEyeLinkXYVScrollKey = @"OCEyeLinkXYVScroll";
NSString *OCEyeLinkXYTickDegKey = @"OCEyeLinkXYTickDeg";
NSString *OCEyeLinkXYWindowVisibleKey = @"OCEyeLinkXYWindowVisible";

NSString *OCEyeLinkXYAutosaveKey = @"OCEyeLinkXYAutosave";

@implementation OCEyeLinkXYController

- (IBAction)centerDisplay:(id)sender {

    [eyePlot centerDisplay];
}

- (IBAction)changeZoom:(id)sender;
{
    [self setScaleFactor:sender];
}

// Prepare to be destroyed.  This odd method is needed because we increased our retainCount when we added
// ourselves to eyePlot (in windowDidLoad).  Owing to that increment, the object that created us will never
// get us to a retainCount of zero when it releases us.  For that reason, we need this method as a route
// for our creating object to get us to get us released from eyePlot and prepared to be fully released.

- (void)deactivate;
{
	[eyePlot removeDrawable:self];			// Remove ourselves, lowering our retainCount;
	[self close];							// clean up
}

- (void) dealloc;
{
    long eyeIndex;
	NSRect r;

	r = [eyePlot visibleRect];
	[[task defaults] setFloat:r.origin.x forKey:OCEyeLinkXYHScrollKey];
	[[task defaults] setFloat:r.origin.y forKey:OCEyeLinkXYVScrollKey];
	[fixWindowColor release];
	[respWindowColor release];
    for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
        [calBezierPath[eyeIndex] release];
        [eyeXSamples[eyeIndex] release];
        [eyeYSamples[eyeIndex] release];
    }
	[sampleLock release];
    [calibrator release];
    [super dealloc];
}

- (IBAction) doOptions:(id)sender;
{
//    [NSApp beginSheet:optionsSheet modalForWindow:[self window] modalDelegate:self didEndSelector:nil contextInfo:nil];
    [[self window] beginSheet:optionsSheet completionHandler:nil];
}

// Because we have added ourself as an LLDrawable to the eyePlot, this draw method
// will be called every time eyePlot redraws.  This allows us to put in any specific
// windows, etc that we want to display.

- (void)draw
{
    float defaultLineWidth = [NSBezierPath defaultLineWidth];

 // Draw a square proportional to the size of the pupil
 
    [fixWindowColor set];
    [NSBezierPath setDefaultLineWidth:[eyePlot dotSizeDeg]];
    [[NSBezierPath bezierPathWithOvalInRect:
      NSMakeRect(-currentPupil[kLeftEye], -currentPupil[kLeftEye], 
                 2 * currentPupil[kLeftEye], 2 * currentPupil[kLeftEye])] stroke];
    [[NSBezierPath bezierPathWithOvalInRect:
      NSMakeRect(-currentPupil[kRightEye], -currentPupil[kRightEye], 
                 2 * currentPupil[kRightEye], 2 * currentPupil[kRightEye])] stroke];
    [NSBezierPath setDefaultLineWidth:defaultLineWidth];

    // Draw the calibration for the fixation window
	
    [[eyePlot eyeLColor] set];
    [calBezierPath[kLeftEye] stroke];
    [[eyePlot eyeRColor] set];
    [calBezierPath[kRightEye] stroke];
}

- (IBAction) endOptionSheet:(id)sender {

	[self setEyePlotValues];
    [optionsSheet orderOut:sender];
    [NSApp endSheet:optionsSheet returnCode:1];
}

- (id)init;
{    
    if ((self = [super initWithWindowNibName:@"OCEyeLinkXYController"]) != nil) {        
		[[task defaults] registerDefaults:
                    [NSDictionary dictionaryWithObject:[NSArchiver archivedDataWithRootObject:[NSColor blueColor]] 
                    forKey:OCEyeLinkXYLEyeColorKey]];
		[[task defaults] registerDefaults:
                    [NSDictionary dictionaryWithObject:[NSArchiver archivedDataWithRootObject:[NSColor blueColor]] 
                    forKey:OCEyeLinkXYREyeColorKey]];
        calibrator = [[LLBinocCalibrator alloc] initWithKeyPrefix:@"OCEyeLinkCal"];
		eyeXSamples[kLeftEye] = [[NSMutableData alloc] init];
		eyeXSamples[kRightEye] = [[NSMutableData alloc] init];
		eyeYSamples[kLeftEye] = [[NSMutableData alloc] init];
		eyeYSamples[kRightEye] = [[NSMutableData alloc] init];
		sampleLock = [[NSLock alloc] init];
 		[self setShouldCascadeWindows:NO];
        [self setWindowFrameAutosaveName:OCEyeLinkXYAutosaveKey];
        [self window];							// Force the window to load now
    }
    return self;
}

- (long)nextCalibrationPosition:(long)newIndex;
{
    return [calibrator nextCalibrationPosition:newIndex];
}

- (void)processEyeSamplePairs;
{
    long eyeIndex;
	NSEnumerator *enumerator;
	NSArray *pairs;
	NSValue *value;
	
    for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
        [sampleLock lock];
        pairs = [LLDataUtil pairXSamples:eyeXSamples[eyeIndex] withYSamples:eyeYSamples[eyeIndex]];
        [sampleLock unlock];
        if (pairs != nil) {
            enumerator = [pairs objectEnumerator];
            while ((value = [enumerator nextObject])) {
                currentEyeDeg[eyeIndex] = [calibrator degPointFromUnitPoint:[value pointValue] forEye:eyeIndex];
                [eyePlot addSample:currentEyeDeg[eyeIndex] forEye:eyeIndex];
            }
        }
    }
}

- (void)setEyePlotValues {

	[eyePlot setDotSizeDeg:[[task defaults] floatForKey:OCEyeLinkXYDotSizeDegKey]];
	[eyePlot setDotFade:[[task defaults] boolForKey:OCEyeLinkXYFadeDotsKey]];
    [eyePlot setEyeColor:[NSUnarchiver unarchiveObjectWithData:[[task defaults] 
                                                            objectForKey:OCEyeLinkXYLEyeColorKey]] forEye:kLeftEye];
    [eyePlot setEyeColor:[NSUnarchiver unarchiveObjectWithData:[[task defaults] 
                                                            objectForKey:OCEyeLinkXYREyeColorKey]] forEye:kRightEye];
	[eyePlot setGrid:[[task defaults] boolForKey:OCEyeLinkXYDoGridKey]];
	[eyePlot setGridDeg:[[task defaults] floatForKey:OCEyeLinkXYGridDegKey]];
	[eyePlot setOneInN:[[task defaults] integerForKey:OCEyeLinkXYOneInNKey]];
	[eyePlot setTicks:[[task defaults] boolForKey:OCEyeLinkXYDoTicksKey]];
	[eyePlot setTickDeg:[[task defaults] floatForKey:OCEyeLinkXYTickDegKey]];
	[eyePlot setSamplesToSave:[[task defaults] integerForKey:OCEyeLinkXYSamplesSavedKey]];
}

// Change the scaling factor for the view
// Because scaleUnitSquareToSize acts on the current scaling, not the original scaling,
// we have to work out the current scaling using the relative scaling of the eyePlot and
// its superview

- (void) setScaleFactor:(NSNumber *)number;
{
	float currentFactor, applyFactor;
  
	currentFactor = [eyePlot bounds].size.width / [[eyePlot superview] bounds].size.width;
	applyFactor = [number floatValue] / currentFactor;
	[[scrollView contentView] scaleUnitSquareToSize:NSMakeSize(applyFactor, applyFactor)];
	[self centerDisplay:self];
}

- (void)updateCalibration;
{
    long eyeIndex;
//    NSAffineTransformStruct cal;
    LLEyeCalibrationData *calData;

    [calibrator updateLeftCalibration:currentEyeDeg[kLeftEye] rightCalibration:currentEyeDeg[kRightEye]];
    for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
//        cal = [calibrator calibrationForEye:eyeIndex];
        calData = [calibrator calibrationDataForEye:eyeIndex];
        [calBezierPath[eyeIndex] autorelease];
        calBezierPath[eyeIndex] = [LLEyeCalibrator bezierPathForCalibration:*calData];
        [calBezierPath[eyeIndex] retain];
    }
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
	[[task defaults] setObject:[NSNumber numberWithBool:YES] forKey:OCEyeLinkXYWindowVisibleKey];
}

// Initialization is handled through the following delegate method for our window 

- (void) windowDidLoad;
{
    fixWindowColor = [[NSColor colorWithDeviceRed:0.00 green:0.00 blue:1.00 alpha:1.0] retain];
    respWindowColor = [[NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0] retain];
    [self setScaleFactor:[[task defaults] objectForKey:OCEyeLinkXYMagKey]];
	[self setEyePlotValues];
    [eyePlot addDrawable:self];
	[self changeZoom:slider];
	[eyePlot scrollPoint:NSMakePoint([[task defaults] floatForKey:OCEyeLinkXYHScrollKey], 
            [[task defaults] floatForKey:OCEyeLinkXYVScrollKey])];
	[[self window] setFrameUsingName:OCEyeLinkXYAutosaveKey];			// Needed when opened a second time
    if ([[task defaults] boolForKey:OCEyeLinkXYWindowVisibleKey]) {
        [[self window] makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    }

    [scrollView setPostsBoundsChangedNotifications:YES];
    [super windowDidLoad];
}

- (BOOL) windowShouldClose:(NSNotification *)aNotification;
{
    [[self window] orderOut:self];
    [[task defaults] setObject:[NSNumber numberWithBool:NO] forKey:OCEyeLinkXYWindowVisibleKey];
    [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    return NO;
}

- (void)eyeLPData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eventData getBytes:&currentPupil[kLeftEye] 
                range:NSMakeRange([eventData length] - sizeof(currentPupil[kLeftEye]), sizeof(currentPupil[kLeftEye]))];
    currentPupil[kLeftEye] = abs(currentPupil[kLeftEye]) * (k16BitTo180Deg / 2.0);
	[sampleLock unlock];
}

- (void)eyeLXData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eyeXSamples[kLeftEye] appendData:eventData];
	[sampleLock unlock];
	[self processEyeSamplePairs];
}

- (void)eyeLYData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eyeYSamples[kLeftEye] appendData:eventData];
	[sampleLock unlock];
	[self processEyeSamplePairs];
}

- (void)eyeRPData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eventData getBytes:&currentPupil[kRightEye] 
            range:NSMakeRange([eventData length] - sizeof(currentPupil[kRightEye]), sizeof(currentPupil[kRightEye]))];
    currentPupil[kRightEye] = abs(currentPupil[kRightEye]) * (k16BitTo180Deg / 2.0);
	[sampleLock unlock];
}

- (void)eyeRXData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eyeXSamples[kRightEye] appendData:eventData];
	[sampleLock unlock];
	[self processEyeSamplePairs];
}

- (void)eyeRYData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eyeYSamples[kRightEye] appendData:eventData];
	[sampleLock unlock];
	[self processEyeSamplePairs];
}


@end
