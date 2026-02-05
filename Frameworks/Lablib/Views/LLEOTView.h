//
// LLEOTView.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLEOTView:NSView {

}

//@property long *colorMapping;
@property (strong) NSArray<NSColor *> *colorOrder;
@property long eotTypes;
@property long *eotData;

-(instancetype)init NS_UNAVAILABLE;
-(instancetype)initWithFrame:(NSRect)frame;

@end
