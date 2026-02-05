//
// TRMapStimTable.m
// Transect
//
// Copyright 2021-2026 All rights reserved.
//

#import "TR.h"
#import  "TRMapStimTable.h"

@implementation TRMapStimTable

- (void)dumpStimList:(NSMutableArray *)list;
{
}

- (instancetype)initWithIndex:(long)index;
{
    if ((self = [super init]) != nil) {
        mapIndex = index;
        [self updateBlockParameters];
        [self newBlock];
    }
    return self;
}

- (float)contrastValueFromIndex:(long)index count:(long)count min:(float)min max:(float)max;
{
    float stimValue;
    
    short stimLevels = count;
    float stimFactor = 0.5;
    switch (stimLevels) {
        case 1:                                // Just the maximum stimulus
            stimValue = max;
            break;
        case 2:                                // Just maximum and minimum stimuli
            stimValue = (index == 0) ? min : max;
            break;
        default:                            // Other values as well
            if (index == 0) {
                stimValue = min;
            }
            else {
                float level = max;
                for (short c = stimLevels - 1; c > index; c--) {
                    level *= stimFactor;
                }
                stimValue = level;
            }
    }
    return(stimValue);
}

- (float)linearValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
{
    return (count < 2) ? min : (min + ((max - min) / (count - 1)) * index);
}

- (float)logValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
{
    return (count < 2) ? min : min * (powf(max / min, (float)index/(count - 1)));
}

/* makeMapStimList

Make a mapping stimulus lists for one trial.  The list is constructed as an NSMutableArray of StimDesc or 
StimDesc structures.

In the simplest case, we just draw n unused entries from the done table.  If there are fewer than n entries
remaining, we take them all, clear the table, and then proceed.  We also make a provision for the case where 
several full tables worth's will be needed to make the list.  Whenever we take all the entries remaining in
the table, we simply draw them in order and then use shuffleStimList() to randomize their order.  Shuffling 
does not span the borders between successive doneTables, to ensure that each stimulus pairing will 
be presented n times before any appears n + 1 times, even if each appears several times within 
one trial.

Two types of padding stimuli are used.  Padding stimuli are inserted in the list after the target, so
that the stream of stimuli continues through the reaction time.  Padding stimuli are also optionally
put at the start of the trial.  This is so the first few stimulus presentations, which might have 
response transients, are not counted.  The number of padding stimuli at the end of the trial is 
determined by stimRateHz and reactTimeMS.  The number of padding stimuli at the start of the trial
is determined by rate of presentation and stimLeadMS.  Note that it is possible to set parameters 
so that there will never be anything except targets and padding stimuli (e.g., with a short 
maxTargetS and a long stimLeadMS).
*/

- (void)makeMapStimList:(NSMutableArray *)list lastFrame:(long)lastFrame
{
}

- (TRBlockStatus)blockStatus;
{
}

- (void)newBlock;
{
    bzero(&doneList, sizeof(doneList));
    stimRemainingInBlock = self.stimInBlock;
}

- (void)reset;
{
    [self updateBlockParameters];
    [self newBlock];
    _blocksDone = 0;
}

- (void)tallyStimList:(NSMutableArray *)list count:(long)count;
{
    // count = the number of stim that have been processed completely.
    //         The list is processed in order so the first count stims
    //         can be marked done.
    StimDesc stimDesc;
    long stim;
    NSMutableArray *l;
    
    if (list == nil) {
        l = currentStimList;
    }
    else {
        l = list;
    }
    for (stim = 0; stim < count; stim++) {
        short a=0, e=0, sf=0, sig=0, o=0, c=0, t=0;
        NSValue *val = l[stim];
        
        [val getValue:&stimDesc];
        a = stimDesc.azimuthIndex;
        e = stimDesc.elevationIndex;
        sf = stimDesc.spatialFreqIndex;
        sig = stimDesc.sigmaIndex;
        o = stimDesc.directionIndex;
        c = stimDesc.contrastIndex;
        t = stimDesc.temporalFreqIndex;
        doneList[a][e][sig][sf][o][c][t] = YES;
        if (--stimRemainingInBlock == 0 ) {
            [self newBlock];
            _blocksDone++;
        }
    }
}

- (long)tallyStimList:(NSMutableArray *)list upToFrame:(long)frameLimit;
{
    StimDesc stimDesc;
    long a, e, sf, sig, d, stim, c, t;
    NSValue *val;
    NSMutableArray *l;
    
    l = (list == nil) ? currentStimList : list;
    for (stim = 0; stim < l.count; stim++) {
        val = l[stim];
        [val getValue:&stimDesc];
        if (stimDesc.frameRendered > frameLimit) {
            break;
        }
        a = stimDesc.azimuthIndex;
        e = stimDesc.elevationIndex;
        sf = stimDesc.spatialFreqIndex;
        sig = stimDesc.sigmaIndex;
        d = stimDesc.directionIndex;
        c = stimDesc.contrastIndex;
        t = stimDesc.temporalFreqIndex;
        doneList[a][e][sig][sf][d][c][t] = YES;
        if (--stimRemainingInBlock == 0 ) {
            [self newBlock];
            _blocksDone++;
        }
    }
    return stim;
}

- (void)updateBlockParameters;
{
    long azimuthCount, elevationCount, sigmaCount, spatialFreqCount, directionCount, contrastCount, temporalFreqCount;
    NSDictionary *countsDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"GRFStimTableCounts"][0];

    azimuthCount = [countsDict[@"azimuthCount"] intValue];
    elevationCount = [countsDict[@"elevationCount"] intValue];
    sigmaCount = [countsDict[@"sigmaCount"] intValue];
    spatialFreqCount = [countsDict[@"spatialFreqCount"] intValue];
    directionCount = [countsDict[@"orientationCount"] intValue];
    contrastCount = [countsDict[@"contrastCount"] intValue];
    temporalFreqCount = [countsDict[@"temporalFreqCount"] intValue];
    
    _stimInBlock = (int)(azimuthCount * elevationCount * sigmaCount * spatialFreqCount * directionCount *
                             contrastCount * temporalFreqCount);
    _blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kGRFMappingBlocksKey];
}

@end
