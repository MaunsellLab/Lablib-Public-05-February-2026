//
//  IDSymbolView.h
//  IncDec
//
//  Created by John Maunsell on 8/16/17.
//
//

//#import <Cocoa/Cocoa.h>

typedef NS_ENUM(NSInteger, SymbolState) {kSymbolBlank, kSymbolOff, kSymbolOn};

@interface IDSymbolView : NSView  {
@private
    NSBezierPath        *arcPath;
    NSBezierPath        *bluePath;
    StimState           blueStimState;
    NSBezierPath        *downLever;
    NSBezierPath        *redPath;
    StimState           redStimState;
    NSBezierPath        *upLever;
}

@property (nonatomic, assign) SymbolState leverState;

- (void)setRedState:(SymbolState)redState blueState:(SymbolState)blueState;

@end
