//
//  MTUtilities.m
//  MetalTest
//
//  Created by John Maunsell on 7/2/12.
//  Copyright (c) 2012 Harvard Medical School. All rights reserved.
//

#import "MTUtilities.h"
#include "MetalTest.h"

NSString *MTEyeToUseKey = @"MTEyeToUse";

typedef NS_ENUM(unsigned int, MTEyeToUse) {kUseLeftEye = 0, kUseRightEye, kUseBinocular};

@implementation MTUtilities

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:MTEyeToUseKey]) {
        case kUseLeftEye:
        default:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kRightEye]];
            break;
        case kUseBinocular:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kLeftEye]] && 
            [window inWindowDeg:(task.currentEyesDeg)[kRightEye]];
            break;
    }
    return inWindow;
}

@end
