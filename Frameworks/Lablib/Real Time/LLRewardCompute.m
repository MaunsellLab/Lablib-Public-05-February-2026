//
// LLRewardComp.m
// Lablib
//
// Copyright 2018-2026 All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Lablib/LLRewardCompute.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLSystemUtil.h>

typedef struct {
    NSString *name;
    id outlet;
    id defaultValue;
} BindingParams;

@interface LLRewardCompute()

@property (assign) long preStimMaxMS;
@property (assign) long preStimMinMS;
@property (retain, readonly) NSString *taskPrefix;
@property (assign) long reactMS;
@property (assign) long tooFastMS;
@property (retain) NSArray *topLevelObjects;

@property (retain) IBOutlet NSWindow *dialogWindow;
@property (retain) IBOutlet NSTextField *consecAddPCField;
@property (retain) IBOutlet NSTextField *consecRewardsField;
@property (retain) IBOutlet NSTextField *consecRewardPCField;
@property (retain) IBOutlet NSTextField *randomBonusField;
@property (retain) IBOutlet NSTextField *rewardBaseField;
@property (retain) IBOutlet NSTextField *rewardJitterPCField;
@property (retain) IBOutlet NSTextField *rewardMaxField;
@property (retain) IBOutlet NSTextField *rewardMinField;
@property (retain) IBOutlet NSTextField *reactTimeFactorField;
@property (retain) IBOutlet NSTextField *reactTimeLabel;
@property (retain) IBOutlet NSTextField *rewardReportText;
@property (retain) IBOutlet NSTextField *trialTimeFactorField;
@property (retain) IBOutlet NSTextField *trialTimeLabel;

@end

@implementation LLRewardCompute

- (float)adjustFor:(float)value minValue:(float)minValue maxValue:(float)maxValue factor:(float)factor
                                                                                    invert:(BOOL)invert;
{
    float adjust = 1.0;
    if (value >= 0 && maxValue > minValue) {
        value = MAX(MIN(value, maxValue), minValue);    // ensure that value is within range
        float normValue = (value - minValue) / (maxValue - minValue);
        if (invert) {
            normValue = 1.0 - normValue;
        }
        float a = 2.0 - 4.0 / (factor + 1.0);
        float b = 2.0 / (factor + 1.0);
        adjust = a * normValue + b;
    }
    return adjust;
}

- (LLReward)computeRewardForEOT:(long)eotCode reactTime:(long)reactTime trialTime:(long)trialTime;
{
    return [self computeRewardForEOT:eotCode reactTime:reactTime trialTime:trialTime multiplier:1];
}

- (LLReward)computeRewardForEOT:(long)eotCode reactTime:(long)reactTime trialTime:(long)trialTime 
                                                                                multiplier:(float)mult;
{
    LLReward theReward;

    if (eotCode == kEOTCorrect) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        _numConsecRewards++;
        theReward.size = self.rewardBase;
        if (self.rewardJitterPC > 0) {
            theReward.size += (rand() % (2 * self.rewardJitterPC) - self.rewardJitterPC) / 100.0 * theReward.size;
            theReward.size = MAX(0.0, theReward.size);
        }
        theReward.size *= [self adjustFor:trialTime minValue:self.preStimMinMS maxValue:self.preStimMaxMS
                                      factor:self.trialTimeFactor invert:NO];
        theReward.size *= [self adjustFor:reactTime minValue:self.tooFastMS maxValue:self.reactMS
                                      factor:self.reactTimeFactor invert:YES];
        theReward.size += MAX(0, self.numConsecRewards - 1) * self.rewardBase *
                        [defaults floatForKey:[LLTextUtil capitalize:@"consecAddPC" prefix:self.taskPrefix]] / 100.0;
        theReward.size *= mult;
        theReward.size = MAX(self.rewardMin, MIN(self.rewardMax, theReward.size));
        float consecBonusPC = [defaults floatForKey:[LLTextUtil capitalize:@"consecRewardPC" prefix:self.taskPrefix]];
        theReward.count = (self.numConsecRewards < self.consecRewards) ? 1 : 2;
        float randomRewardRate = [defaults floatForKey:[LLTextUtil capitalize:@"randomBonus" prefix:self.taskPrefix]];
        if (theReward.count == 1 && randomRewardRate > 0) {
            if ((rand() % 1000) / 1000.0 < randomRewardRate) {
                theReward.count = 2;
            }
        }
        theReward.bonusSize = (theReward.count - 1) * theReward.size * consecBonusPC / 100.0;
    }
    else {
        theReward.size = theReward.bonusSize = theReward.count = _numConsecRewards = 0;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        int precision = theReward.size < 10;
        if (theReward.count == 1) {
            self.rewardReportText.stringValue = [NSString stringWithFormat:@"Last reward %.*f", precision,
                                                 theReward.size];
        }
        else if (theReward.count == 2) {
            self.rewardReportText.stringValue = [NSString stringWithFormat:@"Last reward %.*f + %.*f", precision,
                                                 theReward.size, precision, theReward.bonusSize];
        }
    });
    return theReward;
}

- (void)doBindings;
{
    NSString *name;
    BindingParams bindings[] = {
        {@"consecAddPC", _consecAddPCField, [NSNumber numberWithLong:0]},
        {@"consecRewardPC", _consecRewardPCField, [NSNumber numberWithLong:100]},
        {@"consecRewards", _consecRewardsField, [NSNumber numberWithLong:1000]},
        {@"randomBonus", _randomBonusField, [NSNumber numberWithFloat:0.0]},
        {@"rewardJitterPC", _rewardJitterPCField, [NSNumber numberWithLong:10]},
        {@"reactTimeFactor", _reactTimeFactorField, [NSNumber numberWithLong:1]},
        {@"reactTimeLabel", _reactTimeLabel, @"Uninitialized"},
        {@"rewardBase", _rewardBaseField, [NSNumber numberWithLong:1]},
        {@"rewardMax", _rewardMaxField, [NSNumber numberWithLong:100]},
        {@"rewardMin", _rewardMinField, [NSNumber numberWithLong:25]},
        {@"trialTimeFactor", _trialTimeFactorField, [NSNumber numberWithLong:1]},
        {@"trialTimeLabel", _trialTimeLabel, @"Uninitialized"},
        {nil, nil, nil}
    };
    
    NSUserDefaultsController *defaultsController = [NSUserDefaultsController sharedUserDefaultsController];
    NSDictionary *optionsDict =
                        [NSDictionary dictionaryWithObjectsAndKeys:@YES, NSValidatesImmediatelyBindingOption, nil];
    // register defaults
    NSMutableDictionary *registerDictionary = [[NSMutableDictionary alloc] init];
    for (long index = 0; ; index++) {
        if ((name = bindings[index].name) == nil) {
            break;
        }
        NSString *theKey = [LLTextUtil capitalize:name prefix:self.taskPrefix];
        [registerDictionary setValue:bindings[index].defaultValue forKey:theKey];
    }
    [[defaultsController defaults] registerDefaults:registerDictionary];
    // set bindings
    for (long index = 0; ; index++) {
        if ((name = bindings[index].name) == nil) {
            break;
        }
        NSString *theKey = [LLTextUtil capitalize:name prefix:self.taskPrefix];
        [bindings[index].outlet bind:@"value" toObject:defaultsController
                withKeyPath:[NSString stringWithFormat:@"values.%@", theKey] options:optionsDict];
        [self bind:name toObject:defaultsController withKeyPath:[NSString stringWithFormat:@"values.%@", theKey]
                options:(@{NSContinuouslyUpdatesValueBindingOption:@YES})];
    }
    // bind the external keys
    NSArray *otherKeys = [NSArray arrayWithObjects:@"tooFastMS", @"reactMS", @"preStimMaxMS", @"preStimMinMS", nil];
    for (name in otherKeys) {
        NSString *theKey = [LLTextUtil capitalize:name prefix:self.taskPrefix];
        id theObject = [[NSUserDefaults standardUserDefaults] objectForKey:theKey];
        if (theObject == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLRewardCompute" informativeText:
             [NSString stringWithFormat:@"Failed to find default for %@ for plugin %@.",
              theKey, self.taskPrefix]  terminateAfter:YES];
        }
        [self bind:name toObject:defaultsController withKeyPath:[NSString stringWithFormat:@"values.%@", theKey]
                options:(@{NSContinuouslyUpdatesValueBindingOption:@YES})];
    }

    // Set up to observe the values that affect the display text in the dialog
    NSArray *observeValues = [NSArray arrayWithObjects:@"reactTimeFactor", @"tooFastMS", @"reactMS",
                              @"trialTimeFactor", @"preStimMaxMS", @"preStimMinMS", nil];
    for (NSString *observeValue in observeValues) {
        NSString *theKey = [LLTextUtil capitalize:observeValue prefix:self.taskPrefix];
        [defaultsController addObserver:self forKeyPath:[NSString stringWithFormat:@"values.%@", theKey]
               options:NSKeyValueObservingOptionNew context:nil];
    }
}

- (void)doSettingsDialog;
{
    [self.dialogWindow makeKeyAndOrderFront:self];
}

- (instancetype)initWithPrefix:(NSString *)prefix;
{
    NSArray *theArray;

    if ((self = [super init]) != nil) {
        _taskPrefix = prefix;
        _numConsecRewards = 0;
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLRewardCompute" owner:self topLevelObjects:&theArray];
        _topLevelObjects = theArray;
        [self doBindings];
        [self makeLabels];
    }
    return self;
}

- (void)makeLabels;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    float minTimeFactor = [self adjustFor:0.0 minValue:0.0 maxValue:1.0 factor:_trialTimeFactor invert:NO];
    float maxTimeFactor = [self adjustFor:1.0 minValue:0.0 maxValue:1.0 factor:_trialTimeFactor invert:NO];
    [defaults setObject:[NSString stringWithFormat:@"Trial time factors (%ld-%ld ms) %.2f-%.2f",
                 self.preStimMinMS, self.preStimMaxMS, minTimeFactor, maxTimeFactor]
                 forKey:[LLTextUtil capitalize:@"trialTimeLabel" prefix:self.taskPrefix]];
    float minReactFactor = [self adjustFor:0.0 minValue:0.0 maxValue:1.0 factor:_reactTimeFactor invert:YES];
    float maxReactFactor = [self adjustFor:1.0 minValue:0.0 maxValue:1.0 factor:_reactTimeFactor invert:YES];
    [defaults setObject:[NSString stringWithFormat:@"React time factors (%ld-%ld ms) %.2f-%.2f",
                 self.tooFastMS, self.reactMS, minReactFactor, maxReactFactor]
                 forKey:[LLTextUtil capitalize:@"reactTimeLabel" prefix:self.taskPrefix]];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    [self makeLabels];                      // we're only observing things that require changes to our labels
}

@end
