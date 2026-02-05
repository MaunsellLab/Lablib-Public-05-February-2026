//
// LLEyeXYController.m
//
// XY Display of eye position.
//
// Copyright 2006-2026 All rights reserved.
//

#import "LLEyeXYController.h"
#import <Lablib/LLDataUtil.h>
#import <Lablib/LLDataToColorTransformer.h>

#define kCircleRadiusDeg    0.15
#define kCrossArmDeg        0.25

#define kEyeXYAutoSaveKey       @"eyeXYAutoSave"
#define kEyeXYDoGridKey         @"eyeXYDoGrid"
#define kEyeXYDoTicksKey        @"eyeXYDoTicks"
#define kEyeXYDotWidthDegKey    @"eyeXYDotWidthDeg"
#define kEyeXYDrawCalKey        @"eyeXYDrawCal"
#define kEyeXYEyeToDisplayKey   @"eyeToDisplay"         // Different format to align with LLBehaveController
#define kEyeXYEyeToUseKey       @"eyeToUse"             // Different format to align with LLBehaveController
#define kEyeXYEyeWindowShapeKey @"eyeWindowShape"       // Different format to align with LLBehaveController
#define kEyeXYFadeDotsKey       @"eyeXYFadeDots"
#define kEyeXYGridDegKey        @"eyeXYGridDeg"
#define kEyeXYHScrollKey        @"eyeXYHScroll"
#define kEyeXYLEyeColorKey      @"eyeXYLEyeColor"
#define kEyeXYMagKey            @"eyeXYMag"
#define kEyeXYNumSamplesKey     @"eyeXYNumSamples"
#define kEyeXYOneInNKey         @"eyeXYOneInN"
#define kEyeXYREyeColorKey      @"eyeXYREyeColor"
#define kEyeXYTickDegKey        @"eyeXYTickDeg"
#define kEyeXYVScrollKey        @"eyeXYVScroll"
#define kEyeXYWindowVisible     @"eyeXYWindowVisible"

#define prefixedKey(theKey)     [LLTextUtil capitalize:theKey prefix:_task.prefix]

typedef struct {
    NSString *name;
    id outlet;
    float defaultValue;
} BindingParams;

@interface LLEyeXYController()

@property NSString *eyeXYAutoSave;
@property BOOL eyeXYDoGrid;
@property BOOL eyeXYDoTicks;
@property float eyeXYDotWidthDeg;
@property BOOL eyeXYDrawCal;
@property EyeSelection eyeToUse;                        // Different format to align with LLBehaveController
@property EyeSelection eyeToDisplay;                    // Different format to align with LLBehaveController
@property (nonatomic) long eyeWindowShape;              // Special treatment when shape changes
@property BOOL eyeXYFadeDots;
@property float eyeXYGridDeg;
@property float eyeXYHScroll;
@property NSColor *eyeXYLEyeColor;
@property float eyeXYMag;
@property long eyeXYNumSamples;
@property long eyeXYOneInN;
@property NSColor *eyeXYREyeColor;
@property float eyeXYTickDeg;
@property float eyeXYVScroll;
@property BOOL eyeXYWindowVisible;
@property BOOL inTrial;
@property NSLock *sampleLock;
@property (strong, readonly) LLTaskPlugIn *task;
@property (strong) NSMutableArray *eyeWindows;

@property IBOutlet NSTextField      *dotWidthDegField;
@property IBOutlet NSButton         *drawCalButton;
@property IBOutlet NSButton         *drawGridButton;
@property IBOutlet NSButton         *drawTicksButton;
@property IBOutlet LLEyeXYView      *eyePlot;
@property IBOutlet NSPopUpButton    *eyeToDisplayMenu;
@property IBOutlet NSPopUpButton    *eyeToUseMenu;
@property IBOutlet NSPopUpButton    *eyeWindowShapeMenu;
@property IBOutlet NSButton         *fadeDotsButton;
@property IBOutlet NSTextField      *gridSpacingDegField;
@property IBOutlet NSScroller       *hPlotScroller;
@property IBOutlet NSColorWell      *lEyeColor;
@property IBOutlet NSTextField      *numSamplesField;
@property IBOutlet NSTextField      *oneInNField;
@property IBOutlet NSPanel          *optionsSheet;
@property IBOutlet NSColorWell      *rEyeColor;
@property IBOutlet NSScrollView     *scrollView;
@property IBOutlet NSSlider         *slider;
@property IBOutlet NSTextField      *tickSpacingDegField;
@property IBOutlet NSScroller       *vPlotScroller;
@property IBOutlet NSSlider         *magSlider;

@end

@implementation LLEyeXYController

NSBezierPath            *calBezierPath[kEyes];
NSColor                 *calColor;
NSPoint                 currentEyeDeg[kEyes];
NSAffineTransform       *degToUnits[kEyes];
NSMutableData           *eyeXSamples[kEyes];
NSMutableData           *eyeYSamples[kEyes];
NSAffineTransform       *unitsToDeg[kEyes];

- (void)addEyeWindow:(LLEyeWindow *)newWindow;
{
    newWindow.shape = [[NSUserDefaults standardUserDefaults] integerForKey:prefixedKey(kEyeXYEyeWindowShapeKey)];
    [_eyeWindows addObject:newWindow];
}

- (IBAction)centerDisplay:(id)sender;
{
    [_eyePlot centerDisplay];
}

- (IBAction)changeZoom:(id)sender;
{
    [self setScaleFactor:[sender floatValue]];
}

- (void)deactivate;
{
    [self close];                            // clean up
    [_eyeWindows removeAllObjects];
}

- (void) dealloc;
{
    NSRect r = _eyePlot.visibleRect;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setFloat:r.origin.x forKey:prefixedKey(kEyeXYHScrollKey)];
    [defaults setFloat:r.origin.y forKey:prefixedKey(kEyeXYVScrollKey)];
}

- (void)doBindings;
{
    NSString *name;
    BindingParams bindings[] = {
        {kEyeXYDoGridKey, _drawGridButton, 1},
        {kEyeXYDoTicksKey, _drawTicksButton, 1},
        {kEyeXYDotWidthDegKey, _dotWidthDegField, 0.1},
        {kEyeXYDrawCalKey, _drawCalButton, 1},
        {kEyeXYEyeToDisplayKey, _eyeToDisplayMenu, kUseBothEyes},
        {kEyeXYEyeToUseKey, _eyeToUseMenu, kUseBothEyes},
        {kEyeXYEyeWindowShapeKey, _eyeWindowShapeMenu, 0},
        {kEyeXYFadeDotsKey, _fadeDotsButton, 1},
        {kEyeXYGridDegKey, _gridSpacingDegField, 0.1},
        {kEyeXYHScrollKey, _hPlotScroller, 0},
        {kEyeXYMagKey, _magSlider, 1.0},
        {kEyeXYOneInNKey, _oneInNField, 1},
        {kEyeXYNumSamplesKey, _numSamplesField, 200},
        {kEyeXYTickDegKey, _tickSpacingDegField, 0.1},
        {kEyeXYVScrollKey, _vPlotScroller, 0},
        {nil, nil, 0.0}
    };
    BindingParams colorBindings[] = {
        {kEyeXYLEyeColorKey, _lEyeColor, 0},
        {kEyeXYREyeColorKey, _rEyeColor, 0},
        {nil, nil, 0.0}
    };
    NSUserDefaultsController *defaultsController = [NSUserDefaultsController sharedUserDefaultsController];
    for (long index = 0; ; index++) {
        NSDictionary *optionsDict =
                        [NSDictionary dictionaryWithObjectsAndKeys:@YES, NSValidatesImmediatelyBindingOption, nil];
        if ((name = bindings[index].name) == nil) {
            break;
        }
        NSString *theKey = prefixedKey(name);
        [[defaultsController defaults] registerDefaults:[NSDictionary
                dictionaryWithObject:[NSNumber numberWithFloat:bindings[index].defaultValue] forKey:theKey]];
        NSString *bindItem = ([[bindings[index].outlet className] isEqualToString:@"NSPopUpButton"]) ?
            @"selectedIndex" : @"value";
        [bindings[index].outlet bind:bindItem toObject:defaultsController
                withKeyPath:[NSString stringWithFormat:@"values.%@", theKey] options:optionsDict];
        [self bind:name toObject:defaultsController withKeyPath:[NSString stringWithFormat:@"values.%@", theKey]
                options:(@{NSContinuouslyUpdatesValueBindingOption:@NO})];
    }
    LLDataToColorTransformer *colorTranformer = [[LLDataToColorTransformer alloc] init];
    for (long index = 0; index < kEyes; index++) {
        NSError *error;
        NSDictionary *optionsDict = [NSDictionary dictionaryWithObjectsAndKeys:
                colorTranformer, NSValueTransformerBindingOption, @YES, NSValidatesImmediatelyBindingOption, nil];
        name = colorBindings[index].name;
        NSString *theKey = prefixedKey(name);
        NSString *keyPath = [NSString stringWithFormat:@"values.%@", theKey];
        [[defaultsController defaults] registerDefaults:
                [NSDictionary dictionaryWithObject:[NSKeyedArchiver archivedDataWithRootObject:
                ((index == kLeftEye) ? [NSColor blueColor] : [NSColor redColor])
                requiringSecureCoding:YES error:&error] forKey:theKey]];
        [colorBindings[index].outlet bind:@"value" toObject:defaultsController withKeyPath:keyPath options:optionsDict];
        [self bind:name toObject:defaultsController withKeyPath:keyPath
           options:(@{NSContinuouslyUpdatesValueBindingOption:@NO})];
    }
}

- (IBAction)doOptions:(id)sender;
{
    [self.window beginSheet:_optionsSheet completionHandler:nil];
}

// Because we have added ourself as an LLDrawable to our LLEyeXYPlot, this draw method will be called every time
// that eyePlot redraws. This allows us to put in any specific windows, etc that we want to display.
- (void)draw
{
    // Draw all eye windows in the window list
    for (LLEyeWindow *theWindow in _eyeWindows) {
        BOOL inWindow = NO;
        if (theWindow.fillMode == kFillWhenIn) {
            switch (_task.behaveMonitor.eyeToUse) {
                case kUseLeftEye:
                    inWindow = NSPointInRect(currentEyeDeg[kLeftEye], theWindow.rectDeg);
                    break;
                case kUseRightEye:
                    inWindow = NSPointInRect(currentEyeDeg[kRightEye], theWindow.rectDeg);
                    break;
                case kUseBothEyes:
                    inWindow = NSPointInRect(currentEyeDeg[kLeftEye], theWindow.rectDeg) &&
                    NSPointInRect(currentEyeDeg[kRightEye], theWindow.rectDeg);
                    break;
            }
        }
        if (inWindow || theWindow.fillMode == kFillAlways) {
            [[theWindow.color highlightWithLevel:0.90] set];
            [theWindow.bezierPath fill];
        }
        [theWindow.color set];
        [theWindow.bezierPath stroke];
    }
    // Draw the calibration for the fixation window
    if ([[NSUserDefaults standardUserDefaults] integerForKey:prefixedKey(kEyeXYDrawCalKey)]) {
        [_eyePlot.eyeLColor set];
        [calBezierPath[kLeftEye] stroke];
        [_eyePlot.eyeRColor set];
        [calBezierPath[kRightEye] stroke];
    }
}

- (IBAction)endOptionSheet:(id)sender;
{
    [self setEyePlotValues];
    [_optionsSheet orderOut:sender];
    [NSApp endSheet:_optionsSheet returnCode:1];
}

- (instancetype)initForTask:(LLTaskPlugIn *)theTask;
{
    if ((self = [super initWithWindowNibName:@"LLEyeXYController"]) != nil) {
        eyeXSamples[kLeftEye] = [[NSMutableData alloc] init];
        eyeYSamples[kLeftEye] = [[NSMutableData alloc] init];
        eyeXSamples[kRightEye] = [[NSMutableData alloc] init];
        eyeYSamples[kRightEye] = [[NSMutableData alloc] init];
        _sampleLock = [[NSLock alloc] init];
        _task = theTask;
        _eyeWindows = [[NSMutableArray alloc] init];
        [self window];                          // Force the window to load
        NSString *prefixedKey = [LLTextUtil capitalize:kEyeXYEyeToDisplayKey prefix:_task.prefix];
        [_eyePlot bind:kEyeXYEyeToDisplayKey toObject:[NSUserDefaultsController sharedUserDefaultsController]
            withKeyPath:[NSString stringWithFormat:@"values.%@", prefixedKey]
            options:(@{NSContinuouslyUpdatesValueBindingOption:@NO})];
    }
    return self;
}

- (void)processEyeSamplePairs:(long)eyeIndex;
{
    [self.sampleLock lock];
    NSArray *pairs = [LLDataUtil pairXSamples:eyeXSamples[eyeIndex] withYSamples:eyeYSamples[eyeIndex]];
    [self.sampleLock unlock];
    if (pairs != nil) {
        for (NSValue *value in pairs) {
            currentEyeDeg[eyeIndex] = [unitsToDeg[eyeIndex] transformPoint:value.pointValue];
            [_eyePlot addSample:currentEyeDeg[eyeIndex] forEye:eyeIndex];
        }
    }
}

- (void)setEyePlotValues;
{
    NSError *error;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [_eyePlot setEyeColor:[NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:
        [defaults objectForKey:prefixedKey(kEyeXYLEyeColorKey)] error:&error] forEye:kLeftEye];
    [_eyePlot setEyeColor:[NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:
        [defaults objectForKey:prefixedKey(kEyeXYREyeColorKey)] error:&error] forEye:kRightEye];
    _eyePlot.doGrid = [defaults boolForKey:prefixedKey(kEyeXYDoGridKey)];
    _eyePlot.dotSizeDeg = [defaults floatForKey:prefixedKey(kEyeXYDotWidthDegKey)];
    _eyePlot.doDotFade = [defaults boolForKey:prefixedKey(kEyeXYFadeDotsKey)];
    [_eyePlot setGridDeg:[defaults floatForKey:prefixedKey(kEyeXYGridDegKey)]];
    [_eyePlot setOneInN:[defaults integerForKey:prefixedKey(kEyeXYOneInNKey)]];
    _eyePlot.doTicks = [defaults boolForKey:prefixedKey(kEyeXYDoTicksKey)];
    [_eyePlot setTickDeg:[defaults floatForKey:prefixedKey(kEyeXYTickDegKey)]];
    [_eyePlot setSamplesToSave:[defaults integerForKey:prefixedKey(kEyeXYNumSamplesKey)]];
}

- (void)setEyeWindowShape:(long)newShape;
{
    _eyeWindowShape = newShape;
    for (LLEyeWindow *theWindow in _eyeWindows) {
        theWindow.shape = _eyeWindowShape;
    }
}

// Change the scaling factor for the view
// Because scaleUnitSquareToSize acts on the current scaling, not the original scaling,
// we have to work out the current scaling using the relative scaling of the eyePlot and
// its superview
- (void) setScaleFactor:(double)factor;
{
    factor = MAX(factor, 1.0);
    float currentFactor = _eyePlot.bounds.size.width / _eyePlot.superview.bounds.size.width;
    float applyFactor = MAX(1, factor) / currentFactor;
    [_scrollView.contentView scaleUnitSquareToSize:NSMakeSize(applyFactor, applyFactor)];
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
    [[NSUserDefaults standardUserDefaults] setObject:@YES forKey:prefixedKey(kEyeXYWindowVisible)];
}

// Initialization is handled through the following delegate method for our window
- (void)windowDidLoad;
{
    [super windowDidLoad];
    calColor = [NSColor colorWithDeviceRed:0.60 green:0.45 blue:0.15 alpha:1.0];
    unitsToDeg[kLeftEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    unitsToDeg[kRightEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    degToUnits[kLeftEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    degToUnits[kRightEye] = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [self doBindings];                                      // do bindings before adding drawable
    [self addEyeWindow:_task.behaveMonitor.fixWindow];      // add fix window after doing bindings
    [self setScaleFactor:[defaults floatForKey:prefixedKey(kEyeXYMagKey)]];
    [self setEyePlotValues];
    [_eyePlot addDrawable:self];
    [self changeZoom:_slider];
    [_eyePlot scrollPoint:NSMakePoint([defaults floatForKey:prefixedKey(kEyeXYHScrollKey)],
            [defaults floatForKey:prefixedKey(kEyeXYVScrollKey)])];
    [self.window setFrameUsingName:prefixedKey(kEyeXYAutoSaveKey)];            // Needed when opened a second time
    if ([defaults boolForKey:prefixedKey(kEyeXYWindowVisible)]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }
    [_scrollView setPostsBoundsChangedNotifications:YES];
    self.shouldCascadeWindows = NO;
    self.windowFrameAutosaveName = prefixedKey(kEyeXYAutoSaveKey);
    [_eyePlot centerDisplay];
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO forKey:prefixedKey(kEyeXYWindowVisible)];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;
}

// MARK: Lablib event handlers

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

// Make sure the display gets updated whenever an eye window is posted
- (void)eyeWindow:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [_eyePlot setNeedsDisplay:YES];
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

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    _inTrial = YES;
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    _inTrial = NO;
}

@end
