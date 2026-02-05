/*
 *  LLMonitor.h
 *  Lablib
 *  
 *  Protocol specifying required methods for object that can make reports
 *
 *  Created by John Maunsell on Fri Apr 18 2003.
 *  Copyright 2003-2023. All rights reserved.
 *
 */

@import AppKit;

//extern NSString *LLMonitorUpdated;
#define kLLMonitorUpdated   @"LL Report Updated"

@protocol LLMonitor <NSObject>

@property (readonly, copy) NSString *IDString;
@property (getter=isConfigurable, readonly) BOOL configurable;
- (void)configure;
@property (readonly, copy) NSAttributedString *report;

@end
