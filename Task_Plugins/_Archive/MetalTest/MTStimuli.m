/*
MTStimuli.m
Stimulus generation
December 26, 2004 John Maunsell
*/

#import <Lablib/LLGabor.h>
#import <Lablib/LLPlaid.h>
#import <Lablib/LLBar.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLDiodeStimulus.h>
#import <Lablib/LLRandomDots.h>
#import "MTStimuli.h"
#import "MetalTest.h"

#define kMTFixBackColorKey          @"kMTFixBackColorKey"
#define kMTFixForeColorKey          @"kMTFixForeColorKey"

#define kstimulusMonitorID @"MetalTest Stimulus"

#define kNumGaborRows 2
#define kNumGaborsPerRow 12
#define kNumGabors (kNumGaborRows * kNumGaborsPerRow)

#define kNumPlaidRows 2
#define kNumPlaidsPerRow 12
#define kNumPlaids (kNumPlaidRows * kNumPlaidsPerRow)

#define kNumBarRows 1
#define kNumBarsPerRow 12
#define kNumBars (kNumBarRows * kNumBarsPerRow)

#define kNumFixRows 1
#define kNumFixPerRow 12
#define kNumFix (kNumFixRows * kNumFixPerRow)

#define kNumDiodeRows 1
#define kNumDiodesPerRow 12
#define kNumDiodes (kNumDiodeRows * kNumDiodesPerRow)

#define kNumDotsRows 1
#define kNumDotsPerRow 12
#define kNumDots (kNumDotsRows * kNumDotsPerRow)

long frameCounter = 0;

@implementation MTStimuli
{
    LLGabor *gabors[kNumGabors];            // for testing
    LLPlaid *plaids[kNumPlaids];            // for testing
    LLBar *bars[kNumBars];                  // for testing
    LLFixTarget *fix[kNumFix];              // for testing
    LLDiodeStimulus *diodes[kNumDiodes];    // for testing
    LLRandomDots *dots[kNumDots];           // for testing
}

- (void)changeForeColor:(LLVisualStimulus *)theStim;
{
    if (!theStim.enabled) {
        return;
    }
    NSColor *theColor = theStim.foreColor;
    float redComponent = (theColor.redComponent > 0.99) ? 0.0 : theColor.redComponent + 0.001;
    float greenComponent = (theColor.greenComponent > 0.99) ? 0.0 : theColor.greenComponent + 0.002;
    float blueComponent = (theColor.blueComponent > 0.99) ? 0.0 : theColor.blueComponent + 0.003;
    [theStim directSetForeColor:[NSColor colorWithRed:redComponent green:greenComponent blue:blueComponent alpha:1.0]];
}

- (void)dealloc;
{
    [task.monitorController removeMonitorWithID:kstimulusMonitorID];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:stimuli;
{
    NSNumber *numberState;
    long theState;
    LLVisualStimulus *theStimulus;

    if (frameCounter++ >= 100) {
        [self.monitor recordEvent];
        if ((frameCounter % 100) == 0) {
            [self.monitor success];
            [self.monitor reset];
        }
    }
    for (long index = 0; index < kNumFix; index++) {
        [self changeForeColor:fix[index]];
    }
    for (long index = 0; index < kNumDots; index++) {
        [self changeForeColor:dots[index]];
    }
    for (long index = 0; index < kNumDiodes; index++) {
        [self changeForeColor:diodes[index]];
    }
    for (long index = 0; index < kNumBars; index++) {
        [self changeForeColor:bars[index]];
        if (bars[index].enabled) {
            bars[index].directionDeg = bars[index].directionDeg + 1.0;
        }
    }
    for (long index = 0; index < states.count; index++) {
        numberState = states[index];
        theState = [numberState longValue];
        theStimulus = stimuli[index];
        if (theState & kStimOff) {
            if (theStimulus.enabled) {
                NSLog(@"Wait, this stimulus is still enabled...");
            }
            theStimulus.onFrame = 60;
            theStimulus.offFrame = theStimulus.onFrame + (rand() % 60) * 9;
            if ([theStimulus.className isEqualToString:@"LLFixTarget"]) {
                ((LLFixTarget *)theStimulus).shape = rand() % kLLTargetShapes;
            }
            [[task stimController] atomicEnable:[NSArray arrayWithObject:theStimulus]];
        }
    }
}

- (instancetype)init;
{
    NSError *error;

    if ((self = [super init]) != nil) {
        if (@available(macOS 10.13, *)) {
            [[NSUserDefaults standardUserDefaults] registerDefaults:@{kMTFixForeColorKey:
                    [NSKeyedArchiver archivedDataWithRootObject:[NSColor whiteColor]
                    requiringSecureCoding:YES error:&error]}];
            [[NSUserDefaults standardUserDefaults] registerDefaults:
                    @{kMTFixBackColorKey:[NSKeyedArchiver archivedDataWithRootObject:
                    [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0]
                    requiringSecureCoding:YES error:&error]}];
        } else {
            [[NSUserDefaults standardUserDefaults] registerDefaults:
             @{kMTFixForeColorKey:[NSKeyedArchiver archivedDataWithRootObject:[NSColor whiteColor]
                                   requiringSecureCoding:YES error:&error]}];
        }

// For each of the entries in the settings dialog, set the fix spot
// to the current value and set up to receive report when the value changes.
 
        _monitor = [[LLIntervalMonitor alloc] initWithID:kstimulusMonitorID description:@"Stimulus frame intervals"];
        [task.monitorController addMonitor:_monitor];
        [_monitor setTargetIntervalMS:1000.0 / [[task stimController] frameRateHz]];
        [self makeTestStimuli];
    }
    return self;
}

- (void)makeTestStimuli;
{
    long index, row, col;
    float spacing = 4.0;
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    NSMutableArray *stimArray = [[NSMutableArray alloc] init];

    // Gabors
    for (row = index = 0; row < kNumGaborRows; row++) {
        for (col = 0; col < kNumGaborsPerRow; col++, index++) {
            gabors[index] = (LLGabor *)[[task stimController] newVisualStimulus:stimDesc];
            gabors[index].azimuthDeg = -5.0 * spacing + spacing * col;
            gabors[index].elevationDeg = -3.0 * spacing + spacing * row;
            gabors[index].onFrame = 0;
            gabors[index].offFrame = 60 * (rand() % kNumGabors) + (rand() % 60);
            gabors[index].directionDeg = rand() % 360;
            gabors[index].spatialPhaseDeg = rand() % 360;
            gabors[index].temporalPhaseDeg = rand() % 360;
            gabors[index].spatialFreqCPD = (rand() % 50) / 10.0;
            gabors[index].temporalFreqHz = 0.1 * 0.1 * (rand() % 100);
            gabors[index].sigmaDeg = 1.0;
            gabors[index].radiusDeg = 2.0;
            gabors[index].spatialModulation = rand() % 3;
            gabors[index].temporalModulation = (rand() % 2) ? kCounterPhase : kDrifting;
            [gabors[index] store];
            [stimArray addObject:gabors[index]];
        }
    }

    // Plaids
    stimDesc.type = kPlaid;
    for (row = index = 0; row < kNumPlaidRows; row++) {
        for (col = 0; col < kNumPlaidsPerRow; col++, index++) {
            plaids[index] = (LLPlaid *)[[task stimController] newVisualStimulus:stimDesc];
            plaids[index].azimuthDeg = -5.0 * spacing + spacing * col;
            plaids[index].elevationDeg = 2.0 * spacing + spacing * row;
            plaids[index].onFrame = 0;
            plaids[index].offFrame = 60 * (rand() % kNumPlaids) + (rand() % 60);
            plaids[index].directionDeg0 = rand() % 360;
            plaids[index].directionDeg1 = rand() % 360;
            plaids[index].spatialPhaseDeg0 = rand() % 360;
            plaids[index].spatialPhaseDeg1 = rand() % 360;
            plaids[index].temporalPhaseDeg0 = rand() % 360;
            plaids[index].temporalPhaseDeg1 = rand() % 360;
            plaids[index].spatialFreqCPD0 = (rand() % 50) / 10.0;
            plaids[index].spatialFreqCPD1 = (rand() % 50) / 10.0;
            plaids[index].temporalFreqHz0 = 0.1 * 0.1 * (rand() % 100);
            plaids[index].temporalFreqHz1 = 0.1 * 0.1 * (rand() % 100);
            plaids[index].spatialModulation0 = plaids[index].spatialModulation1 = rand() % 3;
            plaids[index].temporalModulation0 = plaids[index].temporalModulation1 = (rand() % 2) ? kCounterPhase : kDrifting;
            [plaids[index] store];
           [stimArray addObject:plaids[index]];
        }
    }

    // Bars
    stimDesc.type = kBar;
    for (row = index = 0; row < kNumFixRows; row++) {
        for (col = 0; col < kNumFixPerRow; col++, index++) {
            bars[index] = (LLBar *)[[task stimController] newVisualStimulus:stimDesc];
            bars[index].azimuthDeg = -5.0 * spacing + spacing * col;
            bars[index].elevationDeg = -1.0 * spacing + spacing * row;
            bars[index].onFrame = 0;
            bars[index].offFrame = 60 * (rand() % kNumPlaids) + (rand() % 60);
            bars[index].foreColor = [NSColor colorWithRed:(rand() % 100)/100.0 green:(rand() % 100)/100.0
                                                       blue:(rand() % 100)/100.0 alpha:1.0];
            [stimArray addObject:bars[index]];
        }
    }

    // Dots
    stimDesc.type = kRandomDots;
    for (row = index = 0; row < kNumDotsRows; row++) {
        for (col = 0; col < kNumDotsPerRow; col++, index++) {
            dots[index] = (LLRandomDots *)[[task stimController] newVisualStimulus:stimDesc];
            [dots[index] setAzimuthDeg:-5.0 * spacing + spacing * col elevationDeg:0.0 * spacing + spacing * row];
            dots[index].onFrame = 0;
            dots[index].offFrame = (rand() % 60) * 10;
            dots[index].foreColor = [NSColor colorWithRed:(rand() % 100)/100.0 green:(rand() % 100)/100.0
                                                     blue:(rand() % 100)/100.0 alpha:1.0];
            dots[index].coherence = 0.75;
            dots[index].dotDiameterDeg = 0.05 + (rand() % 50) / 1000.0;
            dots[index].directionDeg = rand() % 360;
            dots[index].radiusDeg = 1.5;
            dots[index].density = 15.0;
            dots[index].speedDPS = 1.0;
            dots[index].lifeFrames = 30;
            [dots[index] makeMovie:10000];
            [stimArray addObject:dots[index]];
        }
    }

    // Fix Targets
    stimDesc.type = kFixTarget;
    for (row = index = 0; row < kNumFixRows; row++) {
        for (col = 0; col < kNumFixPerRow; col++, index++) {
            fix[index] = (LLFixTarget *)[[task stimController] newVisualStimulus:stimDesc];
            fix[index].azimuthDeg = -5.0 * spacing + spacing * col;
            fix[index].elevationDeg = 1.0 * spacing + spacing * row;
            fix[index].onFrame = 0;
            fix[index].offFrame = 60 * (rand() % kNumPlaids) + (rand() % 60);
            fix[index].foreColor = [NSColor colorWithRed:(rand() % 100)/100.0 green:(rand() % 100)/100.0
                                                     blue:(rand() % 100)/100.0 alpha:1.0];
            fix[index].shape = rand() % kLLTargetShapes;
            [stimArray addObject:fix[index]];
        }
    }

    // Diodes
    stimDesc.type = kDiodeStimulus;
    for (row = index = 0; row < kNumDiodeRows; row++) {
        for (col = 0; col < kNumDiodesPerRow; col++, index++) {
            diodes[index] = (LLDiodeStimulus *)[[task stimController] newVisualStimulus:stimDesc];
            diodes[index].azimuthDeg = -5.0 * spacing + spacing * col;
            diodes[index].elevationDeg = -1.0 * spacing + spacing * row;
            diodes[index].onFrame = 0;
            diodes[index].offFrame = 60 * (rand() % kNumPlaids) + (rand() % 60);
            diodes[index].foreColor = [NSColor colorWithRed:(rand() % 100)/100.0 green:(rand() % 100)/100.0
                                                     blue:(rand() % 100)/100.0 alpha:1.0];
            [stimArray addObject:diodes[index]];
        }
    }
    [[task stimController] atomicEnable:stimArray];
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
