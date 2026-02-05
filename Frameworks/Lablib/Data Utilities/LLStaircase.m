//
// LLStaircase.m
// Lablib
//
// Copyright 2008-2026 JHRM. All rights reserved.
//

#import <Lablib/LLStaircase.h>
#import <Lablib/LLStandardDataEvents.h>

#define kSeqCorrectBeforeStep       3
#define kSeqWrongBeforeStep         1

@interface LLStaircase()

@end

@implementation LLStaircase
{
    long numSeqEOTOutcomes[2];
    long numSeqEOTBeforeStep[2];
}

- (instancetype)initWithName:(NSString *)theName;
{
    if ((self = [super init])) {
        _name = theName;
        _baseValue = 0;
        _limitValue = 100;
        _maxStep = 10;
        _minStep = 1;
        numSeqEOTBeforeStep[kEOTCorrect] = 3;
        numSeqEOTBeforeStep[kEOTWrong] = 1;
        _revBeforeStepChange = 3;
        _stepChangeFactor = 0.5;
        [self reset];
    }
    return self;
}

- (void)reset;
{
    _numTrials = _numReversals = 0;
    _fixedStartStep = MIN(_fixedStartStep, fabs(_limitValue - _baseValue));
    _step = self.maxStep;
    if (_limitValue >= _baseValue) {            // value increments from base
        if (_doFixedStartValue) {
            _value = MIN(_baseValue + _fixedStartStep, _limitValue);
        }
        else {
            _value = _baseValue + (_limitValue - _baseValue) * (float)rand() / (float)RAND_MAX;
        }
    }
    else {                                      // value decrements from base
        if (_doFixedStartValue) {
            _value = MAX(_baseValue - _fixedStartStep, _limitValue);
        }
        else {
            _value = _baseValue - (_baseValue - _limitValue) * (float)rand() / (float)RAND_MAX;
        }
    }
    numSeqEOTOutcomes[kEOTCorrect] = numSeqEOTOutcomes[kEOTWrong] = 0;
}

- (StaircaseData *)staircaseData;
{
    static StaircaseData data;
    
    data.numTrials = self.numTrials;
    data.step = self.step;
    data.value = self.value;
    return &data;
}

- (void)updateWithEOT:(long)eotCode;
{
    if (eotCode != kEOTCorrect && eotCode != kEOTWrong) {
        return;
    }
    long otherOutcome = 1 - eotCode;
    if (numSeqEOTOutcomes[otherOutcome] != 0) {                 // is this a reversal?
        if (++(_numReversals) >= self.revBeforeStepChange) {    // need a step size change?
            self.step = self.step * MIN(1, MAX(0, self.stepChangeFactor));
            self.step = MAX(self.step, fabs(self.minStep));
            self.numReversals = 0;
        }
    }
    // Regardless of whether it's a reversal, if we've ended a set, make a step if we hit enoughr reversals
    if ((++numSeqEOTOutcomes[eotCode] % numSeqEOTBeforeStep[eotCode]) == 0) {
        if (_limitValue >= _baseValue) {            // value increments from base
            self.value -= ((eotCode == kEOTCorrect) ? self.step : -self.step);
            self.value = MIN(MAX(self.value, self.baseValue), self.limitValue);
        }
        else {                                      // value decrenents from base
            self.value += ((eotCode == kEOTCorrect) ? self.step : -self.step);
            self.value = MIN(MAX(self.value, self.limitValue), self.baseValue);
        }
    }
    numSeqEOTOutcomes[otherOutcome] = 0;
    _numTrials++;
}

@end
