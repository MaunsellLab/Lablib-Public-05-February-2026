//
// RFUtilities.m
// Fixate
//
// Copyright 2012-2026 Harvard Medical School. All rights reserved.
//

#import "RFUtilities.h"
#import "RF.h"

NSString *RFEyeToUseKey = @"RFEyeToUse";

@implementation RFUtilities

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:RFEyeToUseKey]) {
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
