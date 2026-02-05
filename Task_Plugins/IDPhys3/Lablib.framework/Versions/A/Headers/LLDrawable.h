/*
 *  LLDrawable.h
 *  Lablib
 *  
 *  Protocol specifying required methods for object that can draw themselves
 *
 *  Created by John Maunsell on Fri Apr 18 2003.
 *  Copyright 2003-2023. All rights reserved.
 *
 */

@import AppKit;

@protocol LLDrawable <NSObject>

- (void)draw;

@end	
