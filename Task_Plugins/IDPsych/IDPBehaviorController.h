//
// IDPBehaviorController.h
// IDPsych
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDP.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLStaircase.h>

#define kMaxRT 1000
typedef NS_ENUM (unsigned short, ValidTypes) {kValid = 0, kInValid, kValidTypes};

@interface IDPBehaviorController : LLScrollZoomWindow {
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
