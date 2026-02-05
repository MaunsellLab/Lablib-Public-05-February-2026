
//
//  LLMatlabController
//  Lablib
//
//  Created by John Maunsell on 1/7/17.
//

#import <LablibMatlab.h>

typedef NS_ENUM(long, SubjectChangeType) {kSubjectReset, kSubjectPostAndReset, kSubjectDefault};

@class LLTaskPlugIn;

@interface LLMatlabController : NSObject {

    NSMutableDictionary *bundledEvents;
    NSMutableString     *bundledString;
    NSDateFormatter     *dateFormatter;
    NSFileManager       *fileManager;
    NSString            *matFileName;
    NSString            *matlabInitScriptCommand;
    NSString            *matlabScriptCommand;
    long                numEvents;
    long                subjectNumber;
    LLTaskPlugIn        *task;
    long                *trialEventCounts;
    long                trialNum;
    long                trialNumKey;
    long                trialStartEventCode;
    long                trialStartTime;
//@private
//    LLMatlabEngine      *engine;
}

@property (retain) NSLock *evalLock;
@property (retain) NSMutableArray *evalStringQueue;
@property (retain) NSThread *evalThread;
@property long initializedForSubject;
@property (readonly, copy) NSString *matlabFileName;
@property (readonly) BOOL matlabFileExists;
@property (retain) NSData *subjectData;
@property (retain) NSNumber *subjectTime;

- (void)activate:(LLTaskPlugIn *)plugin;
- (void)checkMatlabDataPath:(NSString *)dirName;
- (void)clearMatlabData:(NSWindow *)theWindow;
- (NSMutableString *)convertToMatlabString:(NSString *)eventString;
- (void)deactivate;
- (void)deferredSubjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (SubjectChangeType)doSubjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (void)evalString:(NSString *)theString;
- (instancetype)initWithMatFile:(NSString *)fileName subjectNumber:(long)number;
- (void)initWorkspace;
- (void)launchFinished;
- (BOOL)matlabCaughtUp;
- (void)processEventNamed:(NSString *)eventName eventData:(NSData *)data eventTime:(NSNumber *)time prefix:(NSString *)prefix;
- (void)processFileEventNamed:(NSString *)eventName eventData:(NSData *)data eventTime:(NSNumber *)time;
- (void)processTrialEventNamed:(NSString *)eventName eventData:(NSData *)data eventTime:(NSNumber *)time;
- (void)saveFigureAsPDF;
- (void)saveMatlabWorkspace;
- (void)subjectNumber:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
