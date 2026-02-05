//
// LLSymbolView.h
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Lablib/LLBehaveMonitorController.h>

typedef NS_ENUM(NSInteger, SymbolState) {kSymbolBlank, kSymbolOff, kSymbolOn};

@interface LLSymbolView : NSView  {
}

@property (nonatomic, assign) SymbolState leverState;
@property (nonatomic, assign) SymbolState lickState;
@property (nonatomic, assign) long numLED;
@property (nonatomic, assign) SymbolState optoStimState;
@property (nonatomic, assign) SymbolState optoStimState2;
@property (nonatomic, assign) SymbolState visualStimState;

- (void)setOptoStimState:(SymbolState)optoState;
- (void)setOptoStimState2:(SymbolState)optoState;
- (void)setVisualStimState:(SymbolState)visualState;
- (void)setVisualStimState:(SymbolState)visualState optoStimState:(SymbolState)optoState;
- (void)setVisualStimState:(SymbolState)visualState optoStimState:(SymbolState)optoState0 optoStimState2:(SymbolState)optoState1;

@end
