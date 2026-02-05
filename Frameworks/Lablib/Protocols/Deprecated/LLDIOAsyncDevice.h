/*
 *  LLDIOAsyncDevice.h
 *  Lablib
 *  
 *  Protocol specifying required methods for scanned digital input.
 *
 *  Created by John Maunsell on August 26, 2021
 *  Copyright 2021-2021. All rights reserved.
 */

@import AppKit;

@protocol LLDIOAsyncDevice <NSObject>

@property unsigned short digitalInputBits;
@property unsigned short digitalOutputBits;

- (unsigned short)digitalInputBits;
- (void)digitalOutputBits:(unsigned long)bits;
- (void)digitalOutputBitsOff:(unsigned long)bits;
- (void)digitalOutputBitsOn:(unsigned long)bits;

@end
