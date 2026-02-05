/*
RFMapStimuli.m
Stimulus generation
December 26, 2004 John Maunsell
*/

#import "RF.h"
#import "RFMapStimuli.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLVisualStimParams.h>

//#define kGridGray                0.6

#define kRFGridSpacingDegKey    @"RFGridSpacingDeg"
#define kRFGridDisplayUnitsKey  @"RFGridDisplayUnits"
#define kRFMonitorIDString      @"RFMapStimulus"
#define keys @[kRFDisplayModeKey, kRFDoMouseGateKey, kRFStimTypeKey, kRFDoGridKey]


@interface RFMapStimuli()
{
    long barColorIndex;
    MTLClearColor clearColor;
    NSColor *fixForeColor;
    BOOL flashOn;
    LLFixTarget *flashStim;
    BOOL mouseButtonDown;
    BOOL mouseInside;
    NSArray *barColors;
}
@end

@implementation RFMapStimuli

- (void)advanceBarColor;
{
    if ([[NSUserDefaults standardUserDefaults] integerForKey:kRFStimTypeKey] == kBarStimulus) {
        barColorIndex = ++barColorIndex % barColors.count;
        [bar setForeColor:barColors[barColorIndex]];
    }
}

- (void)checkStimState;
{
    NSMutableArray *enableArray = [[NSMutableArray alloc] init];
    if ((self.behaviorMode >= self.displayMode) && (mouseButtonDown || !self.doMouseGate) && mouseInside) {
        if (!self.stimulusOn) {
           [self.currentStimulus directSetAzimuthDeg:self.mouseLocationDeg.x elevationDeg:self.mouseLocationDeg.y];
            self.currentStimulus.onFrame = self.stimFrame = 0;
            self.currentStimulus.offFrame = -1;
            self.stimulusOn = YES;
            if (self.stimType == kGaborStimulus) {
                [gabor store];
                if ([[NSUserDefaults standardUserDefaults] boolForKey:kRFReverseGaborDirKey]) {
                    long framesCount = task.stimController.frameRateHz / 2;
                    NSMutableArray *gaborStimList = [[NSMutableArray alloc] init];
                    long cycle;
                    for (cycle = 0; cycle < 10; cycle++) {
                        LLVisualStimParams *stimParams0 = [[LLVisualStimParams alloc] init];
                        LLVisualStimParams *stimParams1 = [[LLVisualStimParams alloc] init];
                        stimParams0.directionDeg = gabor.directionDeg;
                        stimParams1.directionDeg = ((long)(gabor.directionDeg + 180.0)) % 360;
                        stimParams0.onFrame = cycle * 2 * framesCount;
                        stimParams0.offFrame = stimParams1.onFrame = (cycle * 2 + 1) * framesCount;
                        stimParams1.offFrame = (cycle * 2 + 2) * framesCount;
                        [gaborStimList addObject:stimParams0];
                        [gaborStimList addObject:stimParams1];
                    }
                    LLVisualStimParams *stimParams0 = [[LLVisualStimParams alloc] init];
                    stimParams0.directionDeg = gabor.directionDeg;
                    stimParams0.onFrame = cycle * 2 * framesCount;
                    stimParams0.offFrame = -1;
                    [gaborStimList addObject:stimParams0];
                    [gabor setStimSequence:gaborStimList];
                }
            }
            else if (self.stimType == kPlaidStimulus) {
                [plaid store];
            }
            [enableArray addObject:self.currentStimulus];
        }
    }
    else if (self.stimulusOn) {
        self.currentStimulus.enabled = self.stimulusOn = NO;
    }
    if (self.doGrid && !self.gridOn) {
        self.grid.onFrame = 0;
        self.grid.offFrame = -1;
        self.gridOn = YES;
        [enableArray addObject:self.grid];
    }
    else if (!self.doGrid && self.gridOn) {
        self.grid.enabled = self.gridOn = NO;
    }
    if (enableArray.count > 0) {
        [task.stimController atomicEnable:enableArray];
    }
}

- (void)changeSize:(float)factor;
{
    switch (self.stimType) {
        case kBarStimulus:
            bar.lengthDeg = (bar.lengthDeg  * factor);
            break;
        case kGaborStimulus:
            gabor.radiusDeg = (gabor.radiusDeg  * factor);
            gabor.sigmaDeg = (gabor.sigmaDeg  * factor);
            break;
        case kDotsStimulus:
            dots.radiusDeg = (dots.radiusDeg  * factor);
            break;
        case kPlaidStimulus:
            plaid.radiusDeg = (plaid.radiusDeg  * factor);
            plaid.sigmaDeg = (plaid.sigmaDeg  * factor);
            break;
        default:
            break;
    }
}

- (void)changeWidth:(float)factor;
{
    switch (self.stimType) {
        case kBarStimulus:
            bar.widthDeg = (bar.widthDeg  * factor);
            break;
        case kGaborStimulus:
            gabor.spatialFreqCPD = (gabor.spatialFreqCPD / factor);
            break;
        case kDotsStimulus:
            dots.density = (dots.density * factor);
            [dots makeMovie:5000];
            break;
        case kPlaidStimulus:
            plaid.spatialFreqCPD0 = plaid.spatialFreqCPD0 / factor;
            plaid.spatialFreqCPD1 = plaid.spatialFreqCPD1 / factor;
            break;
        default:
            break;
    }
}

- (void)dealloc;
{
    [task.monitorController removeMonitorWithID:kRFMonitorIDString];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:NSWindowDidResizeNotification
                                                                            object:task.stimController.window];
}

- (void)doStimSettings;
{
    if (self.stimType == kGaborStimulus) {
        [gabor store];
    }
    else if (self.stimType == kPlaidStimulus) {
        [plaid store];
    }
    [self.currentStimulus runSettingsDialog];
}

- (void)flashScreen:(BOOL)state;
{
    if (state && !flashOn) {
        flashOn = YES;
        flashStim.onFrame = 0;
        flashStim.offFrame = -1;
        fixForeColor = self.fixSpot.foreColor;
        [self.fixSpot directSetForeColor:[NSColor colorWithCalibratedRed:0.0 green:0.0 blue:0.0 alpha:1.0]];
        [task.stimController atomicEnable:[NSArray arrayWithObject:flashStim]];
    }
    if (!state && flashOn) {
        flashOn = NO;
        [task.stimController disable:[NSArray arrayWithObject:flashStim]];
        [self.fixSpot directSetForeColor:fixForeColor];
    }
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    if (self.shuttingDown) {
        return;
    }
    // If the cursor has moved onto or off of the display, update its visibility
    if (self.hideCursorCount == 0 && mouseInside) {
        CGDisplayHideCursor(kCGDirectMainDisplay);
        self.hideCursorCount++;
        [task.dataDoc putEvent:@"stimulusOn" withData:&frame];
    }
    else if (self.hideCursorCount > 0 && !mouseInside) {
        while (self.hideCursorCount > 0) {
            CGDisplayShowCursor(kCGDirectMainDisplay);
            self.hideCursorCount--;
        }
        [task.dataDoc putEvent:@"stimulusOff" withData:&frame];
    }
    
    NSPoint stimCenterDeg = self.mouseLocationDeg;
    [self.currentStimulus directSetAzimuthDeg:stimCenterDeg.x elevationDeg:stimCenterDeg.y];
    _stimFrame++;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        _monitor = [[LLIntervalMonitor alloc] initWithID:kRFMonitorIDString description:@"Stimulus frame intervals"];
        [task.monitorController addMonitor:_monitor];

        // For each of the fix spot entries in our settings dialog, set the fix spot
        // to the current value and set up to receive report when the value changes.
 
        _observerKeys = [[LLObserverKeys alloc] init];
        self.observerKeyArray = keys;
        for (long index = 0; index < kCircleSteps; index++) {
            rotationCos[index] = cos(index * kAngleStep * kRadiansPerDeg);
            rotationSin[index] = sin(index * kAngleStep * kRadiansPerDeg);
        }
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(windowDidResize:)
                                                name:NSWindowDidResizeNotification object:task.stimController.window];
        displays = task.stimController.displays;
        displayIndex = task.stimController.displayIndex;
        _behaviorMode = kBehaviorAlways;
        _stimType = [[NSUserDefaults standardUserDefaults] integerForKey:kRFStimTypeKey];
        barColorIndex = -1;
        barColors = [NSArray arrayWithObjects:[NSColor colorWithDeviceRed:1 green:1 blue:1 alpha:1],
                     [NSColor redColor], [NSColor orangeColor], [NSColor yellowColor], [NSColor greenColor],
                     [NSColor blueColor], [NSColor brownColor],
                     [NSColor colorWithDeviceRed:0 green:0 blue:0 alpha:1], nil];
        [self advanceBarColor];
        [self initializeStimuli];
        [self windowDidResize:nil];                                         // initial window sizing
    }
    return self;
}

- (void)initializeStimuli;
{
    NSString *key;
    VisualStimDesc stimDesc = {.type = kFixTarget, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 1};

    _shuttingDown = NO;
    [_observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    for (key in keys) {
        [self setValue:[[NSUserDefaults standardUserDefaults] objectForKey:key]
                                        forKey:[LLTextUtil stripPrefixAndDecapitalize:key prefix:@"RF"]];
    }
    flashStim = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    flashStim.outerRadiusDeg = 1000.0;
    flashStim.innerRadiusDeg = 0.0;
    flashStim.foreColor = [NSColor colorWithCalibratedWhite:1.0 alpha:1.0];
    stimDesc.renderLayer = 2;
    _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_fixSpot bindValuesToKeysWithPrefix:@"RF"];
    stimDesc.type = kBar;
    stimDesc.renderLayer = 0;
    bar = (LLBar *)[task.stimController newVisualStimulus:stimDesc];
    [bar bindValuesToKeysWithPrefix:@"RF"];
    stimDesc.type = kGabor;
    stimDesc.renderLayer = -2;
    gabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    gabor.contrast = 1.0;
    [gabor store];
    [gabor bindValuesToKeysWithPrefix:@"RF"];
    stimDesc.type = kDisplayGrid;
    stimDesc.renderLayer = -1;
    _grid = (LLDisplayGrid *)[task.stimController newVisualStimulus:stimDesc];
    [_grid bindValuesToKeysWithPrefix:@"RF"];
    stimDesc.type = kRandomDots;
    stimDesc.renderLayer = 0;
    dots = (LLRandomDots *)[task.stimController newVisualStimulus:stimDesc];
    [dots bindValuesToKeysWithPrefix:@"RF"];
    stimDesc.type = kPlaid;
    stimDesc.renderLayer = -2;
    plaid = (LLPlaid *)[task.stimController newVisualStimulus:stimDesc];
    plaid.contrast0 = plaid.contrast1 = 1.0;
    [plaid store];
    [plaid bindValuesToKeysWithPrefix:@"RF"];
    self.currentStimulus = [self stimulusForStimType:self.stimType];
}

- (BOOL)mouseDown:(NSEvent *)event;
{
    if (!mouseInside) {
        return NO;
    }
    if (!mouseButtonDown) {
        mouseButtonDown = YES;
        [self checkStimState];
        return YES;
    }
    else {
        [self checkStimState];
        return NO;
    }
}

- (BOOL)mouseDragged:(NSEvent *)event;
{
    if (!mouseInside) {
        return NO;
    }
    [self updateMouseLocation:event];
    return YES;
}

- (void)mouseEntered:(NSEvent *)event;
{
    [self updateMouseLocation:event];
    mouseInside = YES;
    [self checkStimState];
}

- (void)mouseExited:(NSEvent *)event;
{
    mouseInside = NO;
    [self checkStimState];
}

- (void)mouseMoved:(NSEvent *)event;
{
    [self updateMouseLocation:event];
}

- (BOOL)mouseUp:(NSEvent *)event;
{
    if (!mouseInside) {
        return NO;
    }
    if (mouseButtonDown) {
        mouseButtonDown = NO;
        [self checkStimState];
        return YES;                                // flag that we've handled this event
    }
    [self checkStimState];
    return NO;
}

// Respond to changes in the stimulus settings

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object 
                        change:(NSDictionary *)change context:(void *)context;
{
    RFStimulus newType;
    NSString *key;

    if (self.currentStimulus == nil) {
        return;
    }
    key = keyPath.pathExtension;
    if ([key isEqualTo:kRFDisplayModeKey]) {
        self.displayMode = [[NSUserDefaults standardUserDefaults] integerForKey:kRFDisplayModeKey];
        [self checkStimState];
    }
    else if ([key isEqualTo:kRFDoGridKey]) {
        self.doGrid = [[NSUserDefaults standardUserDefaults] boolForKey:kRFDoGridKey];
        [self checkStimState];
    }
    else if ([key isEqualTo:kRFDoMouseGateKey]) {
        self.doMouseGate = [[NSUserDefaults standardUserDefaults] boolForKey:kRFDoMouseGateKey];
        [self checkStimState];
    }
    else if ([key isEqualTo:kRFStimTypeKey]) {
        newType = [[NSUserDefaults standardUserDefaults] integerForKey:kRFStimTypeKey];
        if (newType != self.stimType) {
            [task.stimController disable:[NSArray arrayWithObject:self.currentStimulus]];
            self.stimulusOn = NO;
            self.stimType = newType;
            self.currentStimulus = [self stimulusForStimType:self.stimType];
            [self checkStimState];
        }
    }
}

- (void)releaseStimuli;
{
    self.shuttingDown = YES;
    [task.stimController disable:[NSArray arrayWithObjects:self.fixSpot, self.currentStimulus, nil]];
    self.stimulusOn = NO;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [_fixSpot unbindValues];
    _fixSpot = nil;
    [bar unbindValues];
    bar = nil;
    [gabor unbindValues];
    gabor = nil;
    [dots unbindValues];
    dots = nil;
    [plaid unbindValues];
    plaid = nil;
    [_grid unbindValues];
    _grid = nil;
}

- (void)rotate:(float)deltaDeg;
{
    switch (self.stimType) {
        case kGaborStimulus:
            [gabor rotateDirDeg:deltaDeg];
            break;
        case kBarStimulus:
            [bar rotateDirDeg:deltaDeg];
            break;
        case kDotsStimulus:
            [dots rotateDirDeg:deltaDeg];
            [dots makeMovie:5000];
            break;
        case kPlaidStimulus:
            [plaid rotateDirDeg:deltaDeg];
            break;
        case kStimTypes:
            break;
    }
}

- (void)setBehaviorMode:(RFBehavior)newMode;
{
    if (newMode != _behaviorMode) {
        _behaviorMode = newMode;
        [self checkStimState];
    }
}

- (void)setFixSpot:(BOOL)state;
{
    if (state) {
        self.fixSpot.onFrame = 0;
        self.fixSpot.offFrame = -1;
        [task.stimController atomicEnable:[NSArray arrayWithObject:self.fixSpot]];
    }
    else {
        [task.stimController disable:[NSArray arrayWithObject:self.fixSpot]];
    }
}

- (LLVisualStimulus *)stimulusForStimType:(RFStimulus)theType;
{
    LLVisualStimulus *theStimulus;

    switch (theType) {
        case kBarStimulus:
            theStimulus = bar;
            break;
        case kGaborStimulus:
            gabor.temporalModulation = kDrifting;
            gabor.temporalModulationParam = kSPhase;
            theStimulus = gabor;
            break;
        case kDotsStimulus:
            [dots makeMovie:5000];
            theStimulus = dots;
            break;
        case kPlaidStimulus:
            theStimulus = plaid;
            break;
        default:
            break;
    }
    return theStimulus;
}

- (void)updateMouseLocation:(NSEvent *)event;
{
    float pixelsPerDeg = [task.stimController.displays pixelsPerDeg:task.stimController.displayIndex];
    NSPoint mousePix = event.locationInWindow;                                 // window coordinates
    NSSize windowSize = task.stimController.window.frame.size;
    NSPoint calOffsetDeg = task.eyeCalibrator.calibrationOffsetPointDeg;
    _mouseLocationDeg.x = (mousePix.x - windowSize.width / 2.0) / pixelsPerDeg - calOffsetDeg.x;
    _mouseLocationDeg.y = (mousePix.y - windowSize.height / 2.0) / pixelsPerDeg - calOffsetDeg.y;
}

/*
 A tracking area is needed for us to get the mouseEntered, mouseExited and mouseMoved event related to
 the stimulus window. Note that other events, including mouseDown, mouseUp and mouseDragged are not supplied
 by the tracking areas, so we need to get them through the event mechanism supplied by Knot.  We update the
 tracking area whenever the window size changes
*/

- (void)windowDidResize:(NSNotification *)notification;
{
    NSTrackingArea *trackingArea;
    if (task.stimController.view.trackingAreas != nil) {
        for (trackingArea in task.stimController.view.trackingAreas) {
            [task.stimController.view removeTrackingArea:trackingArea];
    }
    NSUInteger opts = (NSTrackingMouseEnteredAndExited | NSTrackingActiveAlways
                    | NSTrackingMouseMoved | NSTrackingEnabledDuringMouseDrag);
    trackingArea = [[NSTrackingArea alloc] initWithRect:task.stimController.view.bounds options:opts owner:self userInfo:nil];
    [task.stimController.view addTrackingArea:trackingArea];
    }
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
