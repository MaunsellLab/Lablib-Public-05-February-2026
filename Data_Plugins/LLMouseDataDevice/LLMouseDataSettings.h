//
// LLMouseDataSettings.h
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//

@import AppKit;

#define kLLMouseADChannels                8
#define kLLMouseButtonBitsKey           @"LLMouseButtonBits"
#define kLLMouseGainKey                 @"LLMouseGain"
#define LLMouseXBitsKey                 @"LLMouseXBits"
#define LLMouseYBitsKey                 @"LLMouseYBits"

@interface LLMouseDataSettings : NSWindowController {
}

- (IBAction)changeButtonBits:(id)sender;
- (IBAction)changeMouseGain:(id)sender;
- (IBAction)changeMouseXBits:(id)sender;
- (IBAction)changeMouseYBits:(id)sender;
- (IBAction)ok:(id)sender;

- (void)enableMatrix:(NSMatrix *)matrix bitPattern:(short)bits;
- (short)getBitPatternFromMatrix:(NSMatrix *)matrix;
- (void)runPanel;
- (void)setMatrixStates:(NSMatrix *)matrix bitPattern:(short)bits;
- (void)validateChannels;

@end
