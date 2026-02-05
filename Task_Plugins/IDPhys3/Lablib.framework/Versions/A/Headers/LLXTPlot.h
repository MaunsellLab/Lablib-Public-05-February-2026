/*
 *  LLXTPlot.h
 *  Lablib
 *  
 *  Protocol specifying required methods for XT plots
 *
 *  Created by John Maunsell on Fri Apr 18 2003.
 *  Copyright 2003-2023. All rights reserved.
 *
 */

#import <Lablib/LLViewScale.h>

@protocol LLXTPlot <NSObject>

- (void)clear;
- (void)setDurationS:(NSNumber *)durS;
- (void)setScale:(LLViewScale *)scaling;

@end
