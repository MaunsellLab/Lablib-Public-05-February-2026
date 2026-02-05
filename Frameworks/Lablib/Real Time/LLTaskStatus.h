//
// LLTaskStatus.h
//
// Copyright 2005-2026. All rights reserved.
//

#import <Lablib/LLStandardDataEvents.h>

@interface LLTaskStatus : NSObject {
}

@property BOOL dataFileOpen;
@property (getter=isEnding, readonly) BOOL ending;
@property (getter=isIdle, readonly) BOOL idle;
@property (getter=isStopping, readonly) BOOL stopping;
@property TaskMode mode;
@property (readonly) long status;

@end
