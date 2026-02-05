//
//  LLControlPanel.h
//  Lablib
//
//  Created by John Maunsell on 12/27/04.
//  Copyright 2004-2023 All rights reserved.
//

@import AppKit;

extern NSString *LLTaskModeButtonKey;
extern NSString *LLJuiceButtonKey;
extern NSString *LLResetButtonKey;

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
- (void)setResetButtonEnabled:(long)state;
- (void)setTaskModeButtonEnabled:(long)state;
- (IBAction)doTaskMode:(id)sender;
- (IBAction)doJuice:(id)sender;
- (IBAction)doReset:(id)sender;

@end
