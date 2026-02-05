//
// FTUtilities.m
// Fixate
//
// Copyright 2012-2026 Harvard Medical School. All rights reserved.
//

#import "FTUtilities.h"
#import "Fixate.h"

NSString *FTEyeToUseKey = @"FTEyeToUse";

@implementation FTUtilities

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:FTEyeToUseKey]) {
        case kUseLeftEye:
        default:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kRightEye]];
            break;
        case kUseBothEyes:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kLeftEye]] && 
            [window inWindowDeg:(task.currentEyesDeg)[kRightEye]];
            break;
    }
    return inWindow;
}

@end
