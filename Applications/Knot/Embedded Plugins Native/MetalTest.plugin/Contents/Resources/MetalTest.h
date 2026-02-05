//
//  MetalTest.h
//  MetalTest
//
//  Copyright 2004-2024 All rights reserved.
//

#import <Lablib/LLTaskPlugIn.h>
#import "MTStimuli.h"

@interface MetalTest : LLTaskPlugIn {

    NSArray                 *topLevelObjects;
}

@property (strong) MTStimuli *stimuli;

extern MetalTest   *task;

@end
