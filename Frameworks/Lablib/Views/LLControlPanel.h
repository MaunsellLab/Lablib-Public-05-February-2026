//
// LLControlPanel.h
// Lablib
//
// Copyright 2004-2026 All rights reserved.
//

#import <AppKit/AppKit.h>
@class LLTaskPlugIn;

@interface LLControlPanel : NSWindowController <NSWindowDelegate> {

    IBOutlet NSTextField    *fileNameDisplay;
    long                    originalHeightPix;
    IBOutlet NSButton       *resetButton;
    IBOutlet NSButton       *taskModeButton;
}

@property (nonatomic) long taskMode;
@property (nonatomic) BOOL purgeMode;

- (void)displayFileName:(NSString *)fileName;
- (void)displayText:(NSString *)text;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTask:(LLTaskPlugIn *)theTask;
- (void)setResetButtonEnabled:(long)state;
- (void)setTaskModeButtonEnabled:(long)state;
- (IBAction)doTaskMode:(id)sender;
- (IBAction)doReward:(id)sender;
- (IBAction)doReset:(id)sender;

@end
