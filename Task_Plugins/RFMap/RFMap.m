//
// RFMap.m
// RFMap
//
// Copyright 2004-2026 All rights reserved.
//

#import "RF.h"
#import "RFMap.h"
#import <Lablib/LLEyeXYController.h>
#import "RFSummaryController.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLMultiplierTransformer.h>
#import <Lablib/LLNumberMatchTransformer.h>

#define kRFBackgroundGrayKey    @"RFBackgroundGray"
#define kPositionUpdateS        0.25

BOOL                    resetFlag = NO;
RFMapStimuli            *stimuli = nil;

EventDataDef stimCenterStructDef[] = {
    {"float",    "azimuthDeg", 1, offsetof(StimCenter, azimuthDeg)},
    {"float",    "elevationDeg", 1, offsetof(StimCenter, elevationDeg)},
    {nil}};

EventDefinition RFEvents[] = {
    {"stimCenter",      sizeof(StimCenter), {"struct", "stimCenter", 1, 0, sizeof(StimCenter), stimCenterStructDef}},
    {"stimulusType",    sizeof(long),       {"long"}},
    {"taskMode",        sizeof(long),       {"long"}},
    {"reset",           sizeof(long),       {"long"}},
};

LLTaskPlugIn    *task = nil;

@interface RFMap()

@property (strong) NSArray *observerKeyArray;
@property float originalFixOffsetDeg;                   // holds incoming fix offset

@end

@implementation RFMap
{
    LLEyeXYController   *eyeXYController;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    [super activate];
    stimuli = [[RFMapStimuli alloc] init];
    [self setStimBackground];

    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"RFMapControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"RFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [task.self.dataDoc addObserver:eyeXYController];

    summaryController = [[RFSummaryController alloc] initWithTask:self];
    [task.self.dataDoc addObserver:summaryController];

    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [task.self.dataDoc defineEvents:RFEvents count:(sizeof(RFEvents) / sizeof(EventDefinition))];

    // Respond to notifications
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [task.self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
    
    // Most users want the fixation spot stable during RFMap. We set offset to zero here and restore it when we exit
    self.originalFixOffsetDeg = task.eyeCalibrator.calibrationOffsetDeg;
    task.eyeCalibrator.calibrationOffsetDeg = 0.0;

// Set up a timer to display azimuth and elevation

    displayTimer = [[NSTimer alloc] initWithFireDate:[NSDate date] interval:kPositionUpdateS target:self 
            selector:@selector(displayPosition:) userInfo:nil repeats:YES];
    [[NSRunLoop currentRunLoop] addTimer:displayTimer forMode:NSDefaultRunLoopMode];
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
}

- (void)deactivate:(id)sender;
{
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];

    // Stop data collection
    [self.dataController disableDevices];
    [self.collectorTimer invalidate];
    [displayTimer invalidate];

    // Stop the state system, which will stop the stimulus
    [self.stateSystem stop];
    while (self.stateSystem.running) {};

    // Shut down the stimuli before cleearing event definitions
    [stimuli releaseStimuli];
    stimuli = nil;

    // Clear event definitions
    [task.self.dataDoc removeObserver:self.stateSystem];
    [task.self.dataDoc removeObserver:eyeXYController];
    [task.self.dataDoc removeObserver:summaryController];
    [task.self.dataDoc clearEventDefinitions];

    // Release all the display windows
    [eyeXYController deactivate];                                // requires a special method
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel displayText:@""];                                // need to collapse control panel
    [self.controlPanel.window saveFrameUsingName:@"RFMapControlPanel"];
    [self.controlPanel.window close];                                // for autosave frames to be correct

    // Restore the eye calibration to its original value
    task.eyeCalibrator.calibrationOffsetDeg = self.originalFixOffsetDeg;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it

    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    [self.controlPanel.window saveFrameUsingName:@"RFControlPanel"];
    self.controlPanel = nil;
    self.observerKeys = nil;
}

- (void)displayPosition:(NSTimer*)theTimer;
{
    NSString *displayString;
    NSPoint stimCenterDeg = self.stimuli.mouseLocationDeg;

    switch ([[NSUserDefaults standardUserDefaults] boolForKey:kRFDisplayUnitsKey]) {
    case kAzimuthElevation:
        default:
        displayString = [NSString stringWithFormat:@"Azimuth: %5.1f\nElevation: %5.1f",
                            stimCenterDeg.x, stimCenterDeg.y];
        break;
    case kEccentricityAngle:
        displayString = [NSString stringWithFormat:@"Eccentricy: %5.1f\nAngle: %5ld",
                sqrt(stimCenterDeg.x * stimCenterDeg.x + stimCenterDeg.y * stimCenterDeg.y), 
                (long)(atan2(stimCenterDeg.y, stimCenterDeg.x) * kDegPerRadian) % 180];
        break;
    }
    [self.controlPanel displayText:displayString];
}

- (IBAction)doFixSettings:(id)sender;
{
    [stimuli.fixSpot runSettingsDialog];
}

- (IBAction)doGridSettings:(id)sender;
{
    [stimuli.grid runSettingsDialog];
}

- (IBAction)doReset:(id)sender;
{
}

- (IBAction)doSettings:(id)sender;
{
    [stimuli releaseStimuli];
    [self.settingsController selectSettings];
    [stimuli initializeStimuli];
    self.controlPanel.window.title = [NSString stringWithFormat:@"RFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

// Run the settings dialog for the current stimulus

- (IBAction)doStimSettings:(id)sender;
{
    [stimuli doStimSettings];
}

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
    long stimType;
    BOOL handled = NO;

    switch (theEvent.type) {
        case NSEventTypeKeyDown:
            switch (theEvent.keyCode) {
                case kKeyPad7KeyCode:                       // make stimulus smaller
                    [stimuli changeSize:1.0 / [task.defaults floatForKey:kRFSizeFactorKey]];
                    handled = YES;
                    break;
                case kKeyPad9KeyCode:                       // make stimulus larger
                    [stimuli changeSize:[task.defaults floatForKey:kRFSizeFactorKey]];
                    handled = YES;
                    break;
                case kKeyPad1KeyCode:                       // make stimulus narrow
                    [stimuli changeWidth:1.0 / [task.defaults floatForKey:kRFWidthFactorKey]];
                    handled = YES;
                    break;
                case kKeyPad3KeyCode:                       // make stimulus wider
                    [stimuli changeWidth:[task.defaults floatForKey:kRFWidthFactorKey]];
                    handled = YES;
                    break;
                case kKeyPad6KeyCode:                       // rotate CW
                    [stimuli rotate:-[task.defaults floatForKey:kRFOrientationStepDegKey]];
                    handled = YES;
                    break;
                case kKeyPad4KeyCode:                       // rotate CCW
                    [stimuli rotate:[task.defaults floatForKey:kRFOrientationStepDegKey]];
                    handled = YES;
                    break;
                case kKeyPadSlashKeyCode:                   // toggle between bar and Gabor
                    stimType = [task.defaults integerForKey:kRFStimTypeKey];
                    if (stimType == kBarStimulus) {
                        [task.defaults setInteger:kGaborStimulus forKey:kRFStimTypeKey];
                    }
                    else if (stimType == kGaborStimulus) {
                        [task.defaults setInteger:kBarStimulus forKey:kRFStimTypeKey];
                    }
                    handled = YES;
                    break;
                case kKeyPadClearKeyCode:
                    [self.stimuli flashScreen:YES];
                    handled = YES;
                    break;
                case kKeyPad5KeyCode:
                    [self.stimuli advanceBarColor];
                    handled = YES;
                    break;
                case kKeyPad0KeyCode:
                case kKeyPad2KeyCode:
                case kKeyPad8KeyCode:
                case kKeyPadEqualsKeyCode:                   // flash the screen until keyup
                case kKeyPadPeriodKeyCode:
                case kKeyPadStarKeyCode:
                case kKeyPadPlusKeyCode:
                case kKeyPadEnterKeyCode:
                case kKeyPadMinusKeyCode:
                    handled = YES;
                    break;
            }
            break;
        case NSEventTypeKeyUp:
            if (theEvent.keyCode == kKeyPadClearKeyCode) {
                [self.stimuli flashScreen:NO];
                handled = YES;
            }
            break;
        case NSEventTypeLeftMouseDown:
            handled = [stimuli mouseDown:theEvent];
            break;
        case NSEventTypeLeftMouseUp:
            handled = [stimuli mouseUp:theEvent];
            break;
        case NSEventTypeLeftMouseDragged:
            handled = [stimuli mouseDragged:theEvent];
            break;
        case NSEventTypeFlagsChanged:
        case NSEventTypeAppKitDefined:
        case NSEventTypeSystemDefined:
        case NSEventTypeApplicationDefined:
        case NSEventTypePeriodic:
        case NSEventTypeCursorUpdate:
        case NSEventTypeScrollWheel:
        case NSEventTypeTabletPoint:
        case NSEventTypeTabletProximity:
        case NSEventTypeOtherMouseDown:
        case NSEventTypeOtherMouseUp:
        case NSEventTypeOtherMouseDragged:
        case NSEventTypeGesture:
        case NSEventTypeMagnify:
        case NSEventTypeSwipe:
        case NSEventTypeRotate:
        case NSEventTypeBeginGesture:
        case NSEventTypeEndGesture:
        case NSEventTypeSmartMagnify:
        case NSEventTypeQuickLook:
        case NSEventTypePressure:
        case NSEventTypeDirectTouch:
        case NSEventTypeChangeMode:
        case NSEventTypeRightMouseDown:
        case NSEventTypeRightMouseUp:
        case NSEventTypeMouseMoved:
        case NSEventTypeRightMouseDragged:
        case NSEventTypeMouseEntered:
        case NSEventTypeMouseExited:
        default:
            break;
    }
    return handled;
}

- (BOOL)handlesEvents;
{
    return YES;                                        // declare that we want OS events
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"RF"])) {
        LLNumberMatchTransformer *transformer = [[LLNumberMatchTransformer alloc] init];
        [transformer addNumber:[NSNumber numberWithInt:kGaborStimulus]];
        [NSValueTransformer setValueTransformer:transformer forName:@"LLNumberMatchTransformer"];
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  After those are initialized the
// following method will be called.  We therefore defer most of our initialization here
- (void)initializationDidFinish;
{
    LLMultiplierTransformer *transformer;
    NSArray *theArray;
    
    task = self;

    // Set up the task mode object.  We need to do this before loading the nib,
    // because some items in the nib are bound to the task mode. We also need
    // to set the mode, because the value in defaults will be the last entry made
    // which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];

    // Set up the value transformers that are needed for some of the key bindings
    transformer = [[LLMultiplierTransformer alloc] init];
    transformer.multiplier = 100;
    [NSValueTransformer setValueTransformer:transformer forName:@"PercentTransformer"];

    // Load the items in the nib
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"RFMap" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[RFStateSystem alloc] init];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

    // Set up control panel and observer for control panel
    self.observerKeyArray = @[kRFBackgroundGrayKey];
    task.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    task.controlPanel.windowFrameAutosaveName = @"RFControlPanel";
    [self.controlPanel.window setFrameUsingName:@"RFControlPanel"];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    NSString *key = keyPath.pathExtension;
    if ([key isEqualTo:kRFBackgroundGrayKey]) {
        [self setStimBackground];
    }
}

// Post a notification of the stimulus position.  The position is sent as an NSPoint in an NSValue.  It is intended
// as a mechanism to send the current azimuth/elevation to observers.  We used to use it for relaying mapped
// receptive fields to other task plugins.  It is activated thhrough RFMap's Action menu.

- (IBAction)postPosition:(id)sender;
{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"RFMapStimulusPositionDeg"
        object:[NSValue valueWithPoint:self.stimuli.mouseLocationDeg]];
}

- (void)setStimBackground;
{
    float idleGray = [[NSUserDefaults standardUserDefaults] floatForKey:kRFBackgroundGrayKey];
    self.stimController.view.clearColor = MTLClearColorMake(idleGray, idleGray, idleGray, 1.0);
}

// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        if (self.taskStatus.dataFileOpen) {
            [self.controlPanel displayFileName:task.self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

- (RFMapStimuli *)stimuli;
{
    return stimuli;
}

@end
