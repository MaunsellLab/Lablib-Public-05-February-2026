//
//  OMEyeXYController.m
//  OptoMap Task
//
//  XY Display of eye position.
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright 2003-2022. All rights reserved.
//

#define NoGlobals

#import "OMEyeXYController.h"
#import <Lablib/LLDataUtil.h>
#import <Lablib/LLStandardDataEvents.h>

#define kCircleRadiusDeg    0.15
#define kCrossArmDeg        0.25
#define kLineWidthDeg        0.02

NSString *OMEyeXYAutosaveKey = @"OMEyeXYAutosave";
NSString *OMEyeXYDoDotFadeKey = @"OMEyeXYDoDotFade";
NSString *OMEyeXYDoDrawCalKey = @"OMEyeXYDoDrawCal";
NSString *OMEyeXYDoGridKey = @"OMEyeXYDoGrid";
NSString *OMEyeXYDoTicksKey = @"OMEyeXYDoTicks";
NSString *OMEyeXYDotSizeDegKey = @"OMEyeXYDotSizeDeg";
NSString *OMEyeXYGridDegKey = @"OMEyeXYGridDeg";
NSString *OMEyeXYHScrollKey = @"OMEyeXYHScroll";
NSString *OMEyeXYMagKey = @"OMEyeXYMag";
NSString *OMEyeXYVScrollKey = @"OMEyeXYVScroll";
NSString *OMEyeXYWindowVisibleKey = @"OMEyeXYWindowVisible";
NSString *OMEyeXYLEyeColorKey = @"OMEyeXYLEyeColor";
NSString *OMEyeXYREyeColorKey = @"OMEyeXYREyeColor";
NSString *OMEyeXYSamplesToSaveKey = @"OMEyeXYSamplesToSave";
NSString *OMEyeXYTickDegKey = @"OMEyeXYTickDeg";
NSString *OMEyeXYOneInNKey = @"OMEyeXYOneInN";

@implementation OMEyeXYController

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
//    long eyeIndex;
     NSRect r;
    
    r = eyePlot.visibleRect;
    [[NSUserDefaults standardUserDefaults] setFloat:r.origin.x forKey:OMEyeXYHScrollKey];
    [[NSUserDefaults standardUserDefaults] setFloat:r.origin.y forKey:OMEyeXYVScrollKey];
}

- (IBAction)doOptions:(id)sender;
{    
//    [NSApp beginSheet:optionsSheet modalForWindow:[self window] modalDelegate:self didEndSelector:nil contextInfo:nil];
    [self.window beginSheet:optionsSheet completionHandler:nil];
}

// Because we have added ourself as an LLDrawable to the eyePlot, this draw method
// will be called every time eyePlot redraws.  This allows us to put in any specific
// windows, etc that we want to display.

- (void)draw;
{
    float defaultLineWidth = [NSBezierPath defaultLineWidth];

// Draw the fixation window

    if (inWindow) {
        [[fixWindowColor highlightWithLevel:0.90] set];
        [NSBezierPath fillRect:eyeWindowRectDeg];
    }
    [fixWindowColor set];
    [NSBezierPath setDefaultLineWidth:defaultLineWidth * 4.0]; 
    [NSBezierPath strokeRect:eyeWindowRectDeg];

// Draw the calibration for the fixation window
    
    if ([[NSUserDefaults standardUserDefaults] integerForKey:OMEyeXYDoDrawCalKey]) {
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

- (instancetype) init;
{
    NSError *error;

    if ((self = [super initWithWindowNibName:@"OMEyeXYController"]) != Nil) {
         [self setShouldCascadeWindows:NO];
        self.windowFrameAutosaveName = OMEyeXYAutosaveKey;
        if (@available(macOS 10.13, *)) {
            [[NSUserDefaults standardUserDefaults] registerDefaults:@{OMEyeXYLEyeColorKey:
                [NSKeyedArchiver archivedDataWithRootObject:[NSColor blueColor] requiringSecureCoding:YES error:&error]}];
            [[NSUserDefaults standardUserDefaults] registerDefaults:@{OMEyeXYREyeColorKey:
                [NSKeyedArchiver archivedDataWithRootObject:[NSColor redColor] requiringSecureCoding:YES error:&error]}];
        }
        else {
#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_13
            [[NSUserDefaults standardUserDefaults] registerDefaults:@{OMEyeXYLEyeColorKey:
                    [NSKeyedArchiver archivedDataWithRootObject:[NSColor blueColor]
                    requiringSecureCoding:YES error:&error]}];
            [[NSUserDefaults standardUserDefaults] registerDefaults:@{OMEyeXYREyeColorKey:
                    [NSKeyedArchiver archivedDataWithRootObject:[NSColor redColor]
                    requiringSecureCoding:YES error:&error]}];
#else
            [[NSUserDefaults standardUserDefaults] registerDefaults:@{OMEyeXYLEyeColorKey:
                          [NSKeyedArchiver archivedDataWithRootObject:[NSColor blueColor]]}];
            [[NSUserDefaults standardUserDefaults] registerDefaults:@{OMEyeXYREyeColorKey:
                          [NSKeyedArchiver archivedDataWithRootObject:[NSColor redColor]]}];
#endif
        }
        eyeXSamples[kLeftEye] = [[NSMutableData alloc] init];
        eyeYSamples[kLeftEye] = [[NSMutableData alloc] init];
        eyeXSamples[kRightEye] = [[NSMutableData alloc] init];
        eyeYSamples[kRightEye] = [[NSMutableData alloc] init];
        sampleLock = [[NSLock alloc] init];
        [self setShouldCascadeWindows:NO];
        self.windowFrameAutosaveName = @"OMXYAutosave";
        [self window];                            // Force the window to load now
    }
    return self;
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
            while (value = [enumerator nextObject]) {
                currentEyeDeg[eyeIndex] = [unitsToDeg[eyeIndex] transformPoint:value.pointValue];
                [eyePlot addSample:currentEyeDeg[eyeIndex] forEye:eyeIndex];
            }
        }
    }
    if ((!inWindow && 
         (NSPointInRect(currentEyeDeg[kLeftEye], eyeWindowRectDeg) || 
          NSPointInRect(currentEyeDeg[kRightEye], eyeWindowRectDeg))) ||
        (inWindow && (!NSPointInRect(currentEyeDeg[kLeftEye], eyeWindowRectDeg) &&
                      !NSPointInRect(currentEyeDeg[kRightEye], eyeWindowRectDeg)))) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self->eyePlot setNeedsDisplayInRect:[self->eyePlot pixRectFromDegRect:self->eyeWindowRectDeg]];
        });
        inWindow = !inWindow;
    }
}

- (void)setEyePlotValues;
{
    eyePlot.dotSizeDeg = [[NSUserDefaults standardUserDefaults] floatForKey:OMEyeXYDotSizeDegKey];
    eyePlot.doDotFade = [[NSUserDefaults standardUserDefaults] boolForKey:OMEyeXYDoDotFadeKey];
#if MAC_OS_X_VERSION_MAX_ALLOWED >= MAC_OS_X_VERSION_10_13
    NSError *error;
    [eyePlot setEyeColor:[NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:
            [[NSUserDefaults standardUserDefaults] objectForKey:OMEyeXYLEyeColorKey] error:&error] forEye:kLeftEye];
    [eyePlot setEyeColor:[NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:
            [[NSUserDefaults standardUserDefaults] objectForKey:OMEyeXYREyeColorKey] error:&error] forEye:kRightEye];
#else
    [eyePlot setEyeColor:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults]
                objectForKey:FTEyeXYLEyeColorKey]] forEye:kLeftEye];
    [eyePlot setEyeColor:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults]
                objectForKey:FTEyeXYREyeColorKey]] forEye:kRightEye];
#endif
    eyePlot.doGrid = [[NSUserDefaults standardUserDefaults] boolForKey:OMEyeXYDoGridKey];
    [eyePlot setGridDeg:[[NSUserDefaults standardUserDefaults] floatForKey:OMEyeXYGridDegKey]];
    eyePlot.oneInN = [[NSUserDefaults standardUserDefaults] integerForKey:OMEyeXYOneInNKey];
    eyePlot.doTicks = [[NSUserDefaults standardUserDefaults] boolForKey:OMEyeXYDoTicksKey];
    [eyePlot setTickDeg:[[NSUserDefaults standardUserDefaults] floatForKey:OMEyeXYTickDegKey]];
    [eyePlot setSamplesToSave:[[NSUserDefaults standardUserDefaults] integerForKey:OMEyeXYSamplesToSaveKey]];
}

// Change the scaling factor for the view
// Because scaleUnitSquareToSize acts on the current scaling, not the original scaling,
// we have to work out the current scaling using the relative scaling of the eyePlot and
// its superview

- (void) setScaleFactor:(double)factor;
{
    float currentFactor, applyFactor;
  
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

- (void)windowDidBecomeKey:(NSNotification *)aNotification {

    [[NSUserDefaults standardUserDefaults] setObject:@YES
                forKey:OMEyeXYWindowVisibleKey];
}


// Initialization is handled through the following delegate method for our window 

- (void) windowDidLoad {

    fixWindowColor = [NSColor colorWithDeviceRed:0.00 green:0.00 blue:1.00 alpha:1.0];
    unitsToDeg[kLeftEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    unitsToDeg[kRightEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    degToUnits[kLeftEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    degToUnits[kRightEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    [self setScaleFactor:[[NSUserDefaults standardUserDefaults] floatForKey:OMEyeXYMagKey]];
    [self setEyePlotValues];
//    [eyePlot setDrawOnlyDirtyRect:YES];
    [eyePlot addDrawable:self];
    [self changeZoom:slider];
    [eyePlot scrollPoint:NSMakePoint([[NSUserDefaults standardUserDefaults] floatForKey:OMEyeXYHScrollKey],
                                     [[NSUserDefaults standardUserDefaults] floatForKey:OMEyeXYVScrollKey])];
    
    [self.window setFrameUsingName:@"OMXYAutosave"];            // Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:OMEyeXYWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }
    [scrollView setPostsBoundsChangedNotifications:YES];
    [super windowDidLoad];
}

- (BOOL) windowShouldClose:(NSNotification *)aNotification {

    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO
                forKey:OMEyeXYWindowVisibleKey];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;
}

// Methods related to data events follow:

// Update the display of the calibration in the xy window.  We get the calibration structure
// and use it to construct crossing lines that mark ±1 degree.


- (void)eyeLeftCalibration:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self updateEyeCalibration:kLeftEye eventData:eventData];
}

- (void)eyeRightCalibration:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [self updateEyeCalibration:kRightEye eventData:eventData];
}

- (void)eyeLXData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [sampleLock lock];
    [eyeXSamples[kLeftEye] appendData:eventData];
    [sampleLock unlock];
    //    [self processEyeSamplePairs];
}

- (void)eyeLYData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [sampleLock lock];
    [eyeYSamples[kLeftEye] appendData:eventData];
    [sampleLock unlock];
    [self processEyeSamplePairs];
}

- (void)eyeRXData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [sampleLock lock];
    [eyeXSamples[kRightEye] appendData:eventData];
    [sampleLock unlock];
    //    [self processEyeSamplePairs];
}

- (void)eyeRYData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [sampleLock lock];
    [eyeYSamples[kRightEye] appendData:eventData];
    [sampleLock unlock];
    [self processEyeSamplePairs];
}

- (void)eyeWindow:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    EyeWindowData fixWindowData;
    
    [eventData getBytes:&fixWindowData length:sizeof(EyeWindowData)];
    eyeWindowRectDeg = fixWindowData.windowDeg;
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->eyePlot setNeedsDisplay:YES];
    });
}


@end
