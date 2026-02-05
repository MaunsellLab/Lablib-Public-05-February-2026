//
// LLSummaryController.h
// Lablib Framework
//
// Copyright 2021-2026 All rights reserved.
//

#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>
#import <Lablib/LLSymbolView.h>
#import <Lablib/LLSettingsController.h>

#define kMaxNumEOTDisplayed    6
#define kExtendedEOTTypes   (kEOTTypes + 1)

@interface LLSummaryController : NSWindowController<NSWindowDelegate> {
    
    double              accumulatedRunTimeS;
    long                dayComputer;            // Count of trials with computer certification errors
    long                dayEOTs[kMaxNumEOTDisplayed];
    long                dayEOTTotal;
    NSDictionary        *fontAttr;
    NSDictionary        *labelFontAttr;
    double              lastStartTimeS;
    NSDictionary        *leftFontAttr;
    BOOL                newTrial;
    long                taskMode;
    long                recentComputer;            // Count of trials with computer certification errors
    long                recentEOTs[kMaxNumEOTDisplayed];
    long                recentEOTTotal;

    IBOutlet            LLEOTView *dayPlot;
    IBOutlet            LLEOTHistoryView *eotHistory;
    IBOutlet            NSTableView *percentTable;
    IBOutlet            LLEOTView *recentPlot;
    IBOutlet            LLSymbolView *symbolView;
    IBOutlet            NSTableView *trialTable;
}

@property (strong, nonatomic) NSArray<NSColor *> *colorOrder;
@property (retain) NSArray<NSString *> *countsKeys;
@property (retain) NSArray<NSValue *>  *countsValues;
@property (nonatomic, retain) NSMutableArray<NSString *> *displayedEOTNames;
@property (nonatomic, assign) long numEOTDisplayed;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTask:(LLTaskPlugIn *)theTask;
- (void)readDayCounts;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (void)writeDayCounts;

@end
