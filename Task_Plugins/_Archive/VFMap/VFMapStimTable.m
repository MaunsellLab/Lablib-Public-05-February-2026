//
//  VFMapStimTable.m
//  VFMap
//
//  Created by John Maunsell on 11/2/07.
//  Copyright 2007-2023 All rights reserved.
//

#import "VF.h"
#import "VFMapStimTable.h"

static long VFMapStimTableCounter = 0;

@implementation VFMapStimTable

- (void)dumpStimList:(NSMutableArray *)list;
{
    StimDesc stimDesc;
    long index;
    
    NSLog(@"Mapping Stim List %ld", mapIndex);
    NSLog(@"index onFrameoffFrame     azi   ele     sig       sf        ori  con     tf");
    for (index = 0; index < list.count; index++) {
        [list[index] getValue:&stimDesc];
        NSLog(@"%4ld:\t%4ld\t%4ld\t%4.1f\t%4.1f\t%4.1f\t%4.1f\t%4.1f\t%4.1f\t%4.1f", index,
            stimDesc.stimOnFrame, stimDesc.stimOffFrame, stimDesc.azimuthDeg, stimDesc.elevationDeg,
            stimDesc.sigmaDeg, stimDesc.spatialFreqCPD, stimDesc.directionDeg,stimDesc.contrastPC,stimDesc.temporalFreqHz);
    }
    NSLog(@"\n");
}

// No one should init without using [initWithIndex:], but if they do, we automatically increment the index counter;

- (instancetype)init;
{
    if (!(self = [super init])) {
        return nil;
    }
    mapIndex = VFMapStimTableCounter++;
    NSLog(@"VFMapStimTable: initializing with index %ld", mapIndex);
    [self updateBlockParameters];
    [self newBlock];
    return self;
}

- (instancetype)initWithIndex:(long)index;
{
    if (!(self = [super init])) {
        return nil;
    }
    mapIndex = index;
    [self updateBlockParameters];
    [self newBlock];
    return self;
}

- (float)contrastValueFromIndex:(long)index count:(long)count min:(float)min max:(float)max;
{
    short c, stimLevels;
    float stimValue, level, stimFactor;
    
    stimLevels = count;
    stimFactor = 0.5;
    switch (stimLevels) {
        case 1:                                // Just the 100% stimulus
            stimValue = max;
            break;
        case 2:                                // Just 100% and 0% stimuli
            stimValue = (index == 0) ? min : max;
            break;
        default:                            // Other values as well
            if (index == 0) {
                stimValue = min;
            }
            else {
                level = max;
                for (c = stimLevels - 1; c > index; c--) {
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
*/

- (void)makeMapStimList:(NSMutableArray *)list lastFrame:(long)lastFrame
{
    long stim, frame, mapDurFrames, interDurFrames, lastOffFrame;
    float frameRateHz;
    StimDesc stimDesc;
    int localFreshCount;
    float azimuthDegMin, azimuthDegMax, elevationDegMin, elevationDegMax, sigmaDegMin, sigmaDegMax, spatialFreqCPDMin;
    float spatialFreqCPDMax, directionDegMin, directionDegMax, radiusSigmaRatio, contrastPCMin, contrastPCMax;
    float temporalFreqHzMin, temporalFreqHzMax;
    
    NSArray *stimTableDefaults = [[NSUserDefaults standardUserDefaults] arrayForKey:@"VFStimTables"];
    NSDictionary *minDefaults = stimTableDefaults[0];
    NSDictionary *maxDefaults = stimTableDefaults[1];
    
    radiusSigmaRatio = [[[NSUserDefaults standardUserDefaults] objectForKey:kVFMapStimRadiusSigmaRatioKey] floatValue];
    // collect the parameters for the current side
    switch (mapIndex) {
        case 0:
        default:
            azimuthDegMin = [minDefaults[@"azimuthDeg0"] floatValue];
            elevationDegMin = [minDefaults[@"elevationDeg0"] floatValue];
            spatialFreqCPDMin = [minDefaults[@"spatialFreqCPD0"] floatValue];
            sigmaDegMin = [minDefaults[@"sigmaDeg0"] floatValue];
            directionDegMin = [minDefaults[@"orientationDeg0"] floatValue];
            contrastPCMin = [minDefaults[@"contrastPC0"] floatValue];
            temporalFreqHzMin = [minDefaults[@"temporalFreqHz0"] floatValue];

            azimuthDegMax = [maxDefaults[@"azimuthDeg0"] floatValue];
            elevationDegMax = [maxDefaults[@"elevationDeg0"] floatValue];
            sigmaDegMax = [maxDefaults[@"sigmaDeg0"] floatValue];
            spatialFreqCPDMax = [maxDefaults[@"spatialFreqCPD0"] floatValue];
            directionDegMax = [maxDefaults[@"orientationDeg0"] floatValue];
            contrastPCMax = [maxDefaults[@"contrastPC0"] floatValue];
            temporalFreqHzMax = [maxDefaults[@"temporalFreqHz0"] floatValue];
            break;
        case 1:
            azimuthDegMin = [minDefaults[@"azimuthDeg1"] floatValue];
            elevationDegMin = [minDefaults[@"elevationDeg1"] floatValue];
            spatialFreqCPDMin = [minDefaults[@"spatialFreqCPD1"] floatValue];
            sigmaDegMin = [minDefaults[@"sigmaDeg1"] floatValue];
            directionDegMin = [minDefaults[@"orientationDeg1"] floatValue];
            contrastPCMin = [minDefaults[@"contrastPC1"] floatValue];
            temporalFreqHzMin = [minDefaults[@"temporalFreqHz1"] floatValue];

            azimuthDegMax = [maxDefaults[@"azimuthDeg1"] floatValue];
            elevationDegMax = [maxDefaults[@"elevationDeg1"] floatValue];
            spatialFreqCPDMax = [maxDefaults[@"spatialFreqCPD1"] floatValue];
            sigmaDegMax = [maxDefaults[@"sigmaDeg1"] floatValue];
            directionDegMax = [maxDefaults[@"orientationDeg1"] floatValue];
            contrastPCMax = [maxDefaults[@"contrastPC1"] floatValue];
            temporalFreqHzMax = [maxDefaults[@"temporalFreqHz1"] floatValue];
            break;
    }
    memcpy(&localList, &doneList, sizeof(doneList));
    localFreshCount = stimRemainingInBlock;
    frameRateHz = task.stimController.frameRateHz;
    mapDurFrames = MAX(1, ceil([[NSUserDefaults standardUserDefaults] integerForKey:kVFMapStimDurationMSKey]
                               / 1000.0 * frameRateHz));
    interDurFrames = ceil([[NSUserDefaults standardUserDefaults] integerForKey:kVFMapInterstimDurationMSKey]
                          / 1000.0 * frameRateHz);
    [list removeAllObjects];
    for (stim = frame = lastOffFrame = 0; frame < lastFrame; stim++, frame += mapDurFrames + interDurFrames) {
        int azimuthIndex, elevationIndex, sigmaIndex, spatialFreqIndex, directionDegIndex, contrastIndex;
        int temporalFreqIndex, azimuthCount, elevationCount, sigmaCount, spatialFreqCount, directionDegCount;
        int contrastCount, temporalFreqCount, startAzimuthIndex, startElevationIndex, startSigmaIndex;
        int startSpatialFreqIndex, startDirectionDegIndex, startContrastIndex, startTemporalFreqIndex;
        BOOL stimDone = YES;
        NSDictionary *countsDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults]
                                                                            arrayForKey:@"VFStimTableCounts"][0];
        azimuthCount = [countsDict[@"azimuthCount"] intValue];
        elevationCount = [countsDict[@"elevationCount"] intValue];
        sigmaCount = [countsDict[@"sigmaCount"] intValue];
        spatialFreqCount = [countsDict[@"spatialFreqCount"] intValue];
        directionDegCount = [countsDict[@"orientationCount"] intValue];
        contrastCount = [countsDict[@"contrastCount"] intValue];
        temporalFreqCount = [countsDict[@"temporalFreqCount"] intValue];
        
        startAzimuthIndex = azimuthIndex = rand() % azimuthCount;
        startElevationIndex = elevationIndex = rand() % elevationCount;
        startSigmaIndex = sigmaIndex = rand() % sigmaCount;
        startSpatialFreqIndex = spatialFreqIndex = rand() % spatialFreqCount;
        startDirectionDegIndex = directionDegIndex = rand() % directionDegCount;
        startContrastIndex = contrastIndex = rand() % contrastCount;
        startTemporalFreqIndex = temporalFreqIndex = rand() % temporalFreqCount;
        
        for (;;) {
            stimDone = localList[azimuthIndex][elevationIndex][sigmaIndex][spatialFreqIndex][directionDegIndex][contrastIndex][temporalFreqIndex];
            if (!stimDone) {
                break;
            }
            if ((azimuthIndex = ((azimuthIndex+1) % azimuthCount)) == startAzimuthIndex) {
                if ((elevationIndex = ((elevationIndex+1) % elevationCount)) == startElevationIndex) {
                    if ((sigmaIndex = ((sigmaIndex+1) % sigmaCount)) == startSigmaIndex) {
                        if ((spatialFreqIndex = ((spatialFreqIndex+1) % spatialFreqCount)) == startSpatialFreqIndex) {
                            if ((directionDegIndex = ((directionDegIndex+1) % directionDegCount)) == startDirectionDegIndex) {
                                if ((contrastIndex = ((contrastIndex+1) % contrastCount)) == startContrastIndex) {
                                    if ((temporalFreqIndex = ((temporalFreqIndex+1) % temporalFreqCount)) == startTemporalFreqIndex) {
                                        NSLog(@"Failed to find empty entry: Expected %d", localFreshCount);
                                        exit(0);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        // this stimulus has not been done - add it to the list
        stimDesc.sequenceIndex = stim;
        stimDesc.stimOnFrame = frame - lastOffFrame;
        stimDesc.stimOffFrame = frame + mapDurFrames - lastOffFrame;
        lastOffFrame = frame + mapDurFrames;
        stimDesc.azimuthIndex = azimuthIndex;
        stimDesc.elevationIndex = elevationIndex;
        stimDesc.sigmaIndex = sigmaIndex;
        stimDesc.spatialFreqIndex = spatialFreqIndex;
        stimDesc.directionIndex = directionDegIndex;
        stimDesc.contrastIndex = contrastIndex;
        stimDesc.temporalFreqIndex = temporalFreqIndex;
        stimDesc.azimuthDeg = [self linearValueWithIndex:azimuthIndex count:azimuthCount min:azimuthDegMin max:azimuthDegMax];
        stimDesc.elevationDeg = [self linearValueWithIndex:elevationIndex count:elevationCount min:elevationDegMin max:elevationDegMax];
        stimDesc.sigmaDeg = [self linearValueWithIndex:sigmaIndex count:sigmaCount min:sigmaDegMin max:sigmaDegMax];
        stimDesc.radiusDeg = stimDesc.sigmaDeg * radiusSigmaRatio;
        stimDesc.spatialFreqCPD = [self logValueWithIndex:spatialFreqIndex count:spatialFreqCount min:spatialFreqCPDMin max:spatialFreqCPDMax];
        stimDesc.directionDeg = [self linearValueWithIndex:directionDegIndex count:directionDegCount min:directionDegMin max:directionDegMax];
        stimDesc.contrastPC = [self contrastValueFromIndex:contrastIndex count:contrastCount min:contrastPCMin max:contrastPCMax];
        stimDesc.temporalFreqHz = [self contrastValueFromIndex:temporalFreqIndex count:temporalFreqCount min:temporalFreqHzMin max:temporalFreqHzMax];
        stimDesc.temporalModulation = [[NSUserDefaults standardUserDefaults] integerForKey:@"VFMapTemporalModulation"];
        [list addObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
        localList[azimuthIndex][elevationIndex][sigmaIndex][spatialFreqIndex][directionDegIndex][contrastIndex][temporalFreqIndex] = TRUE;
        if (--localFreshCount == 0) {
            bzero(&localList,sizeof(doneList));
            localFreshCount = stimInBlock;
        }
    }
//    [self dumpStimList:list listIndex:mapIndex];
    currentStimList = list;
}

- (MappingBlockStatus)mappingBlockStatus;
{
    MappingBlockStatus status;
    
    status.stimDone = stimInBlock - stimRemainingInBlock;
    status.blocksDone = self.blocksDone;
    status.stimLimit = stimInBlock;
    status.blockLimit = blockLimit;
    return status;
}

- (MapSettings)mapSettings;
{
     MapSettings settings;
      NSDictionary *countsDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"VFStimTableCounts"][0];
      NSDictionary *valuesDict;
   
    settings.azimuthDeg.n = [countsDict[@"azimuthCount"] intValue];
    settings.elevationDeg.n = [countsDict[@"elevationCount"] intValue];
    settings.sigmaDeg.n = [countsDict[@"sigmaCount"] intValue];
    settings.spatialFreqCPD.n = [countsDict[@"spatialFreqCount"] intValue];
    settings.directionDeg.n = [countsDict[@"orientationCount"] intValue];
    settings.contrastPC.n = [countsDict[@"contrastCount"] intValue];
    settings.temporalFreqHz.n = [countsDict[@"temporalFreqCount"] intValue];
 
    valuesDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"VFStimTables"][0];
    settings.azimuthDeg.minValue = [valuesDict[[NSString stringWithFormat:@"azimuthDeg%ld", mapIndex]] floatValue];
    settings.elevationDeg.minValue = [valuesDict[[NSString stringWithFormat:@"elevationDeg%ld", mapIndex]] floatValue];
    settings.sigmaDeg.minValue = [valuesDict[[NSString stringWithFormat:@"sigmaDeg%ld", mapIndex]] floatValue];
    settings.spatialFreqCPD.minValue = [valuesDict[[NSString stringWithFormat:@"spatialFreqCPD%ld", mapIndex]] floatValue];
    settings.directionDeg.minValue = [valuesDict[[NSString stringWithFormat:@"orientationDeg%ld", mapIndex]] floatValue];
    settings.contrastPC.minValue = [valuesDict[[NSString stringWithFormat:@"contrastPC%ld", mapIndex]] floatValue];
    settings.temporalFreqHz.minValue = [valuesDict[[NSString stringWithFormat:@"temporalFreqHz%ld", mapIndex]] floatValue];
    
    valuesDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"VFStimTables"][1];
    settings.azimuthDeg.maxValue = [valuesDict[[NSString stringWithFormat:@"azimuthDeg%ld", mapIndex]] floatValue];
    settings.elevationDeg.maxValue = [valuesDict[[NSString stringWithFormat:@"elevationDeg%ld", mapIndex]] floatValue];
    settings.sigmaDeg.maxValue = [valuesDict[[NSString stringWithFormat:@"sigmaDeg%ld", mapIndex]] floatValue];
    settings.spatialFreqCPD.maxValue = [valuesDict[[NSString stringWithFormat:@"spatialFreqCPD%ld", mapIndex]] floatValue];
    settings.directionDeg.maxValue = [valuesDict[[NSString stringWithFormat:@"orientationDeg%ld", mapIndex]] floatValue];
    settings.contrastPC.maxValue = [valuesDict[[NSString stringWithFormat:@"contrastPC%ld", mapIndex]] floatValue];
    settings.temporalFreqHz.maxValue = [valuesDict[[NSString stringWithFormat:@"temporalFreqHz%ld", mapIndex]] floatValue];

    return settings;
}

- (void)newBlock;
{
    bzero(&doneList, sizeof(doneList));
    stimRemainingInBlock = stimInBlock;
}

- (void)reset;
{
    [self updateBlockParameters];
    [self newBlock];
    _blocksDone = 0;
}

- (void)tallyStimList:(NSMutableArray *)list count:(long)count;
{
    // count = the number of stims that have been processed completely.
    //         The list is processed in order so the first count stims
    //         can be marked done.
    StimDesc stimDesc;
    int stim;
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
        a=stimDesc.azimuthIndex;
        e=stimDesc.elevationIndex;
        sf=stimDesc.spatialFreqIndex;
        sig=stimDesc.sigmaIndex;
        o=stimDesc.directionIndex;
        c=stimDesc.contrastIndex;
        t=stimDesc.temporalFreqIndex;
        
        doneList[a][e][sig][sf][o][c][t] = TRUE;
        if (--stimRemainingInBlock == 0 ) {
            [self newBlock];
            _blocksDone++;
        }
    }
    return;
}

- (void)tallyStimList:(NSMutableArray *)list upToFrame:(long)frameLimit;
{
    StimDesc stimDesc;
    long a, e, sf, sig, o, stim, c, t;
    NSValue *val;
    NSMutableArray *l;
    
    l = (list == nil) ? currentStimList : list;
    for (stim = 0; stim < l.count; stim++) {
        val = l[stim];
        [val getValue:&stimDesc];
        if (frameLimit >= 0  && stimDesc.stimOffFrame > frameLimit) {
            break;
        }
        a = stimDesc.azimuthIndex;
        e = stimDesc.elevationIndex;
        sf = stimDesc.spatialFreqIndex;
        sig = stimDesc.sigmaIndex;
        o = stimDesc.directionIndex;
        c = stimDesc.contrastIndex;
        t=stimDesc.temporalFreqIndex;
        doneList[a][e][sig][sf][o][c][t] = YES;
        if (--stimRemainingInBlock == 0 ) {
            [self newBlock];
            _blocksDone++;
        }
    }
    return;
}

- (long)stimDoneInBlock;
{
    return stimInBlock - stimRemainingInBlock;
}

- (long)stimInBlock;
{
    return stimInBlock;
}

- (void)updateBlockParameters;
{
    long azimuthCount, elevationCount, sigmaCount, spatialFreqCount, directionCount, contrastCount, temporalFreqCount;
    NSDictionary *countsDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"VFStimTableCounts"][0];

    azimuthCount = [countsDict[@"azimuthCount"] intValue];
    elevationCount = [countsDict[@"elevationCount"] intValue];
    sigmaCount = [countsDict[@"sigmaCount"] intValue];
    spatialFreqCount = [countsDict[@"spatialFreqCount"] intValue];
    directionCount = [countsDict[@"orientationCount"] intValue];
    contrastCount = [countsDict[@"contrastCount"] intValue];
    temporalFreqCount = [countsDict[@"temporalFreqCount"] intValue];
    
    stimInBlock = stimRemainingInBlock = (int)(azimuthCount * elevationCount * sigmaCount * spatialFreqCount * directionCount * contrastCount * temporalFreqCount);
    blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMappingBlocksKey];
}

@end
