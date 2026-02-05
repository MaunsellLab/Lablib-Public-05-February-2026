//
//  LLTaskMode.h
//  Experiment
//
//  Created by John Maunsell on Tue Sep 16 2003.
//  Copyright 2003-2023. All rights reserved.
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
