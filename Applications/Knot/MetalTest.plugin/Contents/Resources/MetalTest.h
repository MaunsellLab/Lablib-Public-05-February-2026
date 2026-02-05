//
//  MetalTest.h
//  MetalTest
//
//  Created by John Maunsell on 12/23/04.
//  Copyright 2004-2020 All rights reserved.
//

#import "MTStimuli.h"

@interface MetalTest : LLTaskPlugIn {

    NSArray                 *topLevelObjects;
    
}

@property (strong) MTStimuli *stimuli;

extern MetalTest   *task;

@end
