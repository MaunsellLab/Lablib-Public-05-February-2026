//
// LLMatlabEngine.h
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//
//
//#import "LablibMatlab.h"
#import <AppKit/AppKit.h>
//#import <Lablib/LablibMatlab.h>

#define kBufferLength           4096
#define kLLMatlabDidLaunchKey   @"LLMatlabDidLaunch"

@interface LLMatlabEngine : NSWindowController {

    NSDictionary        *attrBlack;
    NSDictionary        *attrBlue;
    NSDictionary        *attrRed;
    IBOutlet NSTextView *consoleView;
    NSLock              *engineLock;
    char                outputBuffer[kBufferLength];
    NSArray             *topLevelObjects;
}

@property (retain) NSMutableArray *commandBuffer;
@property (retain) NSLock *launchLock;
@property (readonly) BOOL launching;
@property (retain) NSMutableArray *postBuffer;

- (void)addMatlabPathForApp;
- (void)addMatlabPathForPlugin:(NSString *)pluginName;
- (void)close;
- (NSString *)evalString:(NSString *)string;
- (NSString *)evalString:(NSString *)string postResult:(BOOL)post;
- (void)post:(NSAttributedString *)attrStr;

- (IBAction)clearData:(id)sender;
- (IBAction)windowFront:(id)sender;

@end
