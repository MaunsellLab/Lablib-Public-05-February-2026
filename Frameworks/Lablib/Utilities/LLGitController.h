//
// LLGitController.h
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//

#ifndef LLGitController_h
#define LLGitController_h

#import <Lablib/LLTaskPlugIn.h>

@interface LLGitController : NSObject {

}

@property (retain) NSString *commandPreamble;

- (void)updateRepository:(LLTaskPlugIn *)task;

@end

#endif /* LLGitController_h */
