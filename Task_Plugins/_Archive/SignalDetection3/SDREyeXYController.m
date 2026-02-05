//
//  SDREyeXYController.m
//  SignalDetection3
//
//  XY Display of eye position.
//
//  Copyright (c) 2013. All rights reserved.
//

#define NoGlobals

#import "SDREyeXYController.h"

#define kCircleRadiusDeg	0.15
#define kCrossArmDeg		0.25
#define kLineWidthDeg		0.02

NSString *SDREyeFilterKey = @"SDREyeFilter";
NSString *SDREyeXYDoGridKey = @"SDREyeXYDoGrid";
NSString *SDREyeXYDoTicksKey = @"SDREyeXYDoTicks";
NSString *SDREyeXYSamplesSavedKey = @"SDREyeXYSamplesSaved";
NSString *SDREyeXYDotSizeDegKey = @"SDREyeXYDotSizeDeg";
NSString *SDREyeXYDrawCalKey = @"SDREyeXYDrawCal";
NSString *SDREyeXYLEyeColorKey = @"SDREyeXYLEyeColor";
NSString *SDREyeXYREyeColorKey = @"SDREyeXYREyeColor";
NSString *SDREyeXYFadeDotsKey = @"SDREyeXYFadeDots";
NSString *SDREyeXYGridDegKey = @"SDREyeXYGridDeg";
NSString *SDREyeXYHScrollKey = @"SDREyeXYHScroll";
NSString *SDREyeXYMagKey = @"SDREyeXYMag";
NSString *SDREyeXYOneInNKey = @"SDREyeXYOneInN";
NSString *SDREyeXYVScrollKey = @"SDREyeXYVScroll";
NSString *SDREyeXYTickDegKey = @"SDREyeXYTickDeg";
NSString *SDREyeXYWindowVisibleKey = @"SDREyeXYWindowVisible";

NSString *SDRXYAutosaveKey = @"SDRXYAutosave";


@implementation SDREyeXYController

- (IBAction)centerDisplay:(id)sender {

    [eyePlot centerDisplay];
}

- (IBAction)changeZoom:(id)sender {

    [self setScaleFactor:[sender floatValue]];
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
	[[task defaults] setFloat:r.origin.x forKey:SDREyeXYHScrollKey];
	[[task defaults] setFloat:r.origin.y forKey:SDREyeXYVScrollKey];
	[fixWindowColor release];
	[respWindowColor release];
    for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
        [unitsToDeg[eyeIndex] release];
        [degToUnits[eyeIndex] release];
        [calBezierPath[eyeIndex] release];
        [eyeXSamples[eyeIndex] release];
        [eyeYSamples[eyeIndex] release];
    }
	[sampleLock release];
    [super dealloc];
}

- (IBAction) doOptions:(id)sender;
{
//    [NSApp beginSheet:optionsSheet modalForWindow:[self window] modalDelegate:self didEndSelector:nil contextInfo:nil];
    [[self window] beginSheet:optionsSheet completionHandler:nil];
}

// Because we have added ourself as an LLDrawable to the eyePlot, this draw method
// will be called every time eyePlot redraws.
// This allows us to put in any specific windows, etc that we want to display.

- (void)draw
{
    long window;
    CGFloat strokeWeight;
	CGFloat defaultLineWidth = [NSBezierPath defaultLineWidth];
    
    // Draw the fixation and the response window
    
    for (window = kFixWindow; window < kEyeWindows; window++) {
        if (inWindow[window]) {
            if (window == kFixWindow) {
                [[fixWindowColor highlightWithLevel:0.90] set];
            }
            else {
                [[respWindowColor highlightWithLevel:0.80] set];
            }
            [NSBezierPath fillRect:eyeWindowDegRects[window]];
        }
        if (window == kFixWindow) {
            [fixWindowColor set];
            [NSBezierPath setDefaultLineWidth:defaultLineWidth * 4.0];
        }
        else {
            [respWindowColor set];
            strokeWeight = (inTrial && (window == kRespWindow)) ? 2.0 : 1.0;
            strokeWeight *= (targetOn) ? 2.0 : 1.0;
            [NSBezierPath setDefaultLineWidth:defaultLineWidth * strokeWeight];
        }
        [NSBezierPath strokeRect:eyeWindowDegRects[window]];
    }
    [NSBezierPath setDefaultLineWidth:defaultLineWidth];
	
    // Draw the calibration for the fixation window
	
	if ([[task defaults] integerForKey:SDREyeXYDrawCalKey]) {
        [[eyePlot eyeLColor] set];
		[calBezierPath[kLeftEye] stroke];
        [[eyePlot eyeRColor] set];
		[calBezierPath[kRightEye] stroke];
	}
}

- (IBAction) endOptionSheet:(id)sender;
{
	[self setEyePlotValues];
    [optionsSheet orderOut:sender];
    [NSApp endSheet:optionsSheet returnCode:1];
}

- (id)init;
{
    if ((self = [super initWithWindowNibName:@"SDREyeXYController"]) != nil) {
		[[task defaults] registerDefaults:[NSDictionary dictionaryWithObject:
                            [NSArchiver archivedDataWithRootObject:[NSColor blueColor]] forKey:SDREyeXYLEyeColorKey]];
		[[task defaults] registerDefaults:[NSDictionary dictionaryWithObject:
                            [NSArchiver archivedDataWithRootObject:[NSColor redColor]] forKey:SDREyeXYREyeColorKey]];
		eyeXSamples[kLeftEye] = [[NSMutableData alloc] init];
		eyeYSamples[kLeftEye] = [[NSMutableData alloc] init];
		eyeXSamples[kRightEye] = [[NSMutableData alloc] init];
		eyeYSamples[kRightEye] = [[NSMutableData alloc] init];
		sampleLock = [[NSLock alloc] init];
 		[self setShouldCascadeWindows:NO];
        [self setWindowFrameAutosaveName:SDRXYAutosaveKey];
        [self window];							// Force the window to load now
    }
    return self;
}

- (void)processEyeSamplePairs:(long)eyeIndex;
{
    long window;
    NSPoint newEyeDeg;
	NSEnumerator *enumerator;
	NSArray *pairs;
	NSValue *value;
    float eyeFilter = [[task defaults] floatForKey:SDREyeFilterKey];
	
    [sampleLock lock];
    pairs = [LLDataUtil pairXSamples:eyeXSamples[eyeIndex] withYSamples:eyeYSamples[eyeIndex]];
    [sampleLock unlock];
    if (pairs != nil) {
        enumerator = [pairs objectEnumerator];
        while (value = [enumerator nextObject]) {
            newEyeDeg = [unitsToDeg[eyeIndex] transformPoint:[value pointValue]];
            currentEyeDeg[eyeIndex].x = newEyeDeg.x * eyeFilter + currentEyeDeg[eyeIndex].x * (1 - eyeFilter);
            currentEyeDeg[eyeIndex].y = newEyeDeg.y * eyeFilter + currentEyeDeg[eyeIndex].y * (1 - eyeFilter);
            [eyePlot addSample:currentEyeDeg[eyeIndex] forEye:eyeIndex];
        }
    }
    for (window = kFixWindow; window < kEyeWindows; window++) {
        if ((!inWindow[window] &&
                    (NSPointInRect(currentEyeDeg[kLeftEye], eyeWindowDegRects[window]) ||
                     NSPointInRect(currentEyeDeg[kRightEye], eyeWindowDegRects[window]))) ||
                    (inWindow[window] && (!NSPointInRect(currentEyeDeg[kLeftEye], eyeWindowDegRects[window]) &&
                                  !NSPointInRect(currentEyeDeg[kRightEye], eyeWindowDegRects[window])))) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [eyePlot setNeedsDisplayInRect:[eyePlot pixRectFromDegRect:eyeWindowDegRects[window]]];
            });
            inWindow[window] = !inWindow[window];
        }
    }
}

- (void)setEyePlotValues;
{
	[eyePlot setDotSizeDeg:[[task defaults] floatForKey:SDREyeXYDotSizeDegKey]];
	[eyePlot setDotFade:[[task defaults] boolForKey:SDREyeXYFadeDotsKey]];
    [eyePlot setEyeColor:[NSUnarchiver unarchiveObjectWithData:[[task defaults] objectForKey:SDREyeXYLEyeColorKey]]
                forEye:kLeftEye];
    [eyePlot setEyeColor:[NSUnarchiver unarchiveObjectWithData:[[task defaults] objectForKey:SDREyeXYREyeColorKey]]
                forEye:kRightEye];
	[eyePlot setGrid:[[task defaults] boolForKey:SDREyeXYDoGridKey]];
	[eyePlot setGridDeg:[[task defaults] floatForKey:SDREyeXYGridDegKey]];
	[eyePlot setOneInN:[[task defaults] integerForKey:SDREyeXYOneInNKey]];
	[eyePlot setTicks:[[task defaults] boolForKey:SDREyeXYDoTicksKey]];
	[eyePlot setTickDeg:[[task defaults] floatForKey:SDREyeXYTickDegKey]];
	[eyePlot setSamplesToSave:[[task defaults] integerForKey:SDREyeXYSamplesSavedKey]];
}

// Change the scaling factor for the view
// Because scaleUnitSquareToSize acts on the current scaling, not the original scaling,
// we have to work out the current scaling using the relative scaling of the eyePlot and
// its superview

- (void)setScaleFactor:(double)factor;
{
	float currentFactor, applyFactor;
  
	currentFactor = [eyePlot bounds].size.width / [[eyePlot superview] bounds].size.width;
	applyFactor = factor / currentFactor;
	[[scrollView contentView] scaleUnitSquareToSize:NSMakeSize(applyFactor, applyFactor)];
	[self centerDisplay:self];
}

- (void)updateEyeCalibration:(long)eyeIndex eventData:(NSData *)eventData;
{
	LLEyeCalibrationData cal;
    
	[eventData getBytes:&cal length:sizeof(LLEyeCalibrationData)];
    
	[unitsToDeg[eyeIndex] setTransformStruct:cal.calibration];
	[degToUnits[eyeIndex] setTransformStruct:cal.calibration];
	[degToUnits[eyeIndex] invert];
    
	[calBezierPath[eyeIndex] autorelease];
	calBezierPath[eyeIndex] = [LLEyeCalibrator bezierPathForCalibration:cal];
	[calBezierPath[eyeIndex] retain];
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
	[[task defaults] setObject:[NSNumber numberWithBool:YES] forKey:SDREyeXYWindowVisibleKey];
}

// Initialization is handled through the following delegate method for our window 

- (void) windowDidLoad;
{
    fixWindowColor = [[NSColor colorWithDeviceRed:0.00 green:0.00 blue:1.00 alpha:1.0] retain];
    respWindowColor = [[NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0] retain];
	unitsToDeg[kLeftEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
	unitsToDeg[kRightEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
	degToUnits[kLeftEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
	degToUnits[kRightEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    [self setScaleFactor:[[task defaults] floatForKey:SDREyeXYMagKey]];
	[self setEyePlotValues];
	[eyePlot setDrawOnlyDirtyRect:YES];
    [eyePlot addDrawable:self];
	[self changeZoom:slider];
	[eyePlot scrollPoint:NSMakePoint([[task defaults] floatForKey:SDREyeXYHScrollKey], 
            [[task defaults] floatForKey:SDREyeXYVScrollKey])];
	
	[[self window] setFrameUsingName:SDRXYAutosaveKey];			// Needed when opened a second time
    if ([[task defaults] boolForKey:SDREyeXYWindowVisibleKey]) {
        [[self window] makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    }

    [scrollView setPostsBoundsChangedNotifications:YES];
    [filterFormatter setMinimum:[NSNumber numberWithFloat:0.01]];        // Shouldn't need to do this
    [super windowDidLoad];
}

- (BOOL) windowShouldClose:(NSNotification *)aNotification;
{
    [[self window] orderOut:self];
    [[task defaults] setObject:[NSNumber numberWithBool:NO] forKey:SDREyeXYWindowVisibleKey];
    [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    return NO;
}

// Methods related to data events follow:

// Update the display of the calibration in the xy window.  We get the calibration structure
// and use it to construct crossing lines that mark the current calibration.

- (void)eyeLeftCalibration:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self updateEyeCalibration:kLeftEye eventData:eventData];
}

- (void)eyeRightCalibration:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self updateEyeCalibration:kRightEye eventData:eventData];
}

- (void)eyeWindow:(NSData *)eventData eventTime:(NSNumber *)eventTime;     // fixation window
{
    FixWindowData fixWindowData;
    
	[eventData getBytes:&fixWindowData length:sizeof(FixWindowData)];
	eyeWindowDegRects[kFixWindow] = fixWindowData.windowDeg;
    dispatch_async(dispatch_get_main_queue(), ^{
        [eyePlot setNeedsDisplay:YES];
    });
//	[eyePlot setNeedsDisplay:YES];
}

// Just save the x eye data until we get the corresponding y eye data

- (void)eyeLXData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eyeXSamples[kLeftEye] appendData:eventData];
	[sampleLock unlock];
    [self processEyeSamplePairs:kLeftEye];
}

- (void)eyeLYData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eyeYSamples[kLeftEye] appendData:eventData];
	[sampleLock unlock];
}

- (void)eyeRXData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eyeXSamples[kRightEye] appendData:eventData];
	[sampleLock unlock];
}

- (void)eyeRYData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[sampleLock lock];
	[eyeYSamples[kRightEye] appendData:eventData];
	[sampleLock unlock];
    [self processEyeSamplePairs:kRightEye];
}

- (void)responseWindow:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	FixWindowData respWindowData;
    NSRect pixRect;
    
	[eventData getBytes:&respWindowData length:sizeof(FixWindowData)];
	eyeWindowDegRects[kRespWindow] = respWindowData.windowDeg;
    
    pixRect = [eyePlot pixRectFromDegRect:eyeWindowDegRects[kRespWindow]];
    dispatch_async(dispatch_get_main_queue(), ^{
        [eyePlot setNeedsDisplayInRect:NSInsetRect([eyePlot pixRectFromDegRect:eyeWindowDegRects[kRespWindow]],
                                                    -2.5, -2.5)];
    });
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimDesc stimDesc;
	
	[eventData getBytes:&stimDesc length:sizeof(StimDesc)];
	if ((stimDesc.stimType == kTest1Stim && !trial.matchTrial) || (stimDesc.stimType == kTest2Stim && trial.matchTrial)) {
		targetOn = YES;
        dispatch_async(dispatch_get_main_queue(), ^{
            [eyePlot setNeedsDisplayInRect:NSInsetRect([eyePlot pixRectFromDegRect:eyeWindowDegRects[kRespWindow]],
                                                    -2.5, -2.5)];
        });
	}
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&trial length:sizeof(TrialDesc)];
    inTrial = YES;
    targetOn = NO;
    dispatch_async(dispatch_get_main_queue(), ^{
        [eyePlot setNeedsDisplayInRect:NSInsetRect([eyePlot pixRectFromDegRect:eyeWindowDegRects[kRespWindow]],
                                                   -2.5, -2.5)];
    });
	respWindowIndex = kAttend0;
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	inTrial = targetOn = NO;
    dispatch_async(dispatch_get_main_queue(), ^{
        [eyePlot setNeedsDisplayInRect:NSInsetRect([eyePlot pixRectFromDegRect:eyeWindowDegRects[kRespWindow]],
                                                   -2.5, -2.5)];
    });
}

@end
