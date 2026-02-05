//
//  MTNEyeXYController.m
//  Experiment
//
//  XY Display of eye position.
//
//  Copyright 2006-2023 All rights reserved.
//

#define NoGlobals

#import "MTNEyeXYController.h"
#import <Lablib/LLDataUtil.h>

#define kCircleRadiusDeg    0.15
#define kCrossArmDeg        0.25
#define kLineWidthDeg        0.02

NSString *MTNEyeXYDoGridKey = @"MTNEyeXYDoGrid";
NSString *MTNEyeXYDoTicksKey = @"MTNEyeXYDoTicks";
NSString *MTNEyeXYSamplesSavedKey = @"MTNEyeXYSamplesSaved";
NSString *MTNEyeXYDotSizeDegKey = @"MTNEyeXYDotSizeDeg";
NSString *MTNEyeXYDrawCalKey = @"MTNEyeXYDrawCal";
NSString *MTNEyeXYLEyeColorKey = @"MTNEyeXYLEyeColor";
NSString *MTNEyeXYREyeColorKey = @"MTNEyeXYREyeColor";
NSString *MTNEyeXYFadeDotsKey = @"MTNEyeXYFadeDots";
NSString *MTNEyeXYGridDegKey = @"MTNEyeXYGridDeg";
NSString *MTNEyeXYHScrollKey = @"MTNEyeXYHScroll";
NSString *MTNEyeXYMagKey = @"MTNEyeXYMag";
NSString *MTNEyeXYOneInNKey = @"MTNEyeXYOneInN";
NSString *MTNEyeXYVScrollKey = @"MTNEyeXYVScroll";
NSString *MTNEyeXYTickDegKey = @"MTNEyeXYTickDeg";
NSString *MTNEyeXYWindowVisibleKey = @"MTNEyeXYWindowVisible";

NSString *MTNXYAutosaveKey = @"MTNXYAutosave";

@interface MTNEyeXYController()

@property NSColor *nonTargetWindowColor;
@property NSLock *sampleLock;
@property NSColor *targetWindowColor;

@end

@implementation MTNEyeXYController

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
    [eyePlot removeDrawable:self];            // Remove ourselves, lowering our retainCount;
    [self close];                            // clean up
}

- (void) dealloc;
{
    NSRect r;

    r = eyePlot.visibleRect;
    [[NSUserDefaults standardUserDefaults] setFloat:r.origin.x forKey:MTNEyeXYHScrollKey];
    [[NSUserDefaults standardUserDefaults] setFloat:r.origin.y forKey:MTNEyeXYVScrollKey];
}

- (IBAction) doOptions:(id)sender;
{
//    [NSApp beginSheet:optionsSheet modalForWindow:[self window] modalDelegate:self
//       didEndSelector:nil contextInfo:nil];
    [self.window beginSheet:optionsSheet completionHandler:nil];
}

// Because we have added ourself as an LLDrawable to the eyePlot, this draw method
// will be called every time eyePlot redraws.  This allows us to put in any specific
// windows, etc that we want to display.

- (void)draw
{
    float defaultLineWidth = [NSBezierPath defaultLineWidth];

    // Draw the fixation window
    if (NSPointInRect(currentEyeDeg[kLeftEye], eyeWindowRectDeg)) {
        [[fixWindowColor highlightWithLevel:0.90] set];
        [NSBezierPath fillRect:eyeWindowRectDeg];
    }
    [fixWindowColor set];
    [NSBezierPath setDefaultLineWidth:defaultLineWidth * 4.0]; 
    [NSBezierPath strokeRect:eyeWindowRectDeg];

    // Draw the response windows
    for (LocType loc = 0; loc < kNumLocations; loc++) {
        NSColor *respWindowColor = (loc == trial.targetLoc) ? self.targetWindowColor : self.nonTargetWindowColor;
        if (NSPointInRect(currentEyeDeg[kLeftEye], responseWindowData[loc].windowDeg) ||
                                    NSPointInRect(currentEyeDeg[kRightEye], responseWindowData[loc].windowDeg))  {
            [[respWindowColor highlightWithLevel:0.80] set];
            [NSBezierPath fillRect:responseWindowData[loc].windowDeg];
        }
        [respWindowColor set];
        [NSBezierPath setDefaultLineWidth:(defaultLineWidth * ((inTrial) ? 4.0 : 1.0))];
        [NSBezierPath strokeRect:responseWindowData[loc].windowDeg];
        [NSBezierPath setDefaultLineWidth:defaultLineWidth];
    }
    
    // Draw the calibration for the fixation window
    if ([[NSUserDefaults standardUserDefaults] integerForKey:MTNEyeXYDrawCalKey]) {
        //[calColor set];
        [eyePlot.eyeLColor set];
        [calBezierPath[kLeftEye] stroke];
        [eyePlot.eyeRColor set];
        [calBezierPath[kRightEye] stroke];
    }
}

- (IBAction) endOptionSheet:(id)sender;
{
    [self setEyePlotValues];
    [optionsSheet orderOut:sender];
    [NSApp endSheet:optionsSheet returnCode:1];
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"MTNEyeXYController"]) != nil) {
//#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_14
        NSError *error;
        [[NSUserDefaults standardUserDefaults] registerDefaults:
            @{MTNEyeXYLEyeColorKey: [NSKeyedArchiver archivedDataWithRootObject:[NSColor blueColor]
            requiringSecureCoding:YES error:&error]}];
        [[NSUserDefaults standardUserDefaults] registerDefaults:
            @{MTNEyeXYREyeColorKey: [NSKeyedArchiver archivedDataWithRootObject:[NSColor blueColor]
            requiringSecureCoding:YES error:&error]}];
//#else
//        [[NSUserDefaults standardUserDefaults] registerDefaults:
//                    @{MTNEyeXYLEyeColorKey: [NSKeyedArchiver archivedDataWithRootObject:[NSColor blueColor]]}];
//        [[NSUserDefaults standardUserDefaults] registerDefaults:
//         @{MTNEyeXYREyeColorKey: [NSKeyedArchiver archivedDataWithRootObject:[NSColor blueColor]]}];
//#endif
        eyeXSamples[kLeftEye] = [[NSMutableData alloc] init];
        eyeYSamples[kLeftEye] = [[NSMutableData alloc] init];
        eyeXSamples[kRightEye] = [[NSMutableData alloc] init];
        eyeYSamples[kRightEye] = [[NSMutableData alloc] init];
        _sampleLock = [[NSLock alloc] init];
        [self window];                            // Force the window to load now
        self.shouldCascadeWindows = NO;
        self.windowFrameAutosaveName = MTNXYAutosaveKey;
        [eyePlot centerDisplay];
    }
    return self;
}

- (void)processEyeSamplePairs:(long)eyeIndex;
{
    NSEnumerator *enumerator;
    NSArray *pairs;
    NSValue *value;
    
    [self.sampleLock lock];
    pairs = [LLDataUtil pairXSamples:eyeXSamples[eyeIndex] withYSamples:eyeYSamples[eyeIndex]];
    [self.sampleLock unlock];
    if (pairs != nil) {
        enumerator = [pairs objectEnumerator];
        while ((value = [enumerator nextObject])) {
            currentEyeDeg[eyeIndex] = [unitsToDeg[eyeIndex] transformPoint:value.pointValue];
            [eyePlot addSample:currentEyeDeg[eyeIndex] forEye:eyeIndex];
        }
    }
}

- (void)setEyePlotValues;
{
    eyePlot.dotSizeDeg = [[NSUserDefaults standardUserDefaults] floatForKey:MTNEyeXYDotSizeDegKey];
    eyePlot.doDotFade = [[NSUserDefaults standardUserDefaults] boolForKey:MTNEyeXYFadeDotsKey];
//#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_13
    NSError *error;
    [eyePlot setEyeColor:[NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:
        [[NSUserDefaults standardUserDefaults] objectForKey:MTNEyeXYLEyeColorKey] error:&error] forEye:kLeftEye];
//#else
//    [eyePlot setEyeColor:[NSKeyedUnarchiver
//                unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] 
//                objectForKey:MTNEyeXYLEyeColorKey]] forEye:kLeftEye];
//#endif
    eyePlot.doGrid = [[NSUserDefaults standardUserDefaults] boolForKey:MTNEyeXYDoGridKey];
    [eyePlot setGridDeg:[[NSUserDefaults standardUserDefaults] floatForKey:MTNEyeXYGridDegKey]];
    [eyePlot setOneInN:[[NSUserDefaults standardUserDefaults] integerForKey:MTNEyeXYOneInNKey]];
    eyePlot.doTicks = [[NSUserDefaults standardUserDefaults] boolForKey:MTNEyeXYDoTicksKey];
    [eyePlot setTickDeg:[[NSUserDefaults standardUserDefaults] floatForKey:MTNEyeXYTickDegKey]];
    [eyePlot setSamplesToSave:[[NSUserDefaults standardUserDefaults] integerForKey:MTNEyeXYSamplesSavedKey]];
}

// Change the scaling factor for the view
// Because scaleUnitSquareToSize acts on the current scaling, not the original scaling,
// we have to work out the current scaling using the relative scaling of the eyePlot and
// its superview

- (void) setScaleFactor:(double)factor;
{
    float currentFactor, applyFactor;
    
    factor = MAX(factor, 1.0);  
    currentFactor = eyePlot.bounds.size.width / eyePlot.superview.bounds.size.width;
    applyFactor = MAX(1, factor) / currentFactor;
    [scrollView.contentView scaleUnitSquareToSize:NSMakeSize(applyFactor, applyFactor)];
    [self centerDisplay:self];
}

- (void)updateEyeCalibration:(long)eyeIndex eventData:(NSData *)eventData;
{
    LLEyeCalibrationData cal;
    
    [eventData getBytes:&cal length:sizeof(LLEyeCalibrationData)];
    
    unitsToDeg[eyeIndex].transformStruct = cal.calibration;
    degToUnits[eyeIndex].transformStruct = cal.calibration;
    [degToUnits[eyeIndex] invert];
    calBezierPath[eyeIndex] = [LLEyeCalibrator bezierPathForCalibration:cal];
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
    [[NSUserDefaults standardUserDefaults] setObject:@YES forKey:MTNEyeXYWindowVisibleKey];
}

// Initialization is handled through the following delegate method for our window 

- (void) windowDidLoad;
{
    calColor = [NSColor colorWithDeviceRed:0.60 green:0.45 blue:0.15 alpha:1.0];
    fixWindowColor = [NSColor colorWithDeviceRed:0.00 green:0.00 blue:1.00 alpha:1.0];
    self.nonTargetWindowColor = [NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0];
    self.targetWindowColor = [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0];
    unitsToDeg[kLeftEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    unitsToDeg[kRightEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    degToUnits[kLeftEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    degToUnits[kRightEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    [self setScaleFactor:[[NSUserDefaults standardUserDefaults] floatForKey:MTNEyeXYMagKey]];
    [self setEyePlotValues];
    [eyePlot addDrawable:self];
    [self changeZoom:slider];
    [eyePlot scrollPoint:NSMakePoint(
            [[NSUserDefaults standardUserDefaults] floatForKey:MTNEyeXYHScrollKey], 
            [[NSUserDefaults standardUserDefaults] floatForKey:MTNEyeXYVScrollKey])];
    
    [self.window setFrameUsingName:MTNXYAutosaveKey];            // Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MTNEyeXYWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }

    [scrollView setPostsBoundsChangedNotifications:YES];
    [super windowDidLoad];
}

- (BOOL) windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO forKey:MTNEyeXYWindowVisibleKey];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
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

- (void)eyeWindow:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    EyeWindowData fixWindowData;
    
    [eventData getBytes:&fixWindowData length:sizeof(EyeWindowData)];
    eyeWindowRectDeg = fixWindowData.windowDeg;
    [self->eyePlot setNeedsDisplay:YES];
}

// Just save the x eye data until we get the corresponding y eye data

- (void)eyeLXData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self.sampleLock lock];
    [eyeXSamples[kLeftEye] appendData:eventData];
    [self.sampleLock unlock];
    [self processEyeSamplePairs:kLeftEye];
}

- (void)eyeLYData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self.sampleLock lock];
    [eyeYSamples[kLeftEye] appendData:eventData];
    [self.sampleLock unlock];
}

- (void)eyeRXData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self.sampleLock lock];
    [eyeXSamples[kRightEye] appendData:eventData];
    [self.sampleLock unlock];
}

- (void)eyeRYData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self.sampleLock lock];
    [eyeYSamples[kRightEye] appendData:eventData];
    [self.sampleLock unlock];
    [self processEyeSamplePairs:kRightEye];
}

// There are kNumLocation response windows that need to be saved.  The target location for the current
// trial is specified by trial.targetLoc;

- (void)responseWindow:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    EyeWindowData rWindowData;
    
    [eventData getBytes:&rWindowData length:sizeof(EyeWindowData)];
    responseWindowData[rWindowData.index] = rWindowData;
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&trial length:sizeof(TrialDesc)];
    inTrial = YES;
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    inTrial = NO;
}

@end
