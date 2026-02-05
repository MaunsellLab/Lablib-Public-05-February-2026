//
// LLBehaveMonitorKey.h
// Lablib
//
// Copyright 2020-2026 All rights reserved.
//

#ifndef LLBehaveMonitorKey_h
#define LLBehaveMonitorKey_h

#import <Foundation/Foundation.h>
#import <Lablib/LLBehaveMonitor.h>
#import <Lablib/LLEyeWindow.h>

@interface LLBehaveMonitorKey : LLBehaveMonitor {

}

- (BOOL)handleKeyDown:(unsigned short)keyCode;
- (BOOL)inAnyWindow:(NSArray *)windowArray;
- (BOOL)inAnyWindow:(NSArray *)windowArray firstWindowIndex:(long *)pIndex;
- (BOOL)inWindow:(LLEyeWindow *)theWindow;

@end

#endif /* LLBehaveMonitorKey_h */
