//
// LLStaircase.h
// Lablib
//
// Copyright 2022-2026 JHRM. All rights reserved.
//

#import <AppKit/AppKit.h>

typedef struct StaircaseData {
    long    numTrials;
    float   step;
    float   value;
} StaircaseData;

#define kLLStaircaseEventDesc\
    {{"long",   "numTrials", 1, offsetof(StaircaseData, numTrials)},\
    {"float",   "step", 1, offsetof(StaircaseData, step)},\
    {"float",   "value", 1, offsetof(StaircaseData, value)},\
   {nil}}

@interface LLStaircase : NSObject {
}

@property float baseValue;
@property BOOL doFixedStartValue;
@property float fixedStartStep;
@property float limitValue;
@property float maxStep;                    // largest (starting) step (always positive)
@property float minStep;                    // smallest allowed step (always positive)
@property (retain, readonly) NSString *name;
@property long numReversals;
@property long numTrials;
@property long revBeforeStepChange;
@property float step;
@property float stepChangeFactor;
@property float value;

- (instancetype)initWithName:(NSString *)theName;
- (void)reset;
- (StaircaseData *)staircaseData;
- (void)updateWithEOT:(long)eotCode;

@end
