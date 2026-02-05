//
// LLWindowController.m
// Lablib
//
// Copyright 2023-2026 All rights reserved.
//

#import <Lablib/LLWindowController.h>

@interface LLWindowController()

@property (retain, readonly) NSString *viewName;

@end

@implementation LLWindowController

#define kWindowFrameKey   [NSString stringWithFormat:@"%@WindowFrame", _viewName]
#define kWindowVisibleKey   [NSString stringWithFormat:@"%@WindowVisible", _viewName]

- (instancetype)initWithWindowNibName:(NSString *)nibName;
{
   if ((self = [super initWithWindowNibName:nibName]) != nil) {
        _viewName = nibName;
        [self setShouldCascadeWindows:NO];
        [self window];                            // Force the window to load now
    }
    return self;
}

- (void)setMaxContentSize:(NSSize)theSize;
{
    NSWindow *window = self.window;
    NSRect scrollFrameRect;
    scrollFrameRect.origin = NSMakePoint(0, 0);
    NSScroller *hScroller = self.scrollView.horizontalScroller;
    NSScroller *vScroller = self.scrollView.verticalScroller;
    scrollFrameRect.size = [NSScrollView frameSizeForContentSize:theSize
                                horizontalScrollerClass:[hScroller class] verticalScrollerClass:[vScroller class]
                                borderType:self.scrollView.borderType
                                controlSize:hScroller.controlSize scrollerStyle:hScroller.scrollerStyle];
    NSRect windowFrameRect = [NSWindow frameRectForContentRect:scrollFrameRect styleMask:window.styleMask];
    window.maxSize = windowFrameRect.size;
    NSRect frame = window.frame;
    if (window.maxSize.width < frame.size.width || window.maxSize.height < frame.size.height) {
        [window setFrame:NSMakeRect(frame.origin.x, frame.origin.y,
                                    MIN(window.maxSize.width, frame.size.width),
                                    MIN(window.maxSize.height, frame.size.height)) display:YES];
    }
}

// Subclasses must call this from within their -windowDidLoad method ([super windowDidLoad])

- (void)windowDidLoad;
{
    [super windowDidLoad];
    self.window.delegate = self;
    self.windowFrameAutosaveName = kWindowFrameKey;
    [self.window setFrameUsingName:kWindowFrameKey];                // needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kWindowVisibleKey]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }
}

// Delegate methods for the window
- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
    [[NSUserDefaults standardUserDefaults] setObject:@YES forKey:kWindowVisibleKey];
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:@NO forKey:kWindowVisibleKey];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;
}

@end
