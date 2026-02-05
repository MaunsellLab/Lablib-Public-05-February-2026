//
//  LLBar.h
//
//  Created by John Maunsell on Sat Feb 15 2003.
//  Copyright 2018-2023 All rights reserved.
//

@import AppKit;
#import <Lablib/LLVisualStimulus.h>

@interface LLBar : LLVisualStimulus
{
}

@property (nonatomic) float orientationDeg;

- (instancetype) init NS_UNAVAILABLE;

@end

