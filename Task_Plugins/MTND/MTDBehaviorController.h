//
// MTDBehaviorController.h
// MTND
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTD.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLScrollZoomWindow.h>

#define kMaxRT				1000
#define kNumDPrimes         1

@interface MTDBehaviorController : LLScrollZoomWindow {
}

- (void)changeResponseTimeMS;
- (void)checkTimeParams;
- (void)makeTimeLabels;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
