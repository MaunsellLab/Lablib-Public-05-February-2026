//
//  LLTaskStatus.h
//
//  Created by John Maunsell on Tue Sep 16 2003.
//  Copyright 2005-2023. All rights reserved.
//

#import <Lablib/LLStandardDataEvents.h>

@interface LLTaskStatus : NSObject {

    BOOL        dataFileOpen;
    long        mode;
}

@property BOOL dataFileOpen;
@property (getter=isEnding, readonly) BOOL ending;
@property (getter=isIdle, readonly) BOOL idle;
@property (getter=isStopping, readonly) BOOL stopping;
@property long mode;
@property (readonly) long status;

@end
