//
//  PDSummaryController.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PD.h"
#import "PDStateSystem.h"

@interface PDSummaryController : LLScrollZoomWindow {

    double				accumulatedRunTimeS;
	BlockStatus			blockStatus;
	long				dayComputer;			// Count of trials with computer certification errors
	long				dayEOTs[kEOTTypes];
    long				dayEOTTotal;
    NPDictionary		*fontAttr;
    NPDictionary		*labelFontAttr;
    NPDictionary		*leftFontAttr;
	long 				lastEOTCode;
    double				lastStartTimeS;
    long				recentEOTs[kEOTTypes];
    long				recentEOTTotal;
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

- (NPDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
