//
// LLSymbolView.m
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//

#import <Lablib/LLSymbolView.h>

#define kDrawFrameS     0.025
#define kNumFrames      8

@interface LLSymbolView()

@property NSBezierPath *arcPath;
@property NSTimer *drawTimer;
@property long imageIndex;
@property NSMutableArray *leverImages;
@property NSMutableArray *lickImages;
@property NSBezierPath *optoPath0;
@property NSBezierPath *optoPath1;
@property NSBezierPath *visualPath;
@property NSLock *timerLock;

@end

@implementation LLSymbolView

- (void)drawArc:(BehaveType)type;
{
    switch (type) {
        case kLever:
            if (self.leverState != kSymbolBlank) {
                [[NSColor colorWithRed:0.85 green:0.85 blue:0.85 alpha:1] set];
                [self.arcPath fill];
                [[NSColor colorWithRed:0.0 green:0.0 blue:0.0 alpha:1] set];
                ((NSBezierPath *)self.leverImages[self.imageIndex]).lineWidth = 2.0;
                [self.leverImages[self.imageIndex] stroke];
            }
            break;
        case kLick:
            if (self.lickState != kSymbolBlank) {
                [[NSColor colorWithRed:9.0 green:0.8 blue:0.8 alpha:1] set];
                [self.arcPath fill];
                [[NSColor colorWithRed:0.8 green:0.2 blue:0.2 alpha:1] set];
                ((NSBezierPath *)self.lickImages[self.imageIndex]).lineWidth = 2.0;
                [self.lickImages[self.imageIndex] stroke];
            }
            break;
        case kEye:
        case kKeyboard:
        case kJoystick:
        default:
            break;
    }
}

- (void)drawImage:(NSTimer *)timer
{
    [self.timerLock lock];
    if (self.imageIndex > 0) {
        self.imageIndex--;
        [self setNeedsDisplay:YES];
    }
    if (self.imageIndex <= 0) {
        [timer invalidate];
        self.drawTimer = nil;
    }
    [self.timerLock unlock];
}

- (void)drawRect:(NSRect)dirtyRect;
{
    NSColor *visColor = [NSColor colorWithCalibratedRed:0.7 green:0.7 blue:0.7 alpha:1];
    NSColor *optoColor = [NSColor colorWithCalibratedRed:0.3 green:0.2 blue:1.0 alpha:1];
    
    [self drawStim:self.visualPath state:self.visualStimState color:visColor];
    [self drawStim:self.optoPath0 state:self.optoStimState color:optoColor];
    if (self.numLED > 1) {
        [self drawStim:self.optoPath1 state:self.optoStimState2 color:optoColor];
    }
    [self drawArc:kLick];
    [self drawArc:kLever];
}

- (void)drawStim:(NSBezierPath *)path state:(SymbolState)state color:(NSColor *)theColor;
{
    if (state == kSymbolBlank) {
        return;
    }
    if (state == kSymbolOn) {
        [theColor set];
        [path fill];
        [[NSColor blackColor] set];
        path.lineWidth = 0.5;
        [path stroke];
    }
    if (state == kSymbolOff) {
        [theColor set];
        path.lineWidth = 1.0;
        [path stroke];
    }
}

- (instancetype)initWithFrame:(NSRect)frame;
{
    if ((self = [super initWithFrame:frame]) != nil) {
        _optoStimState = _visualStimState = _leverState = _lickState = kSymbolBlank;
        _numLED = 1;
        [self makeSymbols];
        _imageIndex = 0;
        _timerLock = [[NSLock alloc] init];
    }
    return self;
}

// Make the symbols to draw
- (void)makeSymbols
{
    NSRect theRect = self.bounds;
    theRect = NSInsetRect(theRect, 1, 1);
    theRect.size.width = theRect.size.height;
    if (_numLED == 1) {
        _optoPath0 = [[NSBezierPath alloc] init];
        [_optoPath0 appendBezierPathWithOvalInRect:theRect];
    }
    else {
        _optoPath1 = [[NSBezierPath alloc] init];
        [_optoPath1 appendBezierPathWithOvalInRect:theRect];
        theRect.origin.x += theRect.size.width * 1.25;
        _optoPath0 = [[NSBezierPath alloc] init];
        [_optoPath0 appendBezierPathWithOvalInRect:theRect];

    }
    theRect.origin.x += theRect.size.width * 1.25;
    _visualPath = [[NSBezierPath alloc] init];
    [_visualPath appendBezierPathWithOvalInRect:theRect];

    theRect.origin.x += theRect.size.width * 1.25;
    NSPoint arcCenter = NSMakePoint(theRect.origin.x, NSMaxY(theRect));
    _arcPath = [[NSBezierPath alloc] init];
    [_arcPath moveToPoint:arcCenter];
    double angleDeg = 45.0;
    [_arcPath appendBezierPathWithArcWithCenter:arcCenter radius:theRect.size.width
                                                                startAngle:-angleDeg endAngle:0.0];
    [_arcPath closePath];
    
    _lickImages = [[NSMutableArray alloc] init];
    for (long index = 0; index < kNumFrames; index++) {
        NSBezierPath *thePath = [[NSBezierPath alloc] init];
        [thePath moveToPoint:arcCenter];
        double theAngleRad = (angleDeg * index / (kNumFrames - 1.0)) / 90.0 * M_PI_2;
        [thePath relativeLineToPoint:NSMakePoint(theRect.size.width * cos(theAngleRad),
                                                   -theRect.size.width * sin(theAngleRad))];
        [_lickImages addObject:thePath];
    }
    _leverImages = [[NSMutableArray alloc] init];               // invert to animate lever in the other direction
    for (long index = 0; index < kNumFrames; index++) {
        [_leverImages addObject:_lickImages[kNumFrames - index - 1]];
    }
}

// The response state is kSymbolOff for lever, so we animate (slow) the kSymbolOn to make the kSymbolOff more visible
- (void)setLeverState:(SymbolState)theState;
{
    _lickState = kSymbolBlank;
    if (_leverState != theState) {
        _leverState = theState;
        switch (theState) {
            case kSymbolOn:
                [self.timerLock lock];
                if (self.drawTimer == nil) {
                    self.drawTimer = [NSTimer timerWithTimeInterval:kDrawFrameS target:self
                        selector:@selector(drawImage:) userInfo:nil repeats:YES];
                    [[NSRunLoop mainRunLoop] addTimer:self.drawTimer forMode:NSDefaultRunLoopMode];
                }
                [self.timerLock unlock];
                break;
            case kSymbolOff:
                [self.timerLock lock];
                if (self.drawTimer != nil) {
                    [self.drawTimer invalidate];
                    self.drawTimer = nil;
                }
                self.imageIndex = kNumFrames - 1;
                [self.timerLock unlock];
                [self setNeedsDisplay:YES];
                break;
            case kSymbolBlank:
            default:
                [self setNeedsDisplay:YES];
                break;
        }
    }
}

// The response state is kSymbolOn for licks, so we animate (slow) the kSymbolOff to make the kSymbolOn more visible

- (void)setLickState:(SymbolState)theState;
{
    _leverState = kSymbolBlank;
    if (_lickState != theState) {
        _lickState = theState;
        switch (theState) {
            case kSymbolOn:
                [self.timerLock lock];
                if (self.drawTimer != nil) {
                    [self.drawTimer invalidate];
                    self.drawTimer = nil;
                }
                self.imageIndex = kNumFrames - 1;
                [self.timerLock unlock];
                [self setNeedsDisplay:YES];
                break;
            case kSymbolOff:
                [self.timerLock lock];
                if (self.drawTimer == nil) {
                    self.drawTimer = [NSTimer timerWithTimeInterval:kDrawFrameS target:self
                        selector:@selector(drawImage:) userInfo:nil repeats:YES];
                    [[NSRunLoop mainRunLoop] addTimer:self.drawTimer forMode:NSDefaultRunLoopMode];
                }
                [self.timerLock unlock];
                break;
            case kSymbolBlank:
            default:
                [self setNeedsDisplay:YES];
                break;
        }
    }
}

- (void)setNumLED:(long)newNumLED;
{
    _numLED = MAX(1, MIN(newNumLED, 2));
    [self makeSymbols];
}

- (void)setOptoStimState:(SymbolState)optoState;
{
    _optoStimState = optoState;
    self.needsDisplay = YES;
}

- (void)setOptoStimState2:(SymbolState)optoState;
{
    _optoStimState2 = optoState;
    self.needsDisplay = YES;
}

- (void)setVisualStimState:(SymbolState)visualState optoStimState:(SymbolState)optoState;
{
    _visualStimState = visualState;
    _optoStimState = optoState;
    self.needsDisplay = YES;
}

- (void)setVisualStimState:(SymbolState)visualState;
{
    _visualStimState = visualState;
    self.needsDisplay = YES;
}

- (void)setVisualStimState:(SymbolState)visualState optoStimState:(SymbolState)optoState
                                                        optoStimState2:(SymbolState)optoState2;
{
    _visualStimState = visualState;
    _optoStimState = optoState;
    _optoStimState2 = optoState2;
    self.needsDisplay = YES;
}

@end
