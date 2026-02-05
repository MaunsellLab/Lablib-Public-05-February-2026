//
//  MSSummaryController.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MS.h"
//#import "MSStateSystem.h"

@interface MSSummaryController : LLScrollZoomWindow {

    double				accumulatedRunTimeS;
	BlockStatus			blockStatus;
	long				dayComputer;			// Count of trials with computer certification errors
	long				dayEOTs[kEOTTypes];
    long				dayEOTTotal;
    long                dayMisdirected;
    NSDictionary		*fontAttr;
    NSDictionary		*labelFontAttr;
    NSDictionary		*leftFontAttr;
	long 				lastEOTCode;
    double				lastStartTimeS;
    long				recentEOTs[kEOTTypes];
    long				recentEOTTotal;
    long                recentMisdirected;
    long                incompleteCode;
    BOOL				newTrial;
	long				recentComputer;			// Count of trials with computer certification errors
	StimParams			stimParams;
    long 				taskMode;
	TrialDesc			trial;

    IBOutlet			LLEOTView *dayPlot;
    IBOutlet			LLEOTHistoryView *eotHistory;
    IBOutlet			NSTableView *percentTable;
    IBOutlet			LLEOTView *recentPlot;
    IBOutlet			NSTableView *trialTable;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
