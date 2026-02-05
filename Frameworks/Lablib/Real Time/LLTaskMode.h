//
// LLTaskMode.h
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLStandardDataEvents.h>

extern NSString *LLTaskModeChange;

@interface LLTaskMode : NSObject {

    BOOL        dataFileOpen;
    NSString    *key;
    long        mode;
}

@property BOOL dataFileOpen;
@property (getter=isEnding, readonly) BOOL ending;
@property (getter=isIdle, readonly) BOOL idle;
@property (getter=isStopping, readonly) BOOL stopping;
@property long mode;

- (void)setDefaults;

@end
