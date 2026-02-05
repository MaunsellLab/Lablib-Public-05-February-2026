/*
MTStimuli.h
*/

#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLIntervalMonitor.h>

@interface MTStimuli : NSObject <LLVisualStimOwner> {
}

@property (strong) LLIntervalMonitor *monitor;

@end
