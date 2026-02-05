//
//  IDNSummaryController.h
//
//  Copyright 2006-2024 All rights reserved.
//

#import "IDN.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

@interface IDNSummaryController : LLScrollZoomWindow {

    double				accumulatedRunTimeS;
	long				dayComputer;			// Count of trials with computer certification errors
	long				dayEOTs[kExtendedEOTTypes];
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
    IBOutlet			LLEOTHistoryView *historyPlot;
    IBOutlet			NSTableView *percentTable;
    IBOutlet			LLEOTView *recentPlot;
    IBOutlet			NSTableView *trialTable;
    
    @private
    long                numTrials[kNumTargets];
    long                numSelected[kNumTargets];
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
