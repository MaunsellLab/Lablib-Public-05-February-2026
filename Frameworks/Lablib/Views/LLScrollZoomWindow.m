//
// LLScrollZoomWindow.m
// Lablib
//
// Copyright 2006-2026 All rights reserved.
//

#import <Lablib/LLScrollZoomWindow.h>

NSString *windowVisibleKey = @"WindowVisible";
NSString *windowZoomKey = @"WindowZoom";

@implementation LLScrollZoomWindow

- (IBAction)changeZoom:(id)sender;
{
    long zoomValue;
    
    zoomValue = [[sender selectedCell] tag];
    [self setScaleFactor:zoomValue / 100.0];
    [[NSUserDefaults standardUserDefaults] setObject:@((int)zoomValue)
                forKey:[NSString stringWithFormat:@"%@%@", viewName, windowZoomKey]];
}

- (instancetype)initWithWindowNibName:(NSString *)nibName;
{
   if ((self = [super initWithWindowNibName:nibName]) != nil) {
        viewName = nibName;
        [self setShouldCascadeWindows:NO];
        [self window];                            // Force the window to load now
    }
    return self;
}

- (void) positionZoomButton;
{
    NSRect scrollerRect, buttonRect;
    
    scrollerRect = scrollView.horizontalScroller.frame;
    scrollerRect.size.width = scrollView.frame.size.width - scrollerRect.size.height - 8;
    NSDivideRect(scrollerRect, &buttonRect, &scrollerRect, 60.0, NSMaxXEdge);
    scrollView.horizontalScroller.frame = scrollerRect;
    [scrollView.horizontalScroller setNeedsDisplay:YES];
    buttonRect.origin.y += buttonRect.size.height;                // Offset because the clipRect is flipped
    buttonRect.origin = [self.window.contentView convertPoint:buttonRect.origin fromView:scrollView];
    zoomButton.frame = NSInsetRect(buttonRect, 1.0, 1.0);
    [zoomButton setNeedsDisplay:YES];
}

- (void)setBaseMaxContentSize:(NSSize)newSize;
{
    baseMaxContentSize = newSize;
    [self setWindowMaxSize];
}

- (void)setScaleFactor:(float)newFactor;
{
    float delta, scaleFactor;
  
    scaleFactor = (baseMaxContentSize.width / scrollView.contentView.bounds.size.width) /
            (baseMaxContentSize.width / scrollView.contentView.frame.size.width);
    if (scaleFactor != newFactor) {
        delta = newFactor / scaleFactor;
        [scrollView.contentView scaleUnitSquareToSize:NSMakeSize(delta, delta)];
        [self positionZoomButton];
        [scrollView display];
        [self setWindowMaxSize];
    }
}

// Limit the maximum size of the window.  Make it smaller if it is currently too large
- (void)setWindowMaxSize;
{
    if ([NSThread isMainThread]) {
        [self setWindowMaxSizeDoer];
    }
    else {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self setWindowMaxSizeDoer];
        });
    }
}

- (void)setWindowMaxSizeDoer;
{
    NSWindow *window;
    NSRect frame;
    __block NSSize maxContentSize;
    __block float scaleFactor;
    __block NSScroller *hScroller, *vScroller;
    __block NSRect scrollFrameRect, windowFrameRect;

    window = self.window;
    scrollFrameRect.origin = NSMakePoint(0, 0);
    scaleFactor = (baseMaxContentSize.width / scrollView.contentView.bounds.size.width) /
                        (baseMaxContentSize.width / scrollView.contentView.frame.size.width);
    maxContentSize.width = baseMaxContentSize.width * scaleFactor;
    maxContentSize.height = baseMaxContentSize.height * scaleFactor;
    hScroller = scrollView.horizontalScroller;
    vScroller = scrollView.verticalScroller;
    scrollFrameRect.size = [NSScrollView frameSizeForContentSize:maxContentSize
                                         horizontalScrollerClass:[hScroller class] verticalScrollerClass:[vScroller class]
                                                      borderType:scrollView.borderType
                                                     controlSize:hScroller.controlSize scrollerStyle:hScroller.scrollerStyle];
    windowFrameRect = [NSWindow frameRectForContentRect:scrollFrameRect styleMask:window.styleMask];
    window.maxSize = windowFrameRect.size;
    frame = window.frame;
    if (window.maxSize.width < frame.size.width || window.maxSize.height < frame.size.height) {
        [window setFrame:NSMakeRect(frame.origin.x, frame.origin.y,
                                    MIN(window.maxSize.width, frame.size.width),
                                    MIN(window.maxSize.height, frame.size.height)) display:YES];
    }
}

// Subclasses must call this from within their -windowDidLoad method ([super windowDidLoad])
- (void)windowDidLoad;
{
    long index, defaultZoom;
    NSRect maxScrollRect;
    NSScroller *hScroller, *vScroller;
    
    [super windowDidLoad];
    self.windowFrameAutosaveName = viewName;
    self.window.delegate = self;
    maxScrollRect = [NSWindow contentRectForFrameRect:
        NSMakeRect(0, 0, self.window.maxSize.width, self.window.maxSize.height)
        styleMask:self.window.styleMask];
    hScroller = scrollView.horizontalScroller;
    vScroller = scrollView.verticalScroller;
    baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size
                                horizontalScrollerClass:[hScroller class] verticalScrollerClass:[vScroller class]
                                borderType:scrollView.borderType
                                controlSize:hScroller.controlSize scrollerStyle:hScroller.scrollerStyle];
    [zoomButton.cell setBordered:NO];
    [zoomButton.cell setBezeled:YES];
    zoomButton.cell.font = [NSFont labelFontOfSize:10.0];
    defaultZoom = [[NSUserDefaults standardUserDefaults]
                                        integerForKey:[NSString stringWithFormat:@"%@%@", viewName, windowZoomKey]];
    if (defaultZoom <= 0) {
        defaultZoom = 100;
    }
    for (index = 0; index < zoomButton.itemArray.count; index++) {
        if ([zoomButton itemAtIndex:index].tag == defaultZoom) {
            [zoomButton selectItemAtIndex:index];
            break;
        }
    }
    if (defaultZoom != 100.0) {
        [self setScaleFactor:defaultZoom / 100.0];
    }
    [self positionZoomButton];                                // position zoom must be after visible
    [self.window setFrameUsingName:viewName];                // needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults]  boolForKey:[NSString
                                                            stringWithFormat:@"%@%@", viewName, windowVisibleKey]]) {
        [self.window makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    }
}

// Delegate methods for the window
- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
    [[NSUserDefaults standardUserDefaults]  setObject:@YES forKey:[NSString stringWithFormat:@"%@%@",
                                                                                    viewName, windowVisibleKey]];
}

// We use a delegate method to detect when the window has resized, and 
// adjust the postion of the zoom button when it does.

- (void) windowDidResize:(NSNotification *)aNotification;
{
    [self positionZoomButton];
}

- (BOOL) windowShouldClose:(NSNotification *)aNotification;
{
    [self.window orderOut:self];
    [[NSUserDefaults standardUserDefaults]  setObject:@NO
                                        forKey:[NSString stringWithFormat:@"%@%@", viewName, windowVisibleKey]];
    [NSApp addWindowsItem:self.window title:self.window.title filename:NO];
    return NO;
}

@end
