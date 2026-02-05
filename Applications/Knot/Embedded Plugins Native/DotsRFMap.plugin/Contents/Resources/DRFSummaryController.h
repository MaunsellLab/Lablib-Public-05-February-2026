//
//  DRFSummaryController.h
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "DRF.h"
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

#define kNumEOTDisplayed    5           // number of trial end types displayed on line

@interface DRFSummaryController : LLScrollZoomWindow {

    double                accumulatedRunTimeS;
    long                dayComputer;            // Count of trials with computer certification errors
    long                dayEOTs[kEOTTypes];
    long                dayEOTTotal;
    NSDictionary        *fontAttr;
    NSDictionary        *labelFontAttr;
    NSDictionary        *leftFontAttr;
    double                lastStartTimeS;
    BOOL                newTrial;
    long                recentComputer;            // Count of trials with computer certification errors
    long                recentEOTs[kNumEOTDisplayed];
    long                recentEOTTotal;
    long                 taskMode;

    IBOutlet            LLEOTView *dayPlot;
    IBOutlet            LLEOTHistoryView *historyPlot;
    IBOutlet            NSTableView *percentTable;
    IBOutlet            LLEOTView *recentPlot;
    IBOutlet            NSTableView *trialTable;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
