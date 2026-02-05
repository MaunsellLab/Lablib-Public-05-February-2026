//
// LLControlPanel.m
// Lablib
//
// Copyright 2018-2026 All rights reserved.
//

#import <Lablib/LLControlPanel.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLTaskPlugIn.h>

#define kTextDeltaPix    30

NSImage *playButton;
NSImage *stopButton;
NSImage *stoppingButton;

@interface LLControlPanel()

@property IBOutlet NSButton *rewardButton;
@property NSImage           *purgeImage;
@property (retain, readonly) LLTaskPlugIn *task;

@end

@implementation LLControlPanel

- (void)displayFileName:(NSString *)fileName;
{
    if (fileName.length > 0) {
        [self displayText:[NSString stringWithFormat:@"Saving Data to %@", fileName]];
    }
    else {
        [self displayText:@""];
    }
}

- (void)displayText:(NSString *)text;
{
    NSRect frameRect = self.window.frame;
    
    if (text.length == 0 && (NSHeight(frameRect) != originalHeightPix)) {
        frameRect = NSInsetRect(frameRect, 0, kTextDeltaPix);
        frameRect = NSOffsetRect(frameRect, 0, kTextDeltaPix);
        [self.window setFrame:frameRect display:YES animate:YES];
    }
    else if (text.length > 0) {
        if (NSHeight(frameRect) == originalHeightPix) {
            frameRect = NSInsetRect(frameRect, 0, -kTextDeltaPix);
            frameRect = NSOffsetRect(frameRect, 0, -kTextDeltaPix);
            [self.window setFrame:frameRect display:YES animate:YES];
        }
        fileNameDisplay.stringValue = text;
    }
}

- (IBAction)doTaskMode:(id)sender;
{
    [_task doRunStop:self];
}

- (IBAction)doReward:(id)sender;
{
    [_task doReward:self];
}

- (IBAction)doReset:(id)sender;
{
    [_task doReset:self];
}

- (instancetype)initWithTask:(LLTaskPlugIn *)theTask;
{
    NSString *imagePath;
    
    if ((self = [super initWithWindowNibName:@"LLControlPanel"]) != nil) {
        _task = theTask;
        [self window];                                         // Force the window to load now
        originalHeightPix = self.window.frame.size.height;
        imagePath = [[NSBundle bundleForClass:[self class]] pathForResource:@"PlayButton" ofType:@"tif"];
        playButton = [[NSImage alloc] initWithContentsOfFile:imagePath];
        imagePath = [[NSBundle bundleForClass:[self class]] pathForResource:@"StopButton" ofType:@"tif"];
        stopButton = [[NSImage alloc] initWithContentsOfFile:imagePath];
        imagePath = [[NSBundle bundleForClass:[self class]] pathForResource:@"StoppingButton" ofType:@"tif"];
        stoppingButton = [[NSImage alloc] initWithContentsOfFile:imagePath];
        imagePath = [[NSBundle bundleForClass:[self class]] pathForResource:@"RedBackground" ofType:@"tif"];
        _purgeImage = [[NSImage alloc] initWithContentsOfFile:imagePath];
    }
    return self;
}

- (void)setPurgeMode:(BOOL)purgeMode;
{
    if (_purgeMode == purgeMode) {
        return;
    }
    _purgeMode = purgeMode;
    if (purgeMode) {
        _rewardButton.title = NSLocalizedString(@"Purge", @"Purge String");
        _rewardButton.image = self.purgeImage;
    }
    else {
        _rewardButton.title = NSLocalizedString(@"Juice", @"Juice String");
        _rewardButton.image = nil;
    }
}

- (void)setResetButtonEnabled:(long)state;
{
    if (state == YES || ![[NSUserDefaults standardUserDefaults] boolForKey:@"LLOverrideDialogLocks"])
    resetButton.enabled = state;
}

- (void)setTaskModeButtonEnabled:(long)state;
{
    dispatch_async(dispatch_get_main_queue(), ^{
        self->taskModeButton.enabled = state;
    });
}

- (void)setTaskMode:(long)newMode;
{
    dispatch_async(dispatch_get_main_queue(), ^{
        self->_taskMode = newMode;
        switch (self->_taskMode) {
        case kTaskRunning:
            [self->taskModeButton setTitle:NSLocalizedString(@"Stop", @"Stop")];
            [self->taskModeButton setToolTip:NSLocalizedString(@"Stop", @"Stop")];
            self->taskModeButton.image = stopButton;
            break;
        case kTaskStopping:
           [self->taskModeButton setTitle:NSLocalizedString(@"Stop", @"Stop")];
            [self->taskModeButton setToolTip:NSLocalizedString(@"Stop Now", @"Stop Now")];
            self->taskModeButton.image = stoppingButton;
            break;
        case kTaskIdle:
           [self->taskModeButton setTitle:NSLocalizedString(@"Run", @"Run")];
            [self->taskModeButton setToolTip:NSLocalizedString(@"Run", @"Run")];
            self->taskModeButton.image = playButton;
            break;
        default:
            break;
        }
    });
}

@end
