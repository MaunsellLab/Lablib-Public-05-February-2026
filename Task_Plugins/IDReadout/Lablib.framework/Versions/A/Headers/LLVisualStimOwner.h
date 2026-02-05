/*
 *  LLVisualStimOwner.h
 *  Lablib
 *  
 *  Protocol specifying required methods for XT plots
 *
 *  Created by John Maunsell 2018.
 *  Copyright 2018-2023 All rights reserved.
 *
 */

@import AppKit;

@protocol LLVisualStimOwner <NSObject>

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
- (NSSize)windowSize;

@end
