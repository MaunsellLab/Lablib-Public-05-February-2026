/*
ABStimuli.m
Stimulus generation for Blink
August 19, 2024 JHRM
*/

#import "AB.h"
#import "Blink.h"
#import "ABStimuli.h"
#import "ABUtilities.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLText.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLVisualStimParams.h>

#define kNumRecent              3
#define kStimulusMonitorID      @"Blink Stimulus"
#define kRandomTaskStim         (rand() % kNumStimTypes)
#define kRandomVisTaskStim      (kNullStim + (rand() % (kNumStimTypes - 1)))
#define kMaxTrialsInFlight      3

// used in randUnitInterval()
#define kIA         16807
#define kIM         2147483647
#define kAM         (1.0 / kIM)
#define kIQ         127773
#define kIR         2836
#define kNTAB       32
#define kNDIV       (1 + (kIM - 1) / kNTAB)
#define kEPS        1.2e-7
#define kRNMX       (1.0 - kEPS)

long            currentRFIndex;
long            currentTaskIndex;
TrialDesc       nextTrialDesc;

@interface ABStimuli()
{
    long argRand;
    dispatch_queue_t backgroundQueue;
    long recentIndices[kNumRecent];
    LLText *rightTargetStim;
    LLText *leftTargetStim;
}

@property (nonatomic, assign) BOOL abortStimuli;
@property (retain, nonatomic) NSArray<LLText *> *charStim;
@property (nonatomic, assign) long stimFrame;
@property (retain, nonatomic) NSMutableArray *stimSequences;
@property (assign, nonatomic) TrialDesc trial;
@property (retain, nonatomic) NSMutableArray *trialDescs;
@end

@implementation ABStimuli

- (void) dealloc;
{
    [abTask.monitorController removeMonitorWithID:kStimulusMonitorID];
}

#define kHitRate    0.95
#define kFA         ((rand() % 1000) / 1000.0 < kFARate)
#define kFARate     0.05
#define kRightReactS  0.20
#define kLeftReactS  0.30
#define reactTimeS(baseS) (0.75 * baseS + 0.25 * baseS * (rand() % 1000) / 1000.0)

- (void)doFreeRun:(TargetType)targetType;
{
    if (![[NSUserDefaults standardUserDefaults] boolForKey:kABDoFreeRunKey]) {
        return;
    }
    float hitRate;
    float falseValue = (rand() % 1000) / 1000.0;
    if (falseValue < kFARate) {                                  // some fraction of trials are set to false alarms
        if (targetType == kRightTarget) {
            self.rightArrowResponseS = self.rightRespTargetOnS - kRightReactS;
        }
        else if (targetType == kLeftTarget) {
            self.leftArrowResponseS = self.leftRespTargetOnS - kLeftReactS;
        }
    }
    // otherwise set up a hit trial
    else {
        if (targetType == kRightTarget) {
            if (abTask.trial.type != kRightDelayTrial) {
                hitRate = kHitRate;
            }
            else {
                hitRate = MIN(kHitRate, kFA + (kHitRate - kFARate) * 0.2 * labs(5 - abTask.trial.delayStim));
            }
            BOOL hit = (rand() % 1000) / 1000.0 < hitRate;
            double reactS = (hit) ? self.rightRespTargetOnS + reactTimeS(kRightReactS) : -1.0;
            self.rightArrowResponseS = reactS;
        }
        else {
            if (abTask.trial.type != kLeftDelayTrial) {
                hitRate = kHitRate;
            }
            else {
                hitRate = MIN(kHitRate, kFA + (kHitRate - kFARate) * 0.2 * labs(5 - abTask.trial.delayStim));
            }
            BOOL hit = (rand() % 1000) / 1000.0 < hitRate;
            self.leftArrowResponseS = (hit) ? self.leftRespTargetOnS + reactTimeS(kLeftReactS) : -1;
        }
    }
}

- (void)dumpTrial:(TrialDesc)trialDesc stimSequence:(NSArray<LLText *> *)stimArray;
{
    long index = 0;
    
    for (LLText *stim in stimArray) {
        NSLog(@"Stimulus %ld character %@", index, stim.text);
        index++;
    }
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    if (!self.stimulating) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
        if ([abTask.dataController syntheticPhotodiode]) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - self.trialStartTimeS) * 1000;
            [abTask.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else if (self.stimulating) {
        [self.monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        long stimState = ((NSNumber *)states[index]).longValue;
        if (stimState & kStimOn) {
            if ([((LLVisualStimulus *)stimuli[index]).stimName isEqualToString:@"valid"]) {
                self.validTime = YES;
            }
            if (stimuli[index] == rightTargetStim) {
                self.rightRespTargetOnS = [LLSystemUtil getTimeS];
                [self doFreeRun:kRightTarget];
                [abTask.dataDoc putEvent:@"rightRespStimOn" withData:&_stimFrame];
            }
            if (stimuli[index] == leftTargetStim) {
                self.leftRespTargetOnS = [LLSystemUtil getTimeS];
                [self doFreeRun:kLeftTarget];
                [abTask.dataDoc putEvent:@"leftRespStimOn" withData:&_stimFrame];
            }
            if (stimuli[index] == [self.charStim lastObject]) {
                self.trialDone = YES;
                [self loadTrial];                                   // launch next trial's stim sequence
                [abTask.stimController atomicEnable:self.charStim photodiodeFrame:0];
//                NSLog(@"frameRendered Last stim in sequence on frame %ld next should start on %ld", self.stimFrame,
//                      self.stimFrame + 12);
            }
        }
    }
    if (self.abortStimuli) {
        [abTask.stimController disable:self.charStim];
        self.stimulating = self.validTime = NO;
        [self loadTrial];
    }
    self.stimFrame++;
}

- (instancetype)init;
{
    if (!(self = [super init])) {
        return nil;
    }
    argRand = -1 * abs(rand());
    _monitor = [[LLIntervalMonitor alloc] initWithID:kStimulusMonitorID  description:@"Stimulus frame intervals"];
    [abTask.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / abTask.stimController.frameRateHz];
    _stimSequences = [[NSMutableArray alloc] init];
    _trialDescs = [[NSMutableArray alloc] init];
    _stimulating = _validTime = NO;
    _rightRespTargetChar = 'N';
    _leftRespTargetChar = 'Z';

    backgroundQueue = dispatch_queue_create("org.lablib.blink", NULL);
    for (long c = 0; c < kNumRecent; c++) {
        recentIndices[c] = -1;
    }
    return self;
}

// While the task is running, loadTrial is called when the current trial turns its last stimulus on. The newly
// loaded trial is run immediately, and the endTrial state is called.  Once endTrial complete its housekeeping,
// it dispatches a call to makeTrial to replace the trial that was used.

- (void)loadTrial;
{
    NSAssert(self.stimSequences.count > 0, @"ABStimuli:loadTrial: no stimSequences available");
    self.charStim = [self.stimSequences objectAtIndex:0];
    [self.stimSequences removeObjectAtIndex:0];
    [[self.trialDescs objectAtIndex:0] getValue:&nextTrialDesc];
    [self.trialDescs removeObjectAtIndex:0];
    NSLog(@"loadTrial: loaded a trial with type %hd delayIndex %ld", nextTrialDesc.type, nextTrialDesc.delayIndex);
    rightTargetStim = (nextTrialDesc.rightRespIndex > 0) ? self.charStim[nextTrialDesc.rightRespIndex] : nil;
    leftTargetStim = (nextTrialDesc.leftRespIndex > 0) ? self.charStim[nextTrialDesc.leftRespIndex] : nil;
    self.validTime = NO;
}

- (void)makeTrial;
{
    float targetOnsetS;
    TrialDesc trialDesc;

    if (self.stimSequences.count >= kMaxTrialsInFlight) {
        return;
    }
    long stimDistribution = [abTask.defaults integerForKey:kABStimDurFramesKey];
    float minPreStimS = [abTask.defaults floatForKey:kABMinPreStimSKey];
    float maxPreStimS = [abTask.defaults floatForKey:kABMaxPreStimSKey];
    float stimTauS = [abTask.defaults floatForKey:kABTargetTauSKey];
    if (stimDistribution == kUniform || stimTauS > 2 * (maxPreStimS - minPreStimS)) {
        targetOnsetS = (rand() % 1000) / 1000.0 * (maxPreStimS - minPreStimS);
    }
    else {
        float lambdaS = 1.0 / [abTask.defaults floatForKey:kABTargetTauSKey];
        do {
            float u = [self randUnitInterval:&argRand]; // random value in range [0-1]
            targetOnsetS = -log(1.0 - u) / lambdaS;
        } while (targetOnsetS > (maxPreStimS - minPreStimS));
    }
    targetOnsetS += minPreStimS;
    float frameDurS = 1.0 / abTask.stimController.frameRateHz;
    float stimDurFrames = [abTask.defaults floatForKey:kABStimDurFramesKey];
    float interstimDurFrames = [abTask.defaults floatForKey:kABInterstimDurFramesKey];
    float stimPeriodS = (stimDurFrames + interstimDurFrames) * frameDurS;
    long targetIndex = roundf(targetOnsetS / stimPeriodS);
    
    // Trials that have been completed are logged in abTask.pBS->repsDone. However, there are pending trials
    // that makeTrial has loaded into stimSequences, and there can also be a trial that has been loaded using
    // loadTrial. We need to take these into account to avoid replications. To do that, we keep a local version of
    // repsDone that tracks all completed and pending trials.
    long localRepsDone[kNumTrialTypes][kMaxDelays];
    for (long tIndex = 0; tIndex < kNumTrialTypes; tIndex++) {              // get completed trials from repsDone
        for (long dIndex = 0; dIndex < abTask.pBS->numDelays; dIndex++) {
            localRepsDone[tIndex][dIndex] = abTask.pBS->repsDone[tIndex][dIndex];
        }
    }
    for (long pending = 0; pending < self.trialDescs.count; pending++) {    // get pending trials in stimSequences
        TrialDesc tDesc;
        [[self.trialDescs objectAtIndex:pending] getValue:&tDesc];
        localRepsDone[tDesc.type][tDesc.delayIndex]++;
    }
    if (nextTrialDesc.type >= 0 && nextTrialDesc.delayIndex >= 0) {
        localRepsDone[nextTrialDesc.type][nextTrialDesc.delayIndex]++;
    }
    // Scan through localRepsDone to find those with the fewest blocks completed
    long minBlocks = LONG_MAX;
    for (long tIndex = 0; tIndex < kNumTrialTypes; tIndex++) {              // get the smallest number of blocks done
        for (long dIndex = 0; dIndex < abTask.pBS->numDelays; dIndex++) {
            if (localRepsDone[tIndex][dIndex] >= 0) {
                minBlocks = MIN(minBlocks, localRepsDone[tIndex][dIndex] / repMultiplier(tIndex));
            }
        }
    }
    long numMinBlocks = 0;
    for (long tIndex = 0; tIndex < kNumTrialTypes; tIndex++) {              // count the number of smallest number
        for (long dIndex = 0; dIndex < abTask.pBS->numDelays; dIndex++) {
            if (localRepsDone[tIndex][dIndex] < 0) {
                continue;
            }
            if ((localRepsDone[tIndex][dIndex] / repMultiplier(tIndex)) == minBlocks) {
                numMinBlocks++;
            }
        }
    }
    long typeIndex = -1;                                                    // pick one with smallest number
    long delayIndex = -1;
    BOOL trialFound = NO;
    long targetCount = rand() % numMinBlocks + 1;
    for (long tIndex = 0; tIndex < kNumTrialTypes&& !trialFound; tIndex++) {
        for (long dIndex = 0; dIndex < abTask.pBS->numDelays && !trialFound; dIndex++) {
            if (localRepsDone[tIndex][dIndex] < 0) {
                continue;
            }
            if ((localRepsDone[tIndex][dIndex] / repMultiplier(tIndex)) == minBlocks) {
                targetCount -= (minBlocks + 1) * repMultiplier(tIndex) - localRepsDone[tIndex][dIndex];
                if (targetCount <= 0) {
                    typeIndex = tIndex;
                    delayIndex = dIndex;
                    trialFound = YES;
                }
            }
        }
    }
    NSAssert(trialFound, @"ABStimuli:loadTrial: no workable trial indices found");
    trialDesc.type = typeIndex;
    trialDesc.delayIndex = delayIndex;
    trialDesc.delayStim = abTask.pBS->delayStim[delayIndex];

    // one extra stimulus for the launch of the next trial sequence, which is done when the final stimulus turns on
    trialDesc.numStim = targetIndex + ceil([abTask.defaults integerForKey:kABReactMSKey] / 1000.0 / stimPeriodS) + 1;
    if (trialDesc.type == kRightTrial || trialDesc.type == kLeftTrial) {
        trialDesc.rightRespIndex = (trialDesc.type == kRightTrial) ? targetIndex : -1;
        trialDesc.leftRespIndex = (trialDesc.type == kRightTrial) ? -1 : targetIndex;

    }
    else if (trialDesc.type == kRightDelayTrial || trialDesc.type == kLeftDelayTrial) {
        trialDesc.rightRespIndex = (trialDesc.type == kRightDelayTrial) ? targetIndex + trialDesc.delayStim : targetIndex;
        trialDesc.leftRespIndex = (trialDesc.type == kRightDelayTrial) ? targetIndex : targetIndex + trialDesc.delayStim;
        trialDesc.numStim += trialDesc.delayStim;
    }
    long validIndex = ceil(minPreStimS / stimPeriodS);
    NSMutableArray<LLText *> *stimArray = [[NSMutableArray alloc] init];
    for (long stim = 0; stim < trialDesc.numStim; stim++) {
        [self newStimAtIndex:stim inArray:stimArray type:kNonTarget];
//        if (stim == validIndex) {                                   // Mark the first valid stimulus in the sequence
//            stimArray[stim].stimName = @"valid";
//        }
    }
    if (trialDesc.rightRespIndex >= 0) {
        [self newStimAtIndex:trialDesc.rightRespIndex inArray:stimArray type:kRightTarget];
    }
    if (trialDesc.leftRespIndex >= 0) {
        [self newStimAtIndex:trialDesc.leftRespIndex inArray:stimArray type:kLeftTarget];
    }
    // After we have created the complete sequence, we need to flag the first valid stimulus
    stimArray[validIndex].stimName = @"valid";
    
    [self.stimSequences addObject:stimArray];
    [self.trialDescs addObject:[NSValue valueWithBytes:&trialDesc objCType:@encode(TrialDesc)]];
    
//    [self dumpTrial:trialDesc stimSequence:stimArray];

    if (self.stimSequences.count < kMaxTrialsInFlight) {
        [self makeTrial];
    }
}

// Insert a stimulus into the LLText sequence for a trial.  Note that each stimulus is given an onFrame that
// delays the sequence by one stimulus period from the atomic enable.  This is so the subsequent trial can be
// atomicEnabled during the onFrame for the final stimulus in the current sequence. The actual value is one
// stim period minus one frame, because the sequence takes one frame to first appear.
- (void)newStimAtIndex:(long)index inArray:(NSMutableArray *)array type:(TargetType)type;
{
    NSString *allowedChars = @"ABCDEFGHKLMOPQRSTUVXY";
    
    // Find a randomly selected character that hasn't been used recently
    long charIndex;
    BOOL recentlyUsed;
    do {
        recentlyUsed = NO;
        charIndex = rand() % allowedChars.length;
        for (long c = 0; c < kNumRecent; c++) {
            if (charIndex == recentIndices[c]) {
                recentlyUsed = YES;
                break;
            }
        }
    } while (recentlyUsed);
    for (long c = 1; c < kNumRecent; c++) {
        recentIndices[c - 1] = recentIndices[c];
    }
    recentIndices[kNumRecent - 1] = charIndex;
    VisualStimDesc stimDesc = {.type = kText, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 1};
    LLText *textStim = (LLText *)[abTask.stimController newVisualStimulus:stimDesc];
    
    textStim.fontSizePt = [abTask.defaults integerForKey:kABFontSizePtKey];
    long framesPerStim = [abTask.defaults integerForKey:kABStimDurFramesKey];
    long framesPerInterchar = [abTask.defaults integerForKey:kABInterstimDurFramesKey];
    textStim.onFrame = (index + 1) * (framesPerStim + framesPerInterchar) - 1; // delay by one stimulus period
    textStim.offFrame = textStim.onFrame + framesPerStim;
    textStim.foreColor = [NSColor colorWithCalibratedRed:0.0 green:0.0 blue:0.0 alpha:1.0];
    textStim.directionDeg = 0.0;
    if (type == kNonTarget) {
        textStim.text = [NSString stringWithFormat:@"%c", [allowedChars characterAtIndex:charIndex]];
        [array addObject:textStim];
    }
    else {
        [array removeObjectsInRange:NSMakeRange(index, 1)];
        textStim.text = (type == kRightTarget) ?  [NSString stringWithFormat:@"%c", self.rightRespTargetChar] :
                                                    [NSString stringWithFormat:@"%c", self.leftRespTargetChar];
        if ([abTask.defaults boolForKey:kABHighlightTargetsKey]) {
            textStim.foreColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:1.0];
        }
        [array insertObject:textStim atIndex:index];
    }
}

- (TrialDesc)nextTrial;
{
    self.trialDone = NO;
    return nextTrialDesc;
}

// From Press et al 1992, Numerical Recipes in C, page 280.  Their function was float ran1(long *idum).
// Initialized and driven with (an initially negative) idum, it returns a value in the range [0-1] (exclusive).

- (float)randUnitInterval:(long *)idum;
{
    int j;
    long k;
    static long iy = 0;
    static long iv[kNTAB];
    float temp;

    if (*idum <= 0 || !iy) {
        if (-(*idum) < 1) {
            *idum = 1;
        }
        else {
            *idum = -(*idum);
        }
        for (j = kNTAB + 7; j >= 0; j--) {
            k = (*idum) / kIQ;
            *idum = kIA * (*idum - k * kIQ) - kIR * k;
            if (*idum < 0) {
                *idum += kIM;
            }
            if (j < kNTAB) {
                iv[j] = *idum;
            }
        }
        iy = iv[0];
    }
    k = (*idum) / kIQ;
    *idum = kIA * (*idum - k * kIQ) - kIR * k;
    if (*idum < 0) {
        *idum += kIM;
    }
    j = (int)iy / kNDIV;
    iy = iv[j];
    iv[j] = *idum;
    temp = kAM * iy;
    if (temp > kRNMX) {
        return kRNMX;
    }
    else {
        return temp;
    }
}

- (void)reset;
{
    [self.stimSequences removeAllObjects];
    [self.trialDescs removeAllObjects];
    nextTrialDesc.type = nextTrialDesc.delayIndex = -1;                 // invalidate nextTrialDesc for makeTrial
    [self makeTrial];
    [self loadTrial];
}

- (void)startStimuli;
{
    if (!self.stimulating) {
        self.stimulating = YES;
        self.abortStimuli = self.trialDone = self.validTime = NO;
        self.leftArrowResponseS = self.rightArrowResponseS = 0;
        self.stimFrame = currentTaskIndex = currentRFIndex = self.rightRespTargetOnS = self.leftRespTargetOnS = 0;
        [abTask.stimController atomicEnable:self.charStim photodiodeFrame:0];
    }
    else {
        NSLog(@"ABStimuli: startStimuli called while stimulus was still running");
    }
}

// Stop displaying all stimuli, including fix spot
- (void)stopAllStimuli;
{
    if (self.stimulating) {
        self.abortStimuli = YES;
    }
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = abTask.stimController.viewportSize.x;
    theSize.height = abTask.stimController.viewportSize.y;
    return theSize;
}

@end
