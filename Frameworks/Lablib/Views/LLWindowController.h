//
// LLWindowController.h
// Lablib
//
// Copyright 2023-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLWindowController : NSWindowController <NSWindowDelegate> {

}

@property (retain) IBOutlet NSScrollView *scrollView;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithWindowNibName:(NSString *)nibName;
- (void)setMaxContentSize:(NSSize)theSize;

@end
