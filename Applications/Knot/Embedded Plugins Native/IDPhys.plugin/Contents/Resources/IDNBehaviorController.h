//
//  IDNBehaviorController.h
//  IDPhys
//
//  Copyright 2006-2024 All rights reserved.
//

#import "IDN.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLWindow.h>

#define kMaxRT 1000

@interface IDNBehaviorController : LLWindow {

@private
    NSMutableArray *trialHist[2][2][2];         // trial dec/inc; outcome correct/wrong; preceding dec/inc
    NSMutableArray *respByAbsCoh[kNumBases];
    NSMutableArray *respByRelCoh[kNumBases];
    double rtDist[kMaxRT];
}

- (instancetype)init;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
