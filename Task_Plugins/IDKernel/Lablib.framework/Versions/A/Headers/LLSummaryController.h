//
//  LLSummaryController.h
//  Lablib Framework
//
//  Copyright 2021-2023 All rights reserved.
//

#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>
#import <Lablib/LLSymbolView.h>

#define kNumEOTDisplayed    6
#define kExtendedEOTTypes   (kEOTTypes + 1)

@interface LLSummaryController : NSWindowController <NSWindowDelegate> {

    double				accumulatedRunTimeS;
	long				dayComputer;			// Count of trials with computer certification errors
	long				dayEOTs[kNumEOTDisplayed];
    long				dayEOTTotal;
    NSDictionary		*fontAttr;
    NSDictionary		*labelFontAttr;
    NSDictionary		*leftFontAttr;
    double				lastStartTimeS;
    BOOL				newTrial;
	long				recentComputer;			// Count of trials with computer certification errors
    long				recentEOTs[kNumEOTDisplayed];
    long				recentEOTTotal;
    long 				taskMode;

    IBOutlet			LLEOTView *dayPlot;
    IBOutlet			LLEOTHistoryView *eotHistory;
    IBOutlet			NSTableView *percentTable;
    IBOutlet			LLEOTView *recentPlot;
    IBOutlet            LLSymbolView *symbolView;
    IBOutlet			NSTableView *trialTable;
}

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithPrefix:(NSString *)taskPrefix;

@end
