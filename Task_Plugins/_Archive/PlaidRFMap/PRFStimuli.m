/*
PRFStimuli.m
Stimulus generation for PlaidRFMap
March 29, 2003 JHRM
*/

#import "PRFStimuli.h"
#import "PlaidRFMap.h"
#import "PRFUtilities.h"

NSString *stimulusMonitorID = @"PlaidRFMap Stimulus";

int compare(const void *a, const void *b) {

    return ((((StimDesc *)a)->contrastSum - ((StimDesc *)b)->contrastSum) * 100);
}

@implementation PRFStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
}

- (void)doPlaidSettings;
{
    [self.plaid runSettingsDialog];
}

- (void)erase;
{
    [task.stimController disable:[NSArray arrayWithObject:self.plaid]];
}

- (instancetype)init;
{
    float frameRateHz = task.stimController.frameRateHz;
    
    if (!(self = [super init])) {
        return nil;
    }
    _monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID  description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / frameRateHz];
    taskStimList = [[NSMutableArray alloc] init];
    mapStimList0 = [[NSMutableArray alloc] init];
    mapStimList1 = [[NSMutableArray alloc] init];
    VisualStimDesc stimDesc = {.type = kPlaid, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    _plaid = (LLPlaid *)[task.stimController newVisualStimulus:stimDesc];
    [_plaid setDisplays:task.stimController.displays displayIndex:task.stimController.displayIndex];
    [_plaid removeKeysFromBinding:@[kLLContrast0Key, kLLContrast1Key]];
    [_plaid bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"PRF"]];
    _stimulusOn = NO;
    [_plaid setAchromatic:YES];
    lastNumContrasts = lastMaxContrast = lastContrastFraction = -1;
    [self updateStimList];
    return self;
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:stimuli;
{
    long stimState;
    if (!self.stimulusOn) {
        return;
    }
    if (abortStimuli) {
        self.plaid.enabled = self.stimulusOn = NO;
        return;
    }
    if (states.count == 0) {
        if (self.frameSequenceUnderway) {
            [self.monitor recordEvent];
        }
        return;
    }
    for (long index = 0; index < states.count; index++) {
        stimState = ((NSNumber *)states[index]).longValue;
        if (stimState & kStimOn) {
            if (!(stimState & kStimOff)) {
                [self.monitor reset];
            }
            self.frameSequenceUnderway = YES;
            [task.dataDoc putEvent:@"stimulusOn" withData:&_stimFrame];
            [task.digitalOut outputEventName:@"stimulusOn" withData:_stimFrame];
            [task.dataDoc putEvent:@"stimulusOnTime"];
            [task.digitalOut outputEventName:@"stimType" withData:trial.stimType];
            [task.digitalOut outputEventName:@"stimIndex" withData:trial.stimIndex];
            [task.digitalOut outputEventName:@"contrast0" withData:self.plaid.contrast0];
            [task.digitalOut outputEventName:@"contrast1" withData:self.plaid.contrast1];
            [task.digitalOut outputEventName:@"temporalFreq0" withData:self.plaid.temporalFreqHz0];
            [task.digitalOut outputEventName:@"temporalFreq1" withData:self.plaid.temporalFreqHz1];
            [task.digitalOut outputEventName:@"azimuth" withData:self.plaid.azimuthDeg];
            [task.digitalOut outputEventName:@"elevation" withData:self.plaid.elevationDeg];
            [task.digitalOut outputEventName:@"direction0" withData:self.plaid.directionDeg0];
            [task.digitalOut outputEventName:@"direction1" withData:self.plaid.directionDeg1];
            [task.digitalOut outputEventName:@"spatialFreq0" withData:self.plaid.spatialFreqCPD0];
            [task.digitalOut outputEventName:@"spatialFreq1" withData:self.plaid.spatialFreqCPD1];
            [task.digitalOut outputEventName:@"radius" withData:self.plaid.radiusDeg];
            [task.digitalOut outputEventName:@"sigma" withData:self.plaid.sigmaDeg];
        }
        if (stimState & kStimOff) {
            if (!(stimState & kStimOn)) {
                [self.monitor recordEvent];
            }
            self.frameSequenceUnderway = NO;
            [task.dataDoc putEvent:@"stimulusOff" withData:&_stimFrame];
            [task.dataDoc putEvent:@"stimulusOffTime"];
            [task.digitalOut outputEventName:@"stimulusOff" withData:_stimFrame];
            [self.plaid restore];            // The temporal counterphase or drift will have changed some settings
            self.stimulusOn = abortStimuli = NO;
        }
    }
}

- (void)releaseStimuli;
{
    [self.plaid unbindValues];
    self.plaid = nil;
}

- (void)startStimulus:(TrialDesc)theTrial;
{
    if (!self.stimulusOn) {
        trial = theTrial;
        task.stimController.scaleOffsetDeg = [task.eyeCalibrator offsetDeg];
        [task.stimController scaleDisplay];
        self.plaid.contrast0 = trial.contrast0Value;
        self.plaid.contrast1 = trial.contrast1Value;
        [self.plaid store];                             // must be after setting the trial contrasts
        self.stimulusOn = YES;
        self.stimFrame = self.plaid.onFrame = 0;
        self.plaid.offFrame = ceil(trial.stimulusMS / 1000.0 * task.stimController.frameRateHz);
        [task.stimController atomicEnable:[NSArray arrayWithObject:self.plaid]];
    }
}

// Shuffle the order of a stimulus list within groups of size numContrast

- (void)shuffleGroups:(StimDesc *)pStim numContrasts:(long)numContrasts;
{
    long c0, c1, cA, cB;
    StimDesc temp;

    for (c0 = 0; c0 < numContrasts; c0++) {
        for (c1 = 0; c1 < numContrasts * numContrasts; c1++) {    // (contrasts * contrasts) shuffles for each group
            cA = rand() % numContrasts;
            cB = rand() % numContrasts;
            temp = pStim[c0 * numContrasts + cA];        // swap positions for two stimuli (within group)
            pStim[c0 * numContrasts + cA] = pStim[c0 * numContrasts + cB];
            pStim[c0 * numContrasts + cB] = temp;
        }
    }
}

- (StimDesc)stimDescForIndex:(long)stimIndex;
{
    return frozenStimList[stimIndex];
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    if (self.stimulusOn) {
        abortStimuli = YES;
        while (self.stimulusOn) {};
    }
}

/*
 Make a new stimulus list, if needed. During data collection stimuli are presented in a random order, but that
 order is frozen.  The frozen order is computed when PRF is launched, or after changes to the parameters affecting
 how many, or which, contrasts are used. The random number seed is reset each time to a number based on the day,
 so the same sequence will be used throughout the day (if the parameters are the same).

 The sequence is not totally random.  If we are using n contrasts, there are n*n stimuli to test.  In the random
 list, we make sure that each successive set of n stimuli includes a broad range of contrasts, where each stimulus'
 contrast is taken to be the sum of its two stim contrasts.  To make the semi-random list, we first create an ordered
 list of n*n stimuli that are ranked from lowest to highest contrast (orderedStim).  We then load frozenStimList drawing
 one stimulus from each of the n contrast sets in orderedStim. To make things random, we shuffle within sets (each n)
 before doing the draws.  Once the draws are done, frozenStimList have sets with rising contrast (owing to the
 sequential way we did the draw, so we also shuffle frozenStimList within sets. This gives us a frozen list in which
 each set of n contains a random selection from each of the ranked contrast sets, in a random order within set.

 Once this frozen list is make, we just present it over and over.  If the leader sequences are selected, we just
 back up in the sequence each time when we start.
*/

- (void)updateStimList;
{
    long c0, c1, contrasts;
    float contrastFraction, maxContrast;
    StimDesc *pS, orderedStim[kMaxContrasts * kMaxContrasts];
    BlockStatus status;
    NSCalendar *theCal;
    NSDateComponents *theComponents;

    contrasts = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFContrastsKey];
    contrastFraction = [[NSUserDefaults standardUserDefaults] floatForKey:kPRFContrastFactorKey];
    maxContrast = [[NSUserDefaults standardUserDefaults] floatForKey:kPRFMaxContrastKey];
    if (lastNumContrasts != contrasts || lastContrastFraction != contrastFraction || lastMaxContrast != maxContrast) {
        if (contrasts != task.blockStatus.contrasts || contrastFraction != task.blockStatus.contrastFraction ||
                                                            maxContrast != task.blockStatus.maxContrast) {
            status = task.blockStatus;
            status.contrasts = contrasts;
            status.contrastFraction = contrastFraction;
            status.maxContrast = maxContrast;
            task.blockStatus = status;
            [PRFUtilities loadContrastValues];         // make sure blockStatus is up to date
        }
        // seed the random number generator based on the date (changes at midnight)
        theCal = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
        theComponents = [theCal components:(NSCalendarUnitYear  | NSCalendarUnitMonth | NSCalendarUnitDay)
                                  fromDate:[NSDate date]];
        srand((unsigned int)(theComponents.year + theComponents.month + theComponents.day));
        // created a list of active stimuli, ordered by contrast sum
        for (c0 = 0; c0 < contrasts; c0++) {
            for (c1 = 0; c1 < contrasts; c1++) {
                pS = &orderedStim[c0 * contrasts + c1];
                pS->contrast0Index = c0;
                pS->contrast1Index = c1;
                pS->contrast0Value = task.blockStatus.contrastValues[c0];
                pS->contrast1Value = task.blockStatus.contrastValues[c1];
                pS->contrastSum = pS->contrast0Value + pS->contrast1Value;
            }
        }
        qsort(orderedStim, contrasts * contrasts, sizeof(StimDesc), compare);
        for (c0 = 0; c0 < contrasts * contrasts; c0++) {
            NSLog(@"%ld: %.2f", c0, orderedStim[c0].contrastSum);
        }

        // Shuffle the ordered list with groups of size numContrasts
        [self shuffleGroups:(StimDesc *)orderedStim numContrasts:contrasts];
        for (c0 = 0; c0 < contrasts * contrasts; c0++) {
            NSLog(@"%ld: %.2f", c0, orderedStim[c0].contrastSum);
        }

        // collect the semi-sorted list as a frozen stimulus list
        for (c0 = 0; c0 < contrasts; c0++) {
            for (c1 = 0; c1 < contrasts * contrasts; c1++) {
                frozenStimList[c0 * contrasts + c1] = orderedStim[c0 + c1 * contrasts];
            }
        }

        // Shuffle the frozen list because otherwise each group will be incrementing contrast
        [self shuffleGroups:(StimDesc *)frozenStimList numContrasts:contrasts];
        for (c0 = 0; c0 < contrasts * contrasts; c0++) {
            NSLog(@"%ld: %.2f", c0, frozenStimList[c0].contrastSum);
        }

       // save the current values
        lastNumContrasts = contrasts;
        lastContrastFraction = contrastFraction;
    }
}
@end
