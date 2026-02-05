//
// OMSummaryController.h
//
// Copyright 2006-2025 All rights reserved.
//

#import "OM.h"
#import <Lablib/LLSummaryController.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>
#import <Lablib/LLSymbolView.h>

@interface OMSummaryController : LLSummaryController {

//    double				accumulatedRunTimeS;
	BlockStatus			blockStatus;
//	long				dayComputer;			// Count of trials with computer certification errors
//	long				dayEOTs[kEOTTypes];
//    long				dayEOTTotal;
//    NSDictionary		*fontAttr;
//    NSDictionary		*labelFontAttr;
//    NSDictionary		*leftFontAttr;
	long 				lastEOTCode;
//    double				lastStartTimeS;
//    long				recentEOTs[kEOTTypes];
//    long				recentEOTTotal;
//    BOOL				newTrial;
//	long				recentComputer;			// Count of trials with computer certification errors
//    long 				taskMode;
	TrialDesc			trial;

//    IBOutlet			LLEOTView *dayPlot;
//    IBOutlet			LLEOTHistoryView *eotHistory;
//    IBOutlet			NSTableView *percentTable;
//    IBOutlet			LLEOTView *recentPlot;
//    IBOutlet            LLSymbolView *symbolView;
//    IBOutlet			NSTableView *trialTable;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
