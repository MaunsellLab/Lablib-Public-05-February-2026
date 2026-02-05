//
//  MTCSummaryController.h
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTC.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

@interface MTCSummaryController : LLScrollZoomWindow {

    double				accumulatedRunTimeS;
	long				dayComputer;			// Count of trials with computer certification errors
	long				dayEOTs[kNumEOTDisplayed];
    long				dayEOTTotal;
    NSDictionary		*fontAttr;
    NSDictionary		*labelFontAttr;
    NSDictionary		*leftFontAttr;
    double				lastStartTimeS;
    BOOL				newTrial;
    QuestResults        questArray[kNumLocations];
	long				recentComputer;			// Count of trials with computer certification errors
    long				recentEOTs[kNumEOTDisplayed];
    long				recentEOTTotal;
    long 				taskMode;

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
