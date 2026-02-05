/*
 *  LLMonitor.h
 *  Lablib
 *  
 *  Protocol specifying required methods for object that can make reports
 *
 *  Copyright 2003-2026. All rights reserved.
 *
 */

#import <AppKit/AppKit.h>

#define kLLMonitorUpdated   @"LL Report Updated"

@protocol LLMonitor <NSObject>

@property (readonly, copy) NSString *IDString;
@property (getter=isConfigurable, readonly) BOOL configurable;
- (void)configure;
@property (readonly, copy) NSAttributedString *report;

@end
