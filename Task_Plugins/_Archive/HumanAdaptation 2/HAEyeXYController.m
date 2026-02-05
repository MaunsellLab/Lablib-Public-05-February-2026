//
//  HAEyeXYController.m
//  Experiment
//
//  XY Display of eye position.
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#define NoGlobals

#import "HAEyeXYController.h"

#define kCircleRadiusDeg	0.15
#define kCrossArmDeg		0.25
#define kLineWidthDeg		0.02

NSString *HAEyeXYDoGridKey = @"HAEyeXYDoGrid";
NSString *HAEyeXYDoTicksKey = @"HAEyeXYDoTicks";
NSString *HAEyeXYSamplesSavedKey = @"HAEyeXYSamplesSaved";
NSString *HAEyeXYDotSizeDegKey = @"HAEyeXYDotSizeDeg";
NSString *HAEyeXYDrawCalKey = @"HAEyeXYDrawCal";
NSString *HAEyeXYEyeColorKey = @"HAEyeXYEyeColor";
NSString *HAEyeXYFadeDotsKey = @"HAEyeXYFadeDots";
NSString *HAEyeXYGridDegKey = @"HAEyeXYGridDeg";
NSString *HAEyeXYHScrollKey = @"HAEyeXYHScroll";
NSString *HAEyeXYMagKey = @"HAEyeXYMag";
NSString *HAEyeXYOneInNKey = @"HAEyeXYOneInN";
NSString *HAEyeXYVScrollKey = @"HAEyeXYVScroll";
NSString *HAEyeXYTickDegKey = @"HAEyeXYTickDeg";
NSString *HAEyeXYWindowVisibleKey = @"HAEyeXYWindowVisible";

NSString *HAXYAutosaveKey = @"HAXYAutosave";

@implementation HAEyeXYController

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
	NSRect r;

	r = [eyePlot visibleRect];
	[[task defaults] setFloat:r.origin.x forKey:HAEyeXYHScrollKey];
	[[task defaults] setFloat:r.origin.y forKey:HAEyeXYVScrollKey];
	[fixWindowColor release];
	[respWindowColor release];
	[calColor release];
	[unitsToDeg release];
	[degToUnits release];
	[calBezierPath release];
    [super dealloc];
}

- (IBAction) doOptions:(id)sender {

    [NSApp beginSheet:optionsSheet modalForWindow:[self window] modalDelegate:self
        didEndSelector:nil contextInfo:nil];
}

// Because we have added ourself as an LLDrawable to the eyePlot, this draw method
// will be called every time eyePlot redraws.  This allows us to put in any specific
// windows, etc that we want to display.

- (void)draw {

	long interval;
	float defaultLineWidth = [NSBezierPath defaultLineWidth];

// Draw the fixation window

	if (NSPointInRect(currentEyeDeg, eyeWindowRectDeg)) {
		[[fixWindowColor highlightWithLevel:0.90] set];
		[NSBezierPath fillRect:eyeWindowRectDeg];
	}
	[fixWindowColor set];
	[NSBezierPath setDefaultLineWidth:defaultLineWidth * 4.0]; 
	[NSBezierPath strokeRect:eyeWindowRectDeg];

// Draw the response windows
	
	for (interval = 0; interval < 2; interval++) {
		if (NSPointInRect(currentEyeDeg, respWindowRectDeg[interval])) {
			[[respWindowColor highlightWithLevel:0.80] set];
			[NSBezierPath fillRect:respWindowRectDeg[interval]];
		}
		[respWindowColor set];
		if (inTrial && (interval == trial.stimulusInterval)) {
			[NSBezierPath setDefaultLineWidth:defaultLineWidth * 4.0]; 
		}
		else {
			[NSBezierPath setDefaultLineWidth:defaultLineWidth];
		}
		[NSBezierPath strokeRect:respWindowRectDeg[interval]];
	}
	[NSBezierPath setDefaultLineWidth:defaultLineWidth];

// Draw the calibration for the fixation window
	
	if ([[task defaults] integerForKey:HAEyeXYDrawCalKey]) {
		[calColor set];
		[calBezierPath stroke];
	}
}

- (IBAction) endOptionSheet:(id)sender {

	[self setEyePlotValues];
    [optionsSheet orderOut:sender];
    [NSApp endSheet:optionsSheet returnCode:1];
}

- (id)init {

    if ((self = [super initWithWindowNibName:@"HAEyeXYController"]) != nil) {
		[[task defaults] registerDefaults:
					[NSDictionary dictionaryWithObject:
					[NSArchiver archivedDataWithRootObject:[NSColor blueColor]] 
					forKey:HAEyeXYEyeColorKey]];
 		[self setShouldCascadeWindows:NO];
        [self setWindowFrameAutosaveName:HAXYAutosaveKey];
        [self window];							// Force the window to load now
    }
    return self;
}

- (void)setEyePlotValues {

	[eyePlot setDotSizeDeg:[[task defaults] floatForKey:HAEyeXYDotSizeDegKey]];
	[eyePlot setDotFade:[[task defaults] boolForKey:HAEyeXYFadeDotsKey]];
    [eyePlot setEyeColor:[NSUnarchiver 
                unarchiveObjectWithData:[[task defaults] 
                objectForKey:HAEyeXYEyeColorKey]]];
	[eyePlot setGrid:[[task defaults] boolForKey:HAEyeXYDoGridKey]];
	[eyePlot setGridDeg:[[task defaults] floatForKey:HAEyeXYGridDegKey]];
	[eyePlot setOneInN:[[task defaults] integerForKey:HAEyeXYOneInNKey]];
	[eyePlot setTicks:[[task defaults] boolForKey:HAEyeXYDoTicksKey]];
	[eyePlot setTickDeg:[[task defaults] floatForKey:HAEyeXYTickDegKey]];
	[eyePlot setSamplesToSave:[[task defaults] integerForKey:HAEyeXYSamplesSavedKey]];
}

// Change the scaling factor for the view
// Because scaleUnitSquareToSize acts on the current scaling, not the original scaling,
// we have to work out the current scaling using the relative scaling of the eyePlot and
// its superview

- (void) setScaleFactor:(double)factor;
{
	float currentFactor, applyFactor;
  
	currentFactor = [eyePlot bounds].size.width / [[eyePlot superview] bounds].size.width;
	applyFactor = factor / currentFactor;
	[[scrollView contentView] scaleUnitSquareToSize:NSMakeSize(applyFactor, applyFactor)];
	[self centerDisplay:self];
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
	[[task defaults] setObject:[NSNumber numberWithBool:YES] forKey:HAEyeXYWindowVisibleKey];
}

// Initialization is handled through the following delegate method for our window 

- (void) windowDidLoad;
{
    calColor = [[NSColor colorWithDeviceRed:0.60 green:0.45 blue:0.15 alpha:1.0] retain];
    fixWindowColor = [[NSColor colorWithDeviceRed:0.00 green:0.00 blue:1.00 alpha:1.0] retain];
    respWindowColor = [[NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0] retain];
	unitsToDeg = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
	degToUnits = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    [self setScaleFactor:[[task defaults] floatForKey:HAEyeXYMagKey]];
	[self setEyePlotValues];
    [eyePlot addDrawable:self];
	[self changeZoom:slider];
	[eyePlot scrollPoint:NSMakePoint(
            [[task defaults] floatForKey:HAEyeXYHScrollKey], 
            [[task defaults] floatForKey:HAEyeXYVScrollKey])];
	
	[[self window] setFrameUsingName:HAXYAutosaveKey];			// Needed when opened a second time
    if ([[task defaults] boolForKey:HAEyeXYWindowVisibleKey]) {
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
    [[task defaults] setObject:[NSNumber numberWithBool:NO] forKey:HAEyeXYWindowVisibleKey];
    [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    return NO;
}

// Methods related to data events follow:

// Update the display of the calibration in the xy window.  We get the calibration structure
// and use it to construct crossing lines that mark the current calibration.

- (void)eyeCalibration:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	LLEyeCalibrationData cal;

	[eventData getBytes:&cal];
	[unitsToDeg setTransformStruct:cal.calibration];
	[degToUnits setTransformStruct:cal.calibration];
	[degToUnits invert];

	[calBezierPath release];
	calBezierPath = [LLEyeCalibrator bezierPathForCalibration:cal];
	[calBezierPath retain];

/*	long index;
	float factor, xSum, ySum;
	LLEyeCalibrationData cal;
	NSPoint xVector, yVector, actualDeg;
	NSSize xVectorSize, yVectorSize;
	NSPoint c, a;
	
// Draw bars to show the current calibration.  We construct a parallogram that reflect
// the X and Y scaling of where the actually fixation points are (when plotted in  
// isotropic degree space).
	

	[calBezierPath removeAllPoints];
	if (cal.offsetSizeDeg == 0) {
		return;
	}

// Make the offsets that are being used for calibration with circles

	[calBezierPath setLineWidth:kLineWidthDeg];							// line width in degrees
	c = cal.currentOffsetDeg;
	[calBezierPath moveToPoint:NSMakePoint(kCircleRadiusDeg, 0)];		// move so we don't draw a line
	[calBezierPath appendBezierPathWithArcWithCenter:NSMakePoint(0, 0)
					radius:kCircleRadiusDeg startAngle:0.0 endAngle:360.0];
	[calBezierPath moveToPoint:NSMakePoint(-2 * c.x + kCircleRadiusDeg, 0)];
	[calBezierPath appendBezierPathWithArcWithCenter:NSMakePoint(-2 * c.x, 0)
					radius:kCircleRadiusDeg startAngle:0.0 endAngle:360.0];
	[calBezierPath moveToPoint:NSMakePoint(-2 * c.x + kCircleRadiusDeg, -2 * c.y)];
	[calBezierPath appendBezierPathWithArcWithCenter:NSMakePoint(-2 * c.x, -2 * c.y)
					radius:kCircleRadiusDeg startAngle:0.0 endAngle:360.0];
	[calBezierPath moveToPoint:NSMakePoint(kCircleRadiusDeg, -2 * c.y)];
	[calBezierPath appendBezierPathWithArcWithCenter:NSMakePoint(0, -2 * c.y)
					radius:kCircleRadiusDeg startAngle:0.0 endAngle:360.0];
	
// Mark the sites that the eye actually hits with small crosses

	for (index = 0; index < kOffsets; index++) {
		actualDeg = [unitsToDeg transformPoint:cal.actualUnits[index]];
		[calBezierPath moveToPoint:NSMakePoint(actualDeg.x - kCrossArmDeg, actualDeg.y)];	
		[calBezierPath lineToPoint:NSMakePoint(actualDeg.x + kCrossArmDeg, actualDeg.y)];	
		[calBezierPath moveToPoint:NSMakePoint(actualDeg.x, actualDeg.y - kCrossArmDeg)];	
		[calBezierPath lineToPoint:NSMakePoint(actualDeg.x, actualDeg.y + kCrossArmDeg)];
	}

// Make a parallogram to show the distortion in the affine transform.  We make the area equal
// to the area bounded by the offset target locations.

// Note, this is currently a rough approximation.  The correct parallelogram area is bh,
// where b is the base and h is the height normal to the base

	xVectorSize = [degToUnits transformSize:NSMakeSize(1.0, 0.0)];
	yVectorSize = [degToUnits transformSize:NSMakeSize(0.0, 1.0)];
	xVector.x = xVectorSize.width;
	xVector.y = xVectorSize.height;
	yVector.x = yVectorSize.width;
	yVector.y = yVectorSize.height;

	factor = (cal.offsetSizeDeg * cal.offsetSizeDeg) / 
				(sqrt(xVector.x * xVector.x + xVector.y * xVector.y) *
				sqrt(yVector.x * yVector.x + yVector.y * yVector.y));
	factor = sqrt(factor) / 2;					// convert areal to linear and get half side
	xVector.x *= factor;
	xVector.y *= factor;
	yVector.x *= factor;
	yVector.y *= factor;
	
	for (index = xSum = ySum = 0; index < kOffsets; index++) {
		xSum += cal.actualUnits[index].x;
		ySum += cal.actualUnits[index].y;
	}
	a = [unitsToDeg transformPoint:NSMakePoint(xSum / kOffsets, ySum / kOffsets)];
	[calBezierPath moveToPoint:
				NSMakePoint(a.x - xVector.x - yVector.x, a.y - xVector.y - yVector.y)];
	[calBezierPath lineToPoint:
				NSMakePoint(a.x - xVector.x + yVector.x, a.y - xVector.y + yVector.y)];
	[calBezierPath lineToPoint:
				NSMakePoint(a.x + xVector.x + yVector.x, a.y + xVector.y + yVector.y)];
	[calBezierPath lineToPoint:
				NSMakePoint(a.x + xVector.x - yVector.x, a.y + xVector.y - yVector.y)];
	[calBezierPath lineToPoint:
				NSMakePoint(a.x - xVector.x - yVector.x, a.y - xVector.y - yVector.y)];
*/
}

- (void)eyeWindow:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	FixWindowData fixWindowData;
    
	[eventData getBytes:&fixWindowData];
	eyeWindowRectDeg = fixWindowData.windowDeg;
    [eyePlot setNeedsDisplay:YES];
}

#ifdef kUseLLDataDevices
- (void)eyeData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	short *pSamples;
	long samplePair, samplePairs, x, y;
	
	samplePairs = [eventData length] / (2 * sizeof(short));
	pSamples = (short *)[eventData bytes];
	for (samplePair = 0; samplePair < samplePairs; samplePair++) {
		x = *pSamples++;
		y = *pSamples++;
		currentEyeDeg = [unitsToDeg transformPoint:NSMakePoint(x, y)];
		[eyePlot addSample:currentEyeDeg];
	}
}
#endif

- (void)responseWindow:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	FixWindowData respWindowData;
    
	[eventData getBytes:&respWindowData];
	respWindowRectDeg[respWindowData.index] = respWindowData.windowDeg;
    [eyePlot setNeedsDisplay:YES];
}

#ifndef kUseLLDataDevices
- (void) sample01:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	short samples[2];
	
	[eventData getBytes:&samples];
	currentEyeDeg = [unitsToDeg transformPoint:NSMakePoint(samples[0], samples[1])];
	[eyePlot addSample:currentEyeDeg];
}
#endif 

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&trial];
    inTrial = YES;
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	inTrial = NO;
}

@end
