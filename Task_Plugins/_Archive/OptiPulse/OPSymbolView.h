//
//  OPSymbolView.h
//  OptiPulse
//
//  Created by John Maunsell on 8/16/17.
//
//

//#import <Cocoa/Cocoa.h>

typedef NS_ENUM(NSInteger, StimState) {kStimBlank, kStimOff, kStimOn};

@interface OPSymbolView : NSView  {
@private
    NSBezierPath        *arcPath;
    NSBezierPath        *bluePath;
    StimState           blueStimState;
    NSBezierPath        *downLever;
    NSBezierPath        *redPath;
    StimState           redStimState;
    NSBezierPath        *upLever;
}

@property (nonatomic, assign) StimState leverState;

- (void)setRedState:(StimState)redState blueState:(StimState)blueState;

@end
