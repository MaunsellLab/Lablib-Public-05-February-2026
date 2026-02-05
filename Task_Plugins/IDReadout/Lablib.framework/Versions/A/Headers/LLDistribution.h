/*
 *  LLDistribution.h
 *  Lablib
 *  
 *  Protocol specifying required methods for a statistical distribution
 *
 *  Created by John Maunsell on Fri Sep 24 2004.
 *  Copyright 2004-2023. All rights reserved.
 *
 */

@import AppKit;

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
