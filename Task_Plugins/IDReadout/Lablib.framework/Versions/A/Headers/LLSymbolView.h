//
//  LLSymbolView.h
//  Lablib
//
//  Created by John Maunsell on 8/16/17.
//

@import AppKit;
#import <Lablib/LLBehaveMonitorController.h>

typedef NS_ENUM(NSInteger, SymbolState) {kSymbolBlank, kSymbolOff, kSymbolOn};

@interface LLSymbolView : NSView  {
}

@property (nonatomic, assign) SymbolState leverState;
@property (nonatomic, assign) SymbolState lickState;
@property (nonatomic, assign) long numLED;

- (void)setVisualState:(SymbolState)visualState optoState:(SymbolState)optoState;
- (void)setVisualState:(SymbolState)visualState optoState0:(SymbolState)optoState0 optoState1:(SymbolState)optoState1;

@end
