//
// DRFMapStimTable.m
// DotsRFMap
//
// Copyright 2007-2026 All rights reserved.
//

#import "DRF.h"
#import "DRFMapStimTable.h"
#import <Lablib/LLSystemUtil.h>

@interface DRFMapStimTable()

@property (strong) NSMutableArray *currentDescList;
@property long stimRemainingInBlock;

@end

@implementation DRFMapStimTable

- (void)dumpStimList:(NSMutableArray *)list;
{
    StimDesc sd;
    
    NSLog(@"Mapping Stim List");
    NSLog(@"index type    on    off  azi       ele       dir speed radius");
    for (long index = 0; index < list.count; index++) {
        [list[index] getValue:&sd];
        NSLog(@"%4ld: %5ld %6ld %4ld %4.1f %4ld %4.1f %4.1f %5.1f %7.1f", index,
              sd.stimOnFrame, sd.stimOffFrame, sd.azimuthIndex, sd.azimuthDeg, sd.elevationIndex, sd.elevationDeg,
              sd.directionDeg, sd.speedDPS, sd.radiusDeg);
    }
    NSLog(@"\n");
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        [self updateBlockStatus];
        [self newBlock];
    }
    return self;
}

- (float)linearValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
{
    return (count < 2) ? min : (min + ((max - min) / (count - 1)) * index);
}

- (float)logValueWithIndex:(long)index count:(long)count min:(float)min max:(float)max;
{
    static BOOL warned = NO;
    
    if (count > 1 && min <= 0) {
        if (!warned) {
            [LLSystemUtil runAlertPanelWithMessageText:@"GFRMapStimTable" informativeText:
                @"When testing multiple log-spaced value (SF or TF), the minimum value must be non-negative.\
 All values will be displayed as zero."];
            warned = YES;
        }
        return 0.0;
    }
    return (count < 2) ? min : min * (powf(max / min, (float)index/(count - 1)));
}

/* makeDotsList
Make a mapping stimulus lists for one trial.  The lists are constructed as parallel NSMutableArray of LLRandomDot
objects or StimDesc structures. In the simplest case, we just draw n unused entries from the done table.  If there
are fewer than n entries remaining, we take them all, clear the table, and then proceed.  We also make a provision for
the case where several full tables worth's will be needed to make the list.  Whenever we take all the entries remaining
in the table, we simply draw them in order and then use shuffleStimList() to randomize their order.  Shuffling
does not span the borders between successive doneTables, to ensure that each stimulus pairing will
be presented n times before any appears n + 1 times, even if each appears several times within
one trial.
*/
- (void)makeDotsList:(NSMutableArray *)dotsList descList:(NSMutableArray *)descList
{
    long frame;
    StimDesc sd;
    long randomSeed = 0L;
    
    memcpy(&localList, &doneList, sizeof(doneList));
    long localFreshCount = _stimRemainingInBlock;
    float frameRateHz = task.stimController.frameRateHz;
    long mapDurFrames = MAX(1, ceil([task.defaults integerForKey:kDRFMapStimDurationMSKey] / 1000.0 * frameRateHz));
    long interDurFrames = ceil([task.defaults integerForKey:kDRFMapInterstimDurMSKey] / 1000.0 * frameRateHz);
    float dotDensity = [task.defaults floatForKey:@"DRF1DotsDensity"];
    float dotDiameterDeg = [task.defaults floatForKey:@"DRF1DotsDotDiameterDeg"];
    VisualStimDesc dotDesc = {.type = kRandomDots, .owner = (id<LLVisualStimOwner>)task.stimuli, .renderLayer = 2};
    NSDictionary *countsDict = (NSDictionary *)[task.defaults arrayForKey:@"DRFStimTableCounts"][0];
    long aziCount = [countsDict[@"azimuthCount"] intValue];
    long eleCount = [countsDict[@"elevationCount"] intValue];
    long directionCount = [countsDict[@"directionCount"] intValue];
    long speedCount = [countsDict[@"speedCount"] intValue];
    long radiusCount = [countsDict[@"radiusCount"] intValue];
    // collect the max and min values for computing the selected value
    NSArray *stimTableDefaults = [task.defaults arrayForKey:@"DRFStimTables"];
    float aziDegMin = [stimTableDefaults[0][@"azimuthDeg"] floatValue];
    float eleDegMin = [stimTableDefaults[0][@"elevationDeg"] floatValue];
    float directionDegMin = [stimTableDefaults[0][@"directionDeg"] floatValue];
    float speedDPSMin = [stimTableDefaults[0][@"speedDPS"] floatValue];
    float radiusDegMin = [stimTableDefaults[0][@"radiusDeg"] floatValue];
    float aziDegMax = [stimTableDefaults[1][@"azimuthDeg"] floatValue];
    float eleDegMax = [stimTableDefaults[1][@"elevationDeg"] floatValue];
    float directionDegMax = [stimTableDefaults[1][@"directionDeg"] floatValue];
    float speedDPSMax = [stimTableDefaults[1][@"speedDPS"] floatValue];
    float radiusDegMax = [stimTableDefaults[1][@"radiusDeg"] floatValue];
    long numMapStim = [task.defaults integerForKey:kDRFMapStimPerTrialKey];
    frame = 0;
    for (long stim = 0; stim < numMapStim; stim++) {
        long startAziIndex = sd.azimuthIndex = rand() % aziCount;
        long startEleIndex = sd.elevationIndex = rand() % eleCount;
        long startDirIndex = sd.directionIndex = rand() % directionCount;
        long startSpeedIndex = sd.speedIndex = rand() % speedCount;
        long startRadIndex = sd.radiusIndex = rand() % radiusCount;
        for (;;) {
            if (!localList[sd.azimuthIndex][sd.elevationIndex][sd.directionIndex][sd.speedIndex][sd.radiusIndex]) {
                break;
            }
            if ((sd.azimuthIndex = ((sd.azimuthIndex + 1) % aziCount)) == startAziIndex) {
                if ((sd.elevationIndex = ((sd.elevationIndex + 1) % eleCount)) == startEleIndex) {
                    if ((sd.directionIndex = ((sd.directionIndex + 1) % directionCount)) == startDirIndex) {
                        if ((sd.speedIndex = ((sd.speedIndex + 1) % speedCount)) == startSpeedIndex) {
                            if ((sd.radiusIndex = ((sd.radiusIndex + 1) % radiusCount)) == startRadIndex) {
                                task.fatalError = YES;
                                [LLSystemUtil runAlertPanelWithMessageText:@"DRFMapStimTable"
                                    informativeText:[NSString stringWithFormat:
                                    @"Failed to find empty entry: Expected %ld", localFreshCount]
                                    terminateAfter:YES];
                            }
                        }
                    }
                }
            }
        }
        // create a new visual sitmulus, configure it, and add it to the list.  It is very expensive to use bindings,
        // because of the costs of binding to the LLRandomDots values in shared user defaults and then adding all
        // the observers.  All of which much be undone when the dots are deallocated.  Better for us to keep these
        // dots light weight and set all the important parameters here. The only ones that need special attention
        // are the dot size and density.
        
        LLRandomDots *theDots = (LLRandomDots *)[task.stimController newVisualStimulus:dotDesc];
        theDots.density = dotDensity;
        theDots.dotDiameterDeg = dotDiameterDeg;

        sd.sequenceIndex = stim;
        sd.stimOnFrame = theDots.onFrame = frame;
        sd.stimOffFrame = theDots.offFrame = frame + mapDurFrames;
        sd.frameRateHz = frameRateHz;
        
        theDots.contrast = task.stimuli.mappingDots.contrast;
        sd.azimuthDeg = [self linearValueWithIndex:sd.azimuthIndex count:aziCount min:aziDegMin max:aziDegMax];
        sd.elevationDeg = [self linearValueWithIndex:sd.elevationIndex count:eleCount min:eleDegMin max:eleDegMax];
        [theDots directSetAzimuthDeg:sd.azimuthDeg elevationDeg:sd.elevationDeg];
        sd.directionDeg = theDots.directionDeg = [self linearValueWithIndex:sd.directionIndex count:directionCount
                                                                        min:directionDegMin max:directionDegMax];
        sd.speedDPS = theDots.speedDPS = [self logValueWithIndex:sd.speedIndex count:speedCount
                                                                      min:speedDPSMin max:speedDPSMax];
        sd.radiusDeg = theDots.radiusDeg = [self linearValueWithIndex:sd.radiusIndex count:radiusCount
                                                                      min:radiusDegMin max:radiusDegMax];
        // Because each LLRandomDot object is created fresh and used for only one movie, each will have exactly the
        // same random seed.  To prevent repeating the same dots over and over, we propagate the seed from on to the
        // next.
        theDots.randomSeed = randomSeed;
        [theDots makeMovieFrames:mapDurFrames + 1];
        randomSeed = theDots.randomSeed;
        
        [descList addObject:[NSValue valueWithBytes:&sd objCType:@encode(StimDesc)]];
        [dotsList addObject:theDots];
        localList[sd.azimuthIndex][sd.elevationIndex][sd.directionIndex][sd.speedIndex][sd.radiusIndex] = TRUE;
        if (--localFreshCount == 0) {
            bzero(&localList, sizeof(doneList));
            localFreshCount = (int)self.blockStatus.stimLimit;
        }
        frame += mapDurFrames + interDurFrames;
    }
    _currentDescList = descList;                        // save StimDesc list for later tally
}

- (MapSettings)mapSettings;
{
    MapSettings settings;
    NSDictionary *countsDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"DRFStimTableCounts"][0];
    NSDictionary *valuesDict;
   
    settings.azimuthDeg.n = [countsDict[@"azimuthCount"] intValue];
    settings.elevationDeg.n = [countsDict[@"elevationCount"] intValue];
    settings.directionDeg.n = [countsDict[@"directionCount"] intValue];
    settings.speedDPS.n = [countsDict[@"speedCount"] intValue];
    settings.radiusDeg.n = [countsDict[@"radiusCount"] intValue];
 
    valuesDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"DRFStimTables"][0];
    settings.azimuthDeg.minValue = [valuesDict[@"azimuthDeg"] floatValue];
    settings.elevationDeg.minValue = [valuesDict[@"elevationDeg"] floatValue];
    settings.directionDeg.minValue = [valuesDict[@"directionDeg"] floatValue];
    settings.speedDPS.minValue = [valuesDict[@"speedDPS"] floatValue];
    settings.radiusDeg.minValue = [valuesDict[@"radiusDeg"] floatValue];
    
    valuesDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"DRFStimTables"][1];
    settings.azimuthDeg.maxValue = [valuesDict[@"azimuthDeg"] floatValue];
    settings.elevationDeg.maxValue = [valuesDict[@"elevationDeg"] floatValue];
    settings.directionDeg.maxValue = [valuesDict[@"directionDeg"] floatValue];
    settings.speedDPS.maxValue = [valuesDict[@"speedDPS"] floatValue];
    settings.radiusDeg.maxValue = [valuesDict[@"radiusDeg"] floatValue];

    return settings;
}

- (void)newBlock;
{
    bzero(&doneList, sizeof(doneList));
    _stimRemainingInBlock = self.blockStatus.stimLimit;
}

- (void)reset;
{
    [self updateBlockStatus];
    [self newBlock];
    _blockStatus.blocksDone = 0;
}

- (void)tallyStimList:(NSMutableArray *)list count:(long)count;
{
    // count is the number of stim that have been processed completely. The list is processed in order so the first
    // counted stims can be marked done.
    NSMutableArray *l = (list == nil) ? _currentDescList : list;
    for (long stim = 0; stim < count; stim++) {
        StimDesc sd;
        NSValue *val = l[stim];
        [val getValue:&sd];
        doneList[sd.azimuthIndex][sd.elevationIndex][sd.directionIndex][sd.speedIndex][sd.radiusIndex] = YES;
        if (--_stimRemainingInBlock == 0) {
            [self newBlock];
            _blockStatus.blocksDone++;
        }
    }
}

- (void)updateBlockStatus;
{
    NSDictionary *countsDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults] arrayForKey:@"DRFStimTableCounts"][0];
    long azimuthCount = [countsDict[@"azimuthCount"] intValue];
    long elevationCount = [countsDict[@"elevationCount"] intValue];
    long directionCount = [countsDict[@"directionCount"] intValue];
    long speedCount = [countsDict[@"speedCount"] intValue];
    long radiusCount = [countsDict[@"radiusCount"] intValue];
    long newLimit = azimuthCount * elevationCount * directionCount * speedCount * radiusCount;
    if (newLimit != _blockStatus.stimLimit) {
        _blockStatus.stimLimit = newLimit;
        [self newBlock];
    }
    _blockStatus.stimDone = _blockStatus.stimLimit - _stimRemainingInBlock;
    _blockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kDRFMappingBlocksKey];
}

@end
