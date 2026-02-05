/*
RFMapStimuli.h
*/

#import "RF.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLDisplays.h>
#import <Lablib/LLBar.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLPlaid.h>
#import <Lablib/LLRandomDots.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLDisplayGrid.h>
#import <Lablib/LLObserverKeys.h>
#import <Lablib/LLIntervalMonitor.h>

#define kAngleStep                3
#define kCircleSteps            (360 / kAngleStep)

@interface RFMapStimuli : NSObject <LLVisualStimOwner> {

    LLBar               *bar;
    long                displayIndex;
    LLDisplays          *displays;
    LLRandomDots        *dots;
    LLRandomDots        *dots2;
    float               fixSizePix;
    BOOL                fixSpotOn;
    LLGabor             *gabor;
    NSArray             *keys;
    LLPlaid             *plaid;
    float               rotationCos[kCircleSteps];
    float               rotationSin[kCircleSteps];
    BOOL                stimVisible;
    BOOL                stopStimulus;
}

@property (nonatomic) RFBehavior behaviorMode;
@property NSRect boundingRect;
@property long hideCursorCount;
@property LLVisualStimulus *currentStimulus;
@property long displayMode;
@property BOOL doGrid;
@property BOOL doMouseGate;
@property (readonly, strong) LLFixTarget *fixSpot;
@property (readonly, strong) LLDisplayGrid *grid;
@property BOOL gridOn;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property NSPoint mouseLocationDeg;
@property (strong) NSArray *observerKeyArray;
@property (strong) LLObserverKeys *observerKeys;
@property BOOL stimSequenceUnderway;
@property Rect shieldRect;
@property BOOL shuttingDown;
@property long stimFrame;
@property RFStimulus stimType;
@property BOOL stimulusOn;

- (void)advanceBarColor;
- (void)changeSize:(float)factor;
- (void)changeWidth:(float)factor;
- (void)doStimSettings;
- (void)flashScreen:(BOOL)state;
- (void)initializeStimuli;
- (BOOL)mouseDown:(NSEvent *)theEvent;
- (BOOL)mouseDragged:(NSEvent *)theEvent;
- (BOOL)mouseUp:(NSEvent *)theEvent;
- (void)releaseStimuli;
- (void)rotate:(float)deltaDeg;
- (void)setFixSpot:(BOOL)state;

@end
