/*
FTStimuli.m
Stimulus generation
December 26, 2004 John Maunsell
*/

#import "FTStimuli.h"
#import "Fixate.h"

#define kstimulusMonitorID  @"Fixate Stimulus"
#define kFTFixBackColorKey  @"FTFixBackColor"
#define kFTFixForeColorKey  @"FTFixForeColor"

@implementation FTStimuli

- (void)dealloc;
{
    [task.monitorController removeMonitorWithID:kstimulusMonitorID];
}

- (void)drawFixSpot;
{
    [self.monitor reset];
    _fixOn = YES;
    _fixSpot.onFrame = 0;
    _fixSpot.offFrame = LONG_MAX;
    [[task stimController] atomicEnable:[NSArray arrayWithObject:_fixSpot]];
}

- (void)erase;
{
    [task.stimController disable:[NSArray arrayWithObject:_fixSpot]];
    self.fixOn = NO;
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:stimuli;
{
    if (_fixOn) {
        [self.monitor recordEvent];
    }
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        NSError *error;
         [task.defaults registerDefaults:@{kFTFixForeColorKey : [NSKeyedArchiver archivedDataWithRootObject:
                [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:1.0]
                 requiringSecureCoding:YES error:&error]}];
         [task.defaults registerDefaults:@{kFTFixBackColorKey : [NSKeyedArchiver archivedDataWithRootObject:
                [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0]
                 requiringSecureCoding:YES error:&error]}];
        // For each of the entries in the settings dialog, set the fix spot
        // to the current value and set up to receive report when the value changes.
        frameCounter = 0;
        _fixOn = NO;
        VisualStimDesc stimDesc = {.type = kFixTarget, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 10};
        _fixSpot = (LLFixTarget *)[[task stimController] newVisualStimulus:stimDesc];
        [task.defaults registerDefaults:@{kFTFixForeColorKey:
            [NSKeyedArchiver archivedDataWithRootObject:[NSColor whiteColor] requiringSecureCoding:YES error:&error]}];
        [task.defaults registerDefaults:@{kFTFixBackColorKey:[NSKeyedArchiver archivedDataWithRootObject:
            [NSColor colorWithCalibratedRed:0.5 green:1.0 blue:0.5 alpha:1.0] requiringSecureCoding:YES error:&error]}];
        [_fixSpot bindValuesToKeysWithPrefix:@"FT"];
        _monitor = [[LLIntervalMonitor alloc] initWithID:kstimulusMonitorID description:@"Stimulus frame intervals"];
        [task.monitorController addMonitor:_monitor];
        [_monitor setTargetIntervalMS:1000.0 / [[task stimController] frameRateHz]];
    }
    return self;
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
