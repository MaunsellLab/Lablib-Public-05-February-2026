//
//  LLGitController.h
//  Lablib
//
//  Created by John Maunsell on 12/3/17.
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
