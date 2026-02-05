//
//  LLScrollZoomWindow.h
//  Lablib
//
//  Created by John Maunsell on 1/28/06.
//  Copyright 2006-2023 All rights reserved.
//

@import AppKit;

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
- (void)setWindowMaxSize;

@end
