//
// LLPowerCalibrator.m
// Lablib
//
// Copyright 2017-2026.
//

#import <Lablib/LLPowerCalibrator.h>
#import <Lablib/LLSystemUtil.h>

#define kdefaultCalibrationFolderURL @"file:///Library/Application%20Support/Knot/Calibrations/"

@implementation LLPowerCalibrator

- (void)dealloc;
{
    if (mWatts > 0) {
        free(mWatts);
        mWatts = nil;
    }
    if (volts > 0) {
        free(volts);
        volts = nil;
    }
}

- (instancetype)initFromFile:(NSURL *)fileURL;
{
    NSString *fileContents;
    NSError *error;

    if ((self = [super initWithWindowNibName:@"LLPowerCalibrator"]) != nil) {
        self.windowFrameAutosaveName = @"LLPowerCalibrator";
        fileContents = [NSString stringWithContentsOfFile:fileURL.path encoding:NSUTF8StringEncoding error:&error];
        if (fileContents == nil) {
            _calibrated = NO;
            return self;
        }
        [self loadAOCalibration:fileContents];
    }
    return self;
}

-(void)loadAOCalibration:(NSString *)fileContents;
{
    _calibrated = NO;
    NSArray *array = [fileContents componentsSeparatedByString:@"\n"];
    if (array == nil) {
        return;
    }
    long arrayLength = array.count;
    mWatts = malloc(sizeof(float) * arrayLength);
    volts = malloc(sizeof(float) * arrayLength);
    NSError *error;
    
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"([+-]?[0-9]+\\.?[0-9]*|\\.[0-9]+)" options:0 error:&error];
    entries = 0;
    for (NSString *string in array) {
        NSArray *matches = [regex matchesInString:string options:0 range:NSMakeRange(0, string.length)];
        if (matches.count != 2) {                           // only take lines with two numbers
            continue;
        }
        const char *c = [string cStringUsingEncoding:NSUTF8StringEncoding];
        if (c[0] != '\0') {
            char *strEnd1, *strEnd2;
            float f1, f2;
            f1 = strtof(c, &strEnd1);
            if (strEnd1 != c) {
                f2 = strtof(strEnd1, &strEnd2);
                if (strEnd1 != strEnd2) {                   // found two valid floating point numbers
                    volts[entries] = f1;
                    mWatts[entries] = f2;
                }
            }
        }
        entries++;
    }
    if (entries == 0) {
         return;
    }
    for (long index = 0; index < entries; index++) {         // sort volts to rise monotonically
        for (long j = index + 1; j < entries; j++) {
            if (volts[index] > volts[j]) {
                float tempV, tempMW;
                tempV =  volts[index];
                tempMW = mWatts[index];
                volts[index] =  volts[j];
                mWatts[index] = mWatts[j];
                volts[j] =  tempV;
                mWatts[j] = tempMW;
            }
        }
    }
    for (long index = 1; index < entries; index++) {         // check the sorting worked
        if (volts[index] < volts[index - 1]) {
            return;
        }
        if (mWatts[index] < mWatts[index - 1]) {
            volts[index] = volts[index - 1];
            mWatts[index] = mWatts[index - 1];
        }
    }
    _calibrated = YES;
}

- (float)maximumMW;
{
    return (self.calibrated) ? mWatts[entries - 1] : 0;
}

- (float)minimumMW;
{
    return (self.calibrated) ? mWatts[0] : 0;
}

- (float)maximumV;
{
    return (self.calibrated) ? [self voltageForMW:mWatts[entries - 1]] : 0;
}

- (float)minimumV;
{
    return (self.calibrated) ? [self voltageForMW:mWatts[0]] : 0;
}

- (BOOL)twoNumbersInString:(const char *)string;
{
    char *strEnd1, *strEnd2;

    strtof(string, &strEnd1);
    if (strEnd1 == string) {
        return NO;
    }
    strtof(strEnd1, &strEnd2);
    if (strEnd1 == strEnd2) {
        return NO;
    }
    return YES;
}

- (float)voltageForMW:(float)targetMW;
{
    long midIndex, lowIndex, highIndex;
    float midMW, lowMW, highMW;

    if (!self.calibrated || entries == 0) {
        return 0;
    }
    lowIndex = 0;
    highIndex = entries - 1;
    lowMW = mWatts[lowIndex];
    highMW = mWatts[highIndex];
    if (targetMW < mWatts[lowIndex]) {
        return(volts[0]);
    }
    if (targetMW > mWatts[highIndex] * 1.001) {
        NSLog(@"LLPowerCalibrator: requested %f mW when %f is the maximum calibration", targetMW,  highMW);
        return(volts[highIndex]);
    }
    if (lowMW == targetMW)
        return volts[lowIndex];
    if (highMW == targetMW)
        return volts[highIndex];
    while (highIndex - lowIndex > 1) {
        midIndex = lowIndex + MAX(1, ((float)(highIndex - lowIndex) * (float)(targetMW - lowMW)) / (1 + (float)(highMW - lowMW)));
        midMW = mWatts[midIndex];
        if (midMW < targetMW) {
            lowIndex = midIndex;
            lowMW = mWatts[lowIndex];
        }
        else if (midMW > targetMW) {
            highIndex = midIndex;
            highMW = mWatts[highIndex];
        }
        else {
            return volts[midIndex];
        }
    }
    return volts[lowIndex] + (volts[highIndex] - volts[lowIndex]) * (targetMW - lowMW) / (highMW - lowMW);
}

@end
