/*
 *  LLXTPlot.h
 *  Lablib
 *  
 *  Protocol specifying required methods for XT plots
 *
 *  Copyright 2003-2026. All rights reserved.
 *
 */

#import <Lablib/LLViewScale.h>

@protocol LLXTPlot <NSObject>

- (void)clear;
- (void)setDurationS:(NSNumber *)durS;
- (void)setScale:(LLViewScale *)scaling;

@end
