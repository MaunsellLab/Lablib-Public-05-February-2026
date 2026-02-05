//
//  PDSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDSaccadeState.h"
#import "PDDigitalOut.h"
#import "PDUtilities.h"

@implementation PDSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	[digitalOut outputEvent:kSaccadeDigitOutCode withData:(kSaccadeDigitOutCode+1)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"PDSaccade";
}

- (LLState *)nextState;
{	
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
    // Not during too fast or reaction time window
    // There is a slight distinction between "isSaccadeEarly" and "iSaccadeTooFast"
    if (isSaccadeEarly) {
        eotCode = kEOTBroke;
        brokeDuringStim = YES;
        if ([PDUtilities inWindow:respWindow]) {
            incompleteCode = kEarly;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
        if ([LLSystemUtil timeIsPast:expireTime]) {
            incompleteCode = kBreak;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
    }
    if (isSaccadeTooFast) {
        eotCode = kEOTBroke;
        brokeDuringStim = YES;
        if ([PDUtilities inWindow:respWindow]) {
            incompleteCode = kTooFast;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
        if ([LLSystemUtil timeIsPast:expireTime]) {
            incompleteCode = kBreak;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
    }
    if (isSaccadeWrong) {
        if ([PDUtilities inWindow:respWindow]) {
            if ([PDUtilities inWindow:respWindow]) {
                eotCode = kEOTWrong;
                return [[task stateSystem] stateNamed:@"PDEndtrial"];
            }
        }
        if ([LLSystemUtil timeIsPast:expireTime]) {
            eotCode = kEOTBroke;
            incompleteCode = kBreak;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
    }
    if (!isSaccadeEarly && !isSaccadeTooFast && !isSaccadeWrong) {
        if ([PDUtilities inWindow:respWindow]) {
            eotCode = kEOTCorrect;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
        if ([LLSystemUtil timeIsPast:expireTime]) {
            eotCode = kEOTBroke;
            incompleteCode = kMisdirected;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
    }
//	if (eotCode == kEOTBroke) {                             // got here by leaving fixWindow early
//		if ([PDUtilities inWindow:respWindow]) {
//            eotCode = kEOTWrong;
// 			return [[task stateSystem] stateNamed:@"PDEndtrial"];
//        }
//		if ([LLSystemUtil timeIsPast:expireTime]) {
//			eotCode = kEOTBroke;
//			brokeDuringStim = YES;
//			return [[task stateSystem] stateNamed:@"PDEndtrial"];
//		}
//	}
//	else {
//        if ([PDUtilities inWindow:respWindow]) {
//            eotCode = kEOTCorrect;
//            return [[task stateSystem] stateNamed:@"PDEndtrial"];
//        }
//    }
//    
//    if ([LLSystemUtil timeIsPast:expireTime]) {
//        eotCode = kEOTBroke;
//        incompleteCode = kMisdirected;
//        return [[task stateSystem] stateNamed:@"PDEndtrial"];
//    }
    
    return nil;
}

@end
