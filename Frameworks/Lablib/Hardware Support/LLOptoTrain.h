//
// LLOptoTrain.h
// Lablib
//
// Copyright 2008-2026. All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>

#define kLLOptoTrainEventDesc\
   {{"long", "preDelayMS", 1, offsetof(OptoTrainData, preDelayMS)},\
    {"long", "pulseDurMS", 1, offsetof(OptoTrainData, pulseDurMS)},\
    {"long", "pulsePeriodMS", 1, offsetof(OptoTrainData, pulsePeriodMS)},\
    {"float", "pulsePowerMW", 1, offsetof(OptoTrainData, pulsePowerMW)},\
    {"long", "rampUpMS", 1, offsetof(OptoTrainData, rampUpMS)},\
    {"long", "rampDownMS", 1, offsetof(OptoTrainData, rampDownMS)},\
    {"long", "trainDurMS", 1, offsetof(OptoTrainData, trainDurMS)},\
{nil}}

typedef struct {
    long preDelayMS;
    long pulseDurMS;
    long pulsePeriodMS;
    float pulsePowerMW;
    long rampUpMS;
    long rampDownMS;
    long trainDurMS;
} OptoTrainData;


@class LLTaskPlugIn;

@interface LLOptoTrain : NSWindowController <NSWindowDelegate, NSTextFieldDelegate>
{
}

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initForTask:(LLTaskPlugIn *)theTask;
- (OptoTrainData *)trainData;

@end
