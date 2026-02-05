/*
 *  LLDistribution.h
 *  Lablib
 *  
 *  Protocol specifying required methods for a statistical distribution
 *
 *  Copyright 2004-2026. All rights reserved.
 *
 */

#import <AppKit/AppKit.h>

typedef NS_ENUM(unsigned int, LLErrorBarType) {kStandardError, kConfidence95};

#define kConfidence68        kStandardError
#define k68ErrorCriterion    ((1.0 - 0.6826) / 2.0)

@protocol LLDistribution

- (void)addValue:(double)value;
- (void)clear;
@property (readonly) double lowerError;
@property (readonly) double mean;
@property (readonly) double n;
@property (readonly) double se;
- (void)setErrorType:(long)errorType;
@property (readonly) double std;
- (void)subtractValue:(double)value;
@property (readonly) double upperError;
@property (readonly) double var;

@end
