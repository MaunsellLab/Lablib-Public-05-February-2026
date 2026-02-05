//
// LLDataEvent.h
// Lablib
//
// Copyright 2018-2026 All rights reserved.
//


@interface LLDataEvent : NSObject

@property (retain) NSString *name;
@property (retain) NSData *data;
@property unsigned long time;
@property unsigned long trialTime;
@property unsigned long code;
@property unsigned long fileIndex;

@end
