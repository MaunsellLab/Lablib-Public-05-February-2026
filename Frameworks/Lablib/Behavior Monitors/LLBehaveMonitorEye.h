//
// LLBehaveMonitorEye.h
// Lablib
//
// Copyright 2020-2026 All rights reserved.
//

#ifndef LLBehaveMonitorEye_h
#define LLBehaveMonitorEye_h

#import <Foundation/Foundation.h>
#import <Lablib/LLBehaveMonitor.h>
#import <Lablib/LLBinocCalibrator.h>

@interface LLBehaveMonitorEye : LLBehaveMonitor {

}

@property (retain) LLBinocCalibrator *eyeCalibrator;
@property (retain) LLEyeWindow *fixWindow;

- (instancetype)init NS_UNAVAILABLE;
- (BOOL)inAnyWindow:(NSArray *)windowArray;
- (BOOL)inAnyWindow:(NSArray *)windowArray firstWindowIndex:(long *)pIndex;
- (BOOL)inWindow:(LLEyeWindow *)theWindow;
@end

#endif /* LLBehaveMonitorEye_h */
