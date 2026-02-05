//
// LLScrollZoomWindow.h
// Lablib
//
// Copyright 2006-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLScrollZoomWindow : NSWindowController <NSWindowDelegate> {

    NSSize			baseMaxContentSize;
	NSString		*viewName;
	
	IBOutlet		NSScrollView *scrollView;
	IBOutlet		NSPopUpButton *zoomButton;
}

- (IBAction)changeZoom:(id)sender;
- (instancetype)initWithWindowNibName:(NSString *)nibName;
- (void)setBaseMaxContentSize:(NSSize)newSize;
- (void)setScaleFactor:(float)newFactor;
//- (void)setWindowMaxSize;

@end
