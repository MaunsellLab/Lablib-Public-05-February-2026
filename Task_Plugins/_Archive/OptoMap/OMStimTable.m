//
// OMStimTable.m
// OptoMap
//
// Copyright 2007-2025. All rights reserved.
//

#import "OM.h"
#import "OMStimTable.h"
#import <Lablib/LLSystemUtil.h>

BOOL doneList[kDefaultMaxMapValues][kDefaultMaxMapValues][kDefaultMaxMapValues];

@implementation OMStimTable

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        [self updateBlockStatus];
        bzero(&doneList, sizeof(doneList));
    }
    return self;
}

- (float)logScalingForIndex:(long)index numValues:(float)n min:(float)minValue max:(float)maxValue;
{
    float value = 0.0;
    
    if (minValue == 0) {
        if (index != 0) {
            value = maxValue * exp(log(2) * (index + 1 - n));
        }
    }
    else {
        if (n == 1) {
            value = maxValue;
        }
        else {
            float factor = (log(maxValue) - log(minValue)) / (n - 1);
            value = exp(log(minValue) + index * factor);
        }
    }
    return value;
}

- (void)reset;
{
    [self updateBlockStatus];
    bzero(&doneList, sizeof(doneList));
    blockStatus.stimDoneThisBlock = blockStatus.blocksDone = 0;
}

- (BOOL)selectTrial;
{
    long contrastIndex, directionIndex, powerIndex;

    [self updateBlockStatus];
    if (blockStatus.stimDoneThisBlock == blockStatus.stimPerBlock) {
        bzero(&doneList, sizeof(doneList));
        blockStatus.stimDoneThisBlock = 0;
        if (++blockStatus.blocksDone >= blockStatus.blockLimit) {
            return NO;
        }
    }
    long startContrastIndex = contrastIndex = rand() % blockStatus.numStim[kOMContrast];
    long startDirectionIndex = directionIndex = rand() % blockStatus.numStim[kOMDirection];
    long startPowerIndex = powerIndex = rand() % blockStatus.numStim[kOMPower];
    for (;;) {
        BOOL stimDone = doneList[contrastIndex][directionIndex][powerIndex];
        if (!stimDone) {
            break;
        }
        if ((contrastIndex = ((contrastIndex + 1) % blockStatus.numStim[kOMContrast])) == startContrastIndex) {
            if ((directionIndex = ((directionIndex + 1) % blockStatus.numStim[kOMDirection])) == startDirectionIndex) {
                if ((powerIndex = ((powerIndex + 1) % blockStatus.numStim[kOMPower])) == startPowerIndex) {
                    [LLSystemUtil runAlertPanelWithMessageText:@"OMStimTable"
                        informativeText:@"Failed to find empty entry" terminateAfter:YES];
                }
            }
        }
    }
    trial.contrastIndex = contrastIndex;
    trial.contrastPC = blockStatus.contrastValuesPC[contrastIndex];
    trial.directionIndex = directionIndex;
    trial.directionDeg = blockStatus.directionValuesDeg[directionIndex];
    trial.powerIndex = powerIndex;
    trial.optoPowerMW = blockStatus.powerValuesMW[powerIndex];
    trial.quenchPowerMW = [task.defaults floatForKey:kOMQuenchPowerMWKey];
    trial.visualDurMS = [task.defaults integerForKey:kOMVisualDurMSKey];
    trial.optoRampMS = [task.defaults integerForKey:kOMOptoRampMSKey];
    trial.optoDurMS = [task.defaults integerForKey:kOMOptoDurMSKey];
    trial.quenchDurMS = [task.defaults integerForKey:kOMQuenchDurMSKey];
    trial.optoDelayMS = [task.defaults integerForKey:kOMOptoDelayMSKey];
    trial.quenchDelayMS = [task.defaults integerForKey:kOMQuenchDelayMSKey];
    trial.syntheticData = task.dataController.usingSyntheticDevice;
    long preStimMaxMS = [task.defaults integerForKey:kOMPreStimMaxMSKey];
    long preStimMinMS = [task.defaults integerForKey:kOMPreStimMinMSKey];
    trial.preStimMS = preStimMinMS + ((preStimMaxMS > preStimMinMS) ? (rand() % (preStimMaxMS - preStimMinMS)) : 0);
    return YES;
}

- (void)tallyStim;
{
    doneList[trial.contrastIndex][trial.directionIndex][trial.powerIndex] = YES;
    blockStatus.stimDoneThisBlock++;
}

- (void)updateBlockStatus;
{
    static NSArray *lastArray = nil;
    
    NSString *paramScaling[kNumParams] = {kOMContrastScaleKey, nil, kOMPowerScaleKey};
    NSString *paramNames[kNumParams] = {@"Contrasts (%): ", @"Directions (deg): ", @"Powers (mW): "};
    float *pValues[kNumParams] = {blockStatus.contrastValuesPC, blockStatus.directionValuesDeg,
            blockStatus.powerValuesMW};
    NSTextField *displayFields[kNumParams] = {task.contrastValuesText, task.directionValuesText,
        task.powerValuesText};
    short displayDecimals[kNumParams] = {0, 0, 3};

    blockStatus.blockLimit = [task.defaults integerForKey:kOMBlockLimitKey];
    NSArray *stimArray = [task.defaults arrayForKey:@"OMStimTable"];
    if ([stimArray isEqualToArray:lastArray]) {         // no changes to stimulus parameters
        return;
    }
    for (long param = 0; param < kNumParams; param++) {
        NSMutableString *theLabel = [NSMutableString stringWithString:paramNames[param]];
        NSDictionary *paramDict = stimArray[param];
        blockStatus.numStim[param] = [paramDict[@"n"] intValue];
        long n = [paramDict[@"n"] intValue];
        float maxValue = [paramDict[@"max"] floatValue];
        float minValue = [paramDict[@"min"] floatValue];
        if (blockStatus.numStim[param] <= 1) {
            pValues[param][0] = maxValue;
            [theLabel appendString:[NSString stringWithFormat:@"%.1f ", maxValue]];
        }
        else {
            for (long value = 0; value < blockStatus.numStim[param]; value++) {
                float paramValue;
                if (paramScaling[param] != nil && [task.defaults integerForKey:paramScaling[param]] == kLogarithmic) {
                    paramValue = [self logScalingForIndex:value numValues:n min:minValue max:maxValue];
                }
                else {
                    paramValue = minValue + value * (maxValue - minValue) / (blockStatus.numStim[param] - 1);
                }
                [theLabel appendString:[NSString stringWithFormat:@"%.*f ", displayDecimals[param], paramValue]];
                pValues[param][value] = paramValue;
           }
        }
        NSTextField *theField = displayFields[param];
        dispatch_async(dispatch_get_main_queue(), ^{
            theField.stringValue = theLabel;
        });
    }
    blockStatus.stimPerBlock = blockStatus.numStim[kOMContrast] * blockStatus.numStim[kOMDirection] *
                                                                            blockStatus.numStim[kOMPower];
    lastArray = stimArray;
}

@end
