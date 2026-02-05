//
//  LLEOTView.h
//  Lablib
//
//  Created by John Maunsell on Wed May 28 2003.
//  Copyright 2003-2023. All rights reserved.
//

@import AppKit;

@interface LLEOTView:NSView {

}

@property long *colorMapping;
@property long eotTypes;
@property long *eotData;

-(instancetype)init NS_UNAVAILABLE;
-(instancetype)initWithFrame:(NSRect)frame;

@end
