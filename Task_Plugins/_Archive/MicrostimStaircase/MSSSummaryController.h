//
//  MSSSummaryController.h
//  Experiment
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSS.h"
#import "MSSStateSystem.h"

@interface MSSSummaryController : LLScrollZoomWindow {

    double				accumulatedRunTimeS;
	long				dayComputer;			// Count of trials with computer certification errors
	long				dayEOTs[kEOTTypes];
    long				dayEOTTotal;
    long 				eotCode;
    NSDictionary		*fontAttr;
    NSDictionary		*labelFontAttr;
    NSDictionary		*leftFontAttr;
	long 				lastEOTCode;
    double				lastStartTimeS;
	float				maxContrast;
	float				maxCurrent;
	float				minContrast;
	float				minCurrent;
    BOOL				newTrial;
	long				recentComputer;			// Count of trials with computer certification errors
    long				recentEOTs[kEOTTypes];
    long				recentEOTTotal;
	long				stimulusType;
    NSSize				staticWindowFrame;
    long 				taskMode;
	TrialDesc			trial;
	long				trialLimit;
	long				trialsDone;

    IBOutlet			LLEOTView *dayPlot;
    IBOutlet			LLEOTHistoryView *eotHistory;
    IBOutlet			NSTableView *percentTable;
    IBOutlet			LLEOTView *recentPlot;
    IBOutlet			NSTableView *trialTable;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (int)numberOfRowsInTableView:(NSTableView *)tableView;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
//- (void)positionZoomButton;
//- (void)setScaleFactor:(double)factor;
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
