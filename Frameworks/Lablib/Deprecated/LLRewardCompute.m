//
//  LLRewardCompute.m
//  Lablib
//
//  Created by John Maunsell on 9/23/18.
//

@import AppKit;
#import <Lablib/LLRewardCompute.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLTextUtil.h>

#define kConsecReward       @"consecReward"
#define kJitterPC           @"rewardJitterPC"
#define kReactTimeFactor    @"rewardReactTimeFactor"
#define kRewardUL           @"rewardUL"
#define kTrialTimeFactor    @"rewardTrialTimeFactor"

@implementation LLRewardCompute

- (float)adjustFor:(long)value maxKey:(NSString *)maxKey minKey:(NSString *)minKey factorKey:(NSString *)factorKey
                                                                                    invert:(BOOL)invert;
{
    float maxValue, minValue, minFactor, maxFactor, logFactor, adjust;

    maxValue = [[NSUserDefaults standardUserDefaults] floatForKey:self.keysDict[maxKey]];
    minValue = [[NSUserDefaults standardUserDefaults] floatForKey:self.keysDict[minKey]];
    if (maxValue > minValue && value >= minValue && value <= maxValue) {
        logFactor = log([[NSUserDefaults standardUserDefaults] floatForKey:factorKey]);
        minFactor = logFactor * -0.5;
        maxFactor = logFactor * 0.5;
        adjust = exp(minFactor + (maxFactor - minFactor) * (value - minValue) / (maxValue - minValue));
        if (invert) {
            adjust = 1.0 / adjust;
        }
    }
    else {
        adjust = 1.0;
    }
    return adjust;
}

- (float)baseReward;
{
    return [[NSUserDefaults standardUserDefaults] floatForKey:self.rewardKey];
}

- (NSString *)bindTextField:(NSTextField *)theField toKey:(NSString *)key defaultValue:(float)theDefault;
{
    NSString *theKey = [LLTextUtil capitalize:key prefix:_prefix];

    [[NSUserDefaults standardUserDefaults] registerDefaults:[NSDictionary
                                    dictionaryWithObject:[NSNumber numberWithFloat:theDefault] forKey:theKey]];
    [theField bind:@"value" toObject:[NSUserDefaultsController sharedUserDefaultsController]
            withKeyPath:[NSString stringWithFormat:@"values.%@", theKey]
            options:[NSDictionary dictionaryWithObjectsAndKeys:@YES, NSValidatesImmediatelyBindingOption, nil]];
    return theKey;
}

- (LLReward)computeRewardForEOT:(long)eotCode;
{
    return [self computeRewardForEOT:eotCode reactTime:-1 trialTime:-1];
}

- (LLReward)computeRewardForEOT:(long)eotCode reactTime:(long)reactTime;
{
    return [self computeRewardForEOT:eotCode reactTime:reactTime trialTime:-1];
}

- (LLReward)computeRewardForEOT:(long)eotCode trialTime:(long)trialTime;
{
    return [self computeRewardForEOT:eotCode reactTime:-1 trialTime:trialTime];
}

- (LLReward)computeRewardForEOT:(long)eotCode reactTime:(long)reactTime trialTime:(long)trialTime;
{
    long jitterPC;
    LLReward theReward;

    if (eotCode == kEOTCorrect) {
        if (++self.consecutiveCorrect >= [[NSUserDefaults standardUserDefaults] floatForKey:self.consecRewardKey]) {
            theReward.count = 2;
        }
        else {
            theReward.count = 1;
        }
        theReward.size = [[NSUserDefaults standardUserDefaults] floatForKey:self.rewardKey];
        jitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:self.jitterPCKey];
        if (jitterPC > 0) {
            theReward.size += (rand() % (2 * jitterPC) - jitterPC) / 100.0 * theReward.size;
            theReward.size = MAX(0.0, theReward.size);
        }
        if (self.doTrialTime && trialTime > 0) {
            theReward.size *= [self adjustFor:trialTime maxKey:kLLTrialTimeMax minKey:kLLTrialTimeMin
                                      factorKey:self.trialTimeFactorKey invert:NO];
        }
        if (self.doReactTime && reactTime > 0) {
            theReward.size *= [self adjustFor:reactTime maxKey:kLLReactTimeMax minKey:kLLReactTimeMin
                                      factorKey:self.reactTimeFactorKey invert:YES];
        }
   }
    else {
        theReward.size = theReward.count = self.consecutiveCorrect = 0;
    }
    return theReward;
}

- (void)dealloc;
{
    if (_doTrialTime) {
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _trialTimeFactorKey]];
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _keysDict[kLLTrialTimeMax]]];
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _keysDict[kLLTrialTimeMin]]];
    }
    if (_doReactTime) {
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _reactTimeFactorKey]];
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _keysDict[kLLReactTimeMax]]];
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _keysDict[kLLReactTimeMin]]];
    }
}

- (void)doSettingsDialog;
{
    [self.dialogWindow makeKeyAndOrderFront:self];
}

// We'll need to save a copy of theKeys so we have the keys for retrieving the values we need later on

- (instancetype)initWithPrefix:(NSString *)thePrefix andKeys:(NSDictionary *)pluginKeys;
{
    NSArray *theArray;
    NSString *ourKey;

    if ((self = [super init]) != nil) {
        _consecutiveCorrect = 0;
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLRewardCompute" owner:self topLevelObjects:&theArray];
        _topLevelObjects = theArray;
        _prefix = thePrefix;
        _keysDict = [NSMutableDictionary dictionaryWithObjectsAndKeys:[NSNull null], kLLReactTimeMax,
                     [NSNull null], kLLReactTimeMin, [NSNull null], kLLTrialTimeMax,
                     [NSNull null], kLLTrialTimeMin, nil];

        // Use the prefix to make keys to bind values in NSUserDefaults to the dialog entries.  These entries
        // should not be replicated in any plugin dialogs, so we don't worry about coordinating with such entry keys.

        _rewardKey = [self bindTextField:_rewardTextField toKey:kRewardUL defaultValue:1.0];
        _jitterPCKey = [self bindTextField:_jitterPCTextField toKey:kJitterPC defaultValue:0.0];
        _consecRewardKey = [self bindTextField:_consecRewardTextField toKey:kConsecReward defaultValue:100];
        _reactTimeFactorKey = [self bindTextField:_reactTimeFactorTextField toKey:kReactTimeFactor defaultValue:1.0];
        _trialTimeFactorKey = [self bindTextField:_trialTimeFactorTextField toKey:kTrialTimeFactor defaultValue:1.0];

        // Then use the dictionary argument to get keys to other values that we need to compute reward

        for (ourKey in pluginKeys) {
            if (_keysDict[ourKey] == nil) {                       // unknown key
                continue;
            }
            _keysDict[ourKey] = pluginKeys[ourKey];              // get the plugin's key for one of our keys
        }

        // Check for missing keys and disable factors as needed.

       _doTrialTime = ([_keysDict[kLLTrialTimeMax] class] != [NSNull class] &&
                        [_keysDict[kLLTrialTimeMin] class] != [NSNull class]);
        if (_doTrialTime) {
            [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                   forKeyPath:[NSString stringWithFormat:@"values.%@", _trialTimeFactorKey]
                   options:NSKeyValueObservingOptionNew context:nil];
           [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                  forKeyPath:[NSString stringWithFormat:@"values.%@", _keysDict[kLLTrialTimeMax]]
                  options:NSKeyValueObservingOptionNew context:nil];
            [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                  forKeyPath:[NSString stringWithFormat:@"values.%@", _keysDict[kLLTrialTimeMin]]
                  options:NSKeyValueObservingOptionNew context:nil];
        }
        else {
            [[NSUserDefaults standardUserDefaults] setFloat:1.0 forKey:_trialTimeFactorKey];
            [_trialTimeFactorTextField setEnabled:NO];
        }
        _doReactTime = ([_keysDict[kLLReactTimeMax] class] != [NSNull class] &&
                        [_keysDict[kLLReactTimeMin] class] != [NSNull class]);
        if (_doReactTime) {
            [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _reactTimeFactorKey]
                    options:NSKeyValueObservingOptionNew context:nil];
            [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _keysDict[kLLReactTimeMax]]
                    options:NSKeyValueObservingOptionNew context:nil];
            [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                    forKeyPath:[NSString stringWithFormat:@"values.%@", _keysDict[kLLReactTimeMin]]
                    options:NSKeyValueObservingOptionNew context:nil];
        }
        else {
            [[NSUserDefaults standardUserDefaults] setFloat:1.0 forKey:_reactTimeFactorKey];
            [_reactTimeFactorTextField setEnabled:NO];
        }
        [self makeLabels];
    }
    return self;
}

__attribute__((annotate("returns_localized_nsstring")))
static inline NSString *localizationNotNeeded(NSString *s) {
    return s;
}

- (void)makeLabels;
{
    float trialFact, trialMax, trialMin, reactFact, reactMax, reactMin;

    if (self.doTrialTime) {
        trialFact = sqrt([[NSUserDefaults standardUserDefaults] floatForKey:self.trialTimeFactorKey]);
        trialMax = [[NSUserDefaults standardUserDefaults] floatForKey:self.keysDict[kLLTrialTimeMax]];
        trialMin = [[NSUserDefaults standardUserDefaults] floatForKey:self.keysDict[kLLTrialTimeMin]];
        self.trialTimeLabel.stringValue = [NSString stringWithFormat:@"Trial: min %.0f (%.1f); max %.0f (%.1f)",
                                           trialMin, 1.0 / trialFact, trialMax, trialFact];
    }
    else {
        self.trialTimeLabel.stringValue = localizationNotNeeded(@"Max/Min keys for trial time not provided");
    }
    if (self.doReactTime) {
        reactFact = sqrt([[NSUserDefaults standardUserDefaults] floatForKey:self.reactTimeFactorKey]);
        reactMax = [[NSUserDefaults standardUserDefaults] floatForKey:self.keysDict[kLLReactTimeMax]];
        reactMin = [[NSUserDefaults standardUserDefaults] floatForKey:self.keysDict[kLLReactTimeMin]];
        self.reactTimeLabel.stringValue = [NSString stringWithFormat:@"React: min %.0f (%.1f); max %.0f (%.1f)",
                                           reactMin, reactFact, reactMax, 1.0 / reactFact];
    }
    else {
        self.reactTimeLabel.stringValue = localizationNotNeeded(@"Max/Min keys for react time not provided");
    }
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    [self makeLabels];                      // we're only observing things that change our labels
}

- (void)unbindAll;
{
    NSEnumerator *enumerator;
    NSString *key;
    NSArray *keys = [NSArray arrayWithObjects:kRewardUL, kJitterPC, kTrialTimeFactor, kReactTimeFactor, nil];

    enumerator = [keys objectEnumerator];
    while ((key = [enumerator nextObject]) != nil) {
        [self unbind:key];
    }
}

@end
