//
// LLOptoTrain.m
//
// Supports the generation of microstimulation trains using hardware devices.
// It is based on, but not subclassed from LLStimulusTrain, which was made to allow for optical stimulation
//
// Copyright 2025-2026. All rights reserved.

#import <Lablib/LLOptoTrain.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLTaskPlugIn.h>

#define kPulseDurMS         ([self.rampUpMS longValue] + [self.pulseDurMS longValue] + [self.rampDownMS longValue])
#define kInterPulseMS       ([self.pulsePeriodMS longValue] - kPulseDurMS)

typedef struct {
    NSString *name;
    id outlet;
    float defaultValue;
} BindingParams;


@interface LLOptoTrain()
{
    LLOptoTrain    *pulseTrain;
}

@property OptoTrainData optoTrainData;
@property (strong, nonatomic) NSNumber *preDelayMS;
@property (strong, nonatomic) NSNumber *pulseDurMS;
@property (strong, nonatomic) NSNumber *pulsePeriodMS;
@property (strong, nonatomic) NSNumber *rampUpMS;
@property (strong, nonatomic) NSNumber *rampDownMS;
@property (strong) NSString *taskPrefix;
@property (strong, nonatomic) NSNumber *trainDurMS;

@property IBOutlet NSTextField *preDelayMSField;
@property IBOutlet NSTextField *pulseDurMSField;
@property IBOutlet NSTextField *pulsePeriodMSField;
@property IBOutlet NSTextField *rampUpMSField;
@property IBOutlet NSTextField *rampDownMSField;
@property IBOutlet NSTextField *trainDescText;
@property IBOutlet NSTextField *trainDurMSField;

@end

@implementation LLOptoTrain

// We need to monitor changes to the dialog to make sure that the settings don't create a badly formulated
// train.

- (BOOL)control:(NSControl *)theControl textShouldEndEditing:(NSText *)fieldEditor;
{
    OptoTrainData tData = *[self trainData];
    long *values[] = {&tData.preDelayMS, &tData.pulseDurMS, &tData.pulsePeriodMS, &tData.rampDownMS, &tData.rampUpMS, &tData.trainDurMS};
    NSArray<NSControl *> *boundFields = [NSArray arrayWithObjects:_preDelayMSField, _pulseDurMSField,
                        _pulsePeriodMSField, _rampDownMSField, _rampUpMSField, _trainDurMSField, nil];
    
    long index = [boundFields indexOfObject:theControl];    // find which text field has been changed
    if (index == NSNotFound) {                              // unrecognized, no validation performed
        return YES;
    }
    *values[index] = (long)[fieldEditor.string integerValue];
    long pulseDurMS = tData.rampUpMS + tData.pulseDurMS + tData.rampDownMS;
    BOOL valid = YES;
    NSString *errorStr;
    if (tData.pulsePeriodMS < pulseDurMS) {
        errorStr = @"Pulse period must be equal or greater than the sum of the pulse duration and ramps.";
        valid = NO;
    }
    else if (tData.trainDurMS < pulseDurMS) {
        errorStr = @"Train duration must be equal or greater than the sum of the pulse duration and ramps.";
        valid = NO;
    }
    if (!valid) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLOptoTrain Parameter Error" informativeText:errorStr];
    }
    return valid;
}

- (instancetype)initForTask:(LLTaskPlugIn *)theTask;
{
    NSString *name;
    BindingParams bindings[] = {
        {@"preDelayMS", _preDelayMSField, 25},
        {@"pulseDurMS", _pulseDurMSField, 20},
        {@"pulsePeriodMS", _pulsePeriodMSField, 100},
        {@"rampDownMS", _rampDownMSField, 10},
        {@"rampUpMS", _rampUpMSField, 10},
        {@"trainDurMS", _trainDurMSField, 500},
        {nil, nil, 0.0}
    };

        if ((self = [super initWithWindowNibName:@"LLOptoTrain"])) {
        _taskPrefix = theTask.prefix;
        // Register default values
        NSMutableDictionary *registerDictionary = [[NSMutableDictionary alloc] init];
        for (long index = 0; ; index++) {
            if ((name = bindings[index].name) == nil) {
                break;
            }
            NSString *theKey = [LLTextUtil capitalize:name prefix:self.taskPrefix];
            [registerDictionary setValue:[NSNumber numberWithFloat:bindings[index].defaultValue] forKey:theKey];
        }
        NSUserDefaultsController *defaultsController = [NSUserDefaultsController sharedUserDefaultsController];
        [[defaultsController defaults] registerDefaults:registerDictionary];
        // Load our properties with the values saved in user defaults
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        _preDelayMS = [defaults objectForKey:[LLTextUtil capitalize:@"preDelayMS" prefix:self.taskPrefix]];
        _pulseDurMS = [defaults objectForKey:[LLTextUtil capitalize:@"pulseDurMS" prefix:self.taskPrefix]];
        _pulsePeriodMS = [defaults objectForKey:[LLTextUtil capitalize:@"pulsePeriodMS" prefix:self.taskPrefix]];
        _rampDownMS = [defaults objectForKey:[LLTextUtil capitalize:@"rampDownMS" prefix:self.taskPrefix]];
        _rampUpMS = [defaults objectForKey:[LLTextUtil capitalize:@"rampUpMS" prefix:self.taskPrefix]];
        _trainDurMS = [defaults objectForKey:[LLTextUtil capitalize:@"trainDurMS" prefix:self.taskPrefix]];
        [self window];
    }
    return self;
}

- (void)loadTrainDesc;
{
    if (kPulseDurMS == 0) {
        self.trainDescText.stringValue = @"No pulses will be delivered";
        return;
    }
    long numPulses = ([self.trainDurMS longValue] + kInterPulseMS) / [self.pulsePeriodMS longValue];
    long trainDurMS = numPulses * [self.pulsePeriodMS longValue] - kInterPulseMS;
    self.trainDescText.stringValue = [NSString stringWithFormat:@"%ld pulses spanning %ld ms", numPulses, trainDurMS];
}

// Our properties are bound to the dialog NSTextFields, so we have to take care of updating NSUserDefaults when they
// are changed by the user

- (void)setPreDelayMS:(NSNumber *)value {
    _preDelayMS = value;
    [[NSUserDefaults standardUserDefaults] setObject:value
                                forKey:[LLTextUtil capitalize:@"preDelayMS" prefix:self.taskPrefix]];
    [self loadTrainDesc];
}

- (void)setPulseDurMS:(NSNumber *)value {
    _pulseDurMS = value;
    [[NSUserDefaults standardUserDefaults] setObject:value
                                forKey:[LLTextUtil capitalize:@"pulseDurMS" prefix:self.taskPrefix]];
    [self loadTrainDesc];
}

- (void)setPulsePeriodMS:(NSNumber *)value {
    _pulsePeriodMS = value;
    [[NSUserDefaults standardUserDefaults] setObject:value
                                forKey:[LLTextUtil capitalize:@"pulsePeriodMS" prefix:self.taskPrefix]];
    [self loadTrainDesc];
}

- (void)setRampDownMS:(NSNumber *)value {
    _rampDownMS = value;
    [[NSUserDefaults standardUserDefaults] setObject:value
                                forKey:[LLTextUtil capitalize:@"rampDownMS" prefix:self.taskPrefix]];
    [self loadTrainDesc];
}

- (void)setRampUpMS:(NSNumber *)value {
    _rampUpMS = value;
    [[NSUserDefaults standardUserDefaults] setObject:value
                                forKey:[LLTextUtil capitalize:@"rampUpMS" prefix:self.taskPrefix]];
    [self loadTrainDesc];
}

- (void)setTrainDurMS:(NSNumber *)value {
    _trainDurMS = value;
    [[NSUserDefaults standardUserDefaults] setObject:value
                                forKey:[LLTextUtil capitalize:@"trainDurMS" prefix:self.taskPrefix]];
    [self loadTrainDesc];
}

- (OptoTrainData *)trainData;
{
    _optoTrainData.preDelayMS = [self.preDelayMS longValue];
    _optoTrainData.pulseDurMS = [self.pulseDurMS longValue];
    _optoTrainData.pulsePeriodMS = [self.pulsePeriodMS longValue];
    _optoTrainData.rampUpMS = [self.rampUpMS longValue];
    _optoTrainData.rampDownMS = [self.rampDownMS longValue];
    _optoTrainData.trainDurMS = [self.trainDurMS longValue];
    return &_optoTrainData;
}

- (void)windowDidLoad;
{
    [super windowDidLoad];
    [self loadTrainDesc];
}

@end
