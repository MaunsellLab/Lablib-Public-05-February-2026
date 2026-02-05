//
// LLNullDataDevice.m
// Lablib
//
// Copyright 2005-2026 All rights reserved.
//

#import <Lablib/LLNullDataDevice.h>

#define kLLNullChannels     10
#define kLLNullAIPeriodMS   1
#define kLLNullAOPeriodMS   0.1
#define kLLNullDIPeriodMS   1

@implementation LLNullDataDevice

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        self.numDeviceAIChannels = self.numDeviceDIChannels = self.numDeviceAOChannels = kMaxChannels;
        self.devicePresent = YES;
        self.name = @"None";
        for (long c = 0; c < kLLNullChannels; c++) {
            [self.AIPeriodMS addObject:[NSNumber numberWithFloat:kLLNullAIPeriodMS]];
            [self.AOPeriodMS addObject:[NSNumber numberWithFloat:kLLNullAOPeriodMS]];
            [self.DIPeriodMS addObject:[NSNumber numberWithLong:kLLNullDIPeriodMS]];
        }
        self.services = kAllServices & ~kConfigure;
    }
    return self;
}

- (NSString *)name;
{
    return @"None";
}

@end
