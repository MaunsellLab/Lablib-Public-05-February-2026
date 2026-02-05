//
//  LLWindow.h
//  Lablib
//
//  Created by John Maunsell on 04/09/23.
//  Copyright 2023-2023 All rights reserved.
//

@import AppKit;

@interface LLWindow : NSWindowController <NSWindowDelegate> {

}

@property (retain) IBOutlet NSScrollView *scrollView;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithWindowNibName:(NSString *)nibName;
- (void)setMaxContentSize:(NSSize)theSize;

@end
