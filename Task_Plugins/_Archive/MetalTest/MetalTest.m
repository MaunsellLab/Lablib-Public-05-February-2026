//
//  MetalTest.m
//  MetalTest
//
//  Copyright 2004-2024 All rights reserved.
//

#import "MetalTest.h"

NSString *MTAcquireMSKey = @"MTAcquireMS";
NSString *MTDoMetalTestKey = @"MTDoMetalTest";
NSString *MTMetalTestJitterPCKey = @"MTMetalTestJitterPC";
NSString *MTMetalTestMSKey = @"MTMetalTestMS";
NSString *MTFixForeColorKey = @"MTFixForeColor";
NSString *MTFixBackColorKey = @"MTFixBackColor";
NSString *MTFixWindowWidthDegKey = @"MTFixWindowWidthDeg";
NSString *MTIntertrialMSKey = @"MTIntertrialMS";
NSString *MTRewardMSKey = @"MTRewardMS";
NSString *MTTaskModeKey = @"MTTaskMode";

MetalTest    *task = nil;

@implementation MetalTest

@synthesize name = _name;
@synthesize prefix = _prefix;
@synthesize stimuli = _stimuli;

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    [super activate];
    self.stimuli = [[MTStimuli alloc] init];

// Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"MTControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MetalTest: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
}

- (void)deactivate:(id)sender;
{
    [self.controlPanel.window close];
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    self.controlPanel = nil;
}

- (instancetype)init;
{
    if ((self = [super init])) {
        _name = @"MetalTest";
        _prefix = @"MT";
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimController, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    NSArray *theArray;

    task = self;
    
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];
    self.taskStatus.mode = kTaskIdle;
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

// Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"MetalTest" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

// Set up control panel and observer for control panel

    task.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"MTControlPanel";
    [self.controlPanel.window setFrameUsingName:@"MTControlPanel"];
    self.controlPanel.window.title = NSLocalizedString(@"MetalTest", @"MetalTest");
}

@end
