/*
 *  LLDrawable.h
 *  Lablib
 *  
 *  Protocol specifying required methods for object that can draw themselves
 *
 *  Copyright 2003-2026. All rights reserved.
 *
 */

#import <AppKit/AppKit.h>

@protocol LLDrawable <NSObject>

- (void)draw;

@end	
