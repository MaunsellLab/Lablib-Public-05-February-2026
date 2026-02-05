/*
DRFStimuli.m
Stimulus generation for DotsRFMap
September 17, 2023 JHRM
 
 There can be substantial overhead to preparing the dot data that is needed for a LLRandomDot video.  To handle this,
 we prepare all the videos before the start of each trial. An NSArray of LLRandomDots is prepared for the task dots
 and, separately, for the mapping dots.  Each has a parallel NSArray of StimDesc that encapsulate a description of
 the videos, and which are used for putting events describing each video when they occur. All the NSArrays are
 prepared in makeStimLists.
 
*/

#import "DRF.h"
#import "DotsRFMap.h"
#import "DRFStimuli.h"
#import "DRFUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLVisualStimParams.h>

#define kDefaultDisplayIndex    1       // Index of stim display when more than one display
#define kMainDisplayIndex       0       // Index of main stimulus display
#define kPixelDepthBits         32      // Depth of pixels in stimulus window

#define kTargetBlue             0.0
#define kTargetGreen            1.0
#define kMidGray                0.5
#define kTargetRed              1.0

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"DotsRFMap Stimulus";

@interface DRFStimuli()

@end

@implementation DRFStimuli

BOOL                abortStimuli;
long                currentMapIndex;
DisplayParam        display;
long                durationMS;
float               fixSizePix;
LLFixTarget         *fixSpot;
NSMutableArray      *mapDotsList;
NSMutableArray      *mapStimDescList;
BOOL                photodiode;
long                stimFrame;

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
}

- (void)doFixSettings;
{
    [fixSpot runSettingsDialog];
}

- (void)fixSpotOn;
{
    fixSpot.onFrame = 0;
    fixSpot.offFrame = -1;
    [task.stimController atomicEnable:[NSArray arrayWithObject:fixSpot]];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{

    if (!self.stimActive) {
        return;
    }
    if (stimFrame == 0) {
        [self.monitor reset];
        if (!photodiode) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - self.trialStartTimeS) * 1000;
            [task.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else {
        [self.monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        if (stimuli[index] == mapDotsList[currentMapIndex]) {
            long stimState = ((NSNumber *)states[index]).longValue;
            // must handle stimOff first so the stim counter is correct when off and on are simultaneous
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOff" withData:&currentMapIndex];
                [task.dataDoc putEvent:@"stimulusOffTime"];
                [task.digitalOut outputEventName:@"stimulusOff" withData:currentMapIndex];
                self.numMapCompleted = ++currentMapIndex;
                if (currentMapIndex >= mapDotsList.count) { // end of last mapping stimulus
                    _stimActive = NO;
                    break;
                }
            }
            if (stimState & kStimOn) {
                StimDesc stimDesc;
                [mapStimDescList[currentMapIndex] getValue:&stimDesc];
                stimDesc.frameRendered = stimFrame;
                [task.dataDoc putEvent:@"stimulusOn" withData:&currentMapIndex];
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimDesc" withData:&stimDesc];
                NSArray *names = [NSArray arrayWithObjects:@"stimulusOn", @"azimuth", @"elevation", @"direction",
                                  @"speed", @"radius", nil];
                float codes[6] = {currentMapIndex, self.mappingDots.azimuthDeg, self.mappingDots.elevationDeg,
                    self.mappingDots.directionDeg, self.mappingDots.speedDPS, self.mappingDots.radiusDeg};
                [task.digitalOut outputEventNames:names withData:codes];
            }
        }
    }
    if (abortStimuli) {
        [task.stimController disable:[NSArray arrayWithObject:mapDotsList[currentMapIndex]]];
        _stimActive = NO;
    }
    stimFrame++;
}

- (instancetype)init;
{
    if (!(self = [super init])) {
        return nil;
    }
    _monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID  description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / task.stimController.frameRateHz];
    
    // Create and initialize the visual stimuli
    _stimActive = NO;
    VisualStimDesc dotStimDesc = {.type = kRandomDots, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 2};
    _mappingDots = (LLRandomDots *)[task.stimController newVisualStimulus:dotStimDesc];
    [_mappingDots bindValuesToKeysWithPrefix:@"DRF1"];
    VisualStimDesc fixStimDesc = {.type = kFixTarget, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 5};
    fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:fixStimDesc];
    [fixSpot bindValuesToKeysWithPrefix:@"DRF"];
    return self;
}

/*
makeStimuli:

Make stimulus lists for one trial. Lists are made for the task dots and the  mapping dots. For each, there is
one list of LLRandomDots and a corresponding list of StimDesc structures.

Mapping Stim List: The list is constructed so that each stimulus type appears n times before any appears (n+1).
Details of the construction, as well as monitoring how many stimuli and blocks have been completed are handled
by mapStimTable.
*/

- (void)makeStimuli:(TrialDesc)trial;
{
    mapDotsList = [[NSMutableArray alloc] init];        // much faster to create new than to remove objects
    mapStimDescList = [[NSMutableArray alloc] init];
    [task.mapStimTable makeDotsList:mapDotsList descList:mapStimDescList];
}

- (void)releaseStimuli;
{
    [fixSpot unbindValues];
    fixSpot = nil;
    [self.mappingDots unbindValues];
    _mappingDots = nil;
}

- (void)startStimSequence;
{
    if (!self.stimActive) {
        NSString *deviceName = [task.dataController nameOfDeviceForDataOfType:@"photodiode"];
        photodiode = !([deviceName isEqualToString:@"None"] || [deviceName isEqualToString:@"Synthetic"]);
        self.numMapCompleted = currentMapIndex = stimFrame = 0;
        _stimActive = YES;
        abortStimuli = NO;
        NSMutableArray *enableArray = [NSMutableArray arrayWithArray:mapDotsList];
        [task.stimController atomicEnable:enableArray photodiodeFrame:0];
    }
}

// Stop displaying all stimuli, including fix spot
- (void)stopAllStimuli;
{
    [task.stimController disable:[NSArray arrayWithObject:fixSpot]];
    if (self.stimActive) {
        abortStimuli = YES;
        while (self.stimActive) {};
    }
    [task.stimController deleteTaskStimuli];            // we must remove the mapping stimuli so they don't accrue
    [task.stimController addToStimulusList:fixSpot];    // and then reinstall the other two stimuli
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
