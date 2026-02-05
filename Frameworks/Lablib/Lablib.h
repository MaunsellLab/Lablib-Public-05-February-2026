/*
 *  Lablib.h
 *  Lablib
 *
 *  Copyright 2003-2026. All rights reserved.
 *
 */

#define CHECK(LINE, EXPECTED) {\
	int rc = LINE;\
	if (rc != EXPECTED) {\
		fprintf(stderr, "%s line %d -- '%s': expected %d, got %d\n",\
			__FILE__, __LINE__, #LINE, EXPECTED, rc);\
		exit(1);\
	}\
}

#import <Lablib/NSString+ShellExecution.h>

#import <Lablib/LLBar.h>
#import <Lablib/LLBehaveMonitorController.h>
#import <Lablib/LLBehaveStates.h>
#import <Lablib/LLBinocCalibrator.h>
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLChoiceBias.h>
#import <Lablib/LLControlPanel.h>
#import <Lablib/LLDataDevice.h>
#import <Lablib/LLDataDoc.h>
#import <Lablib/LLDataEvent.h>
#import <Lablib/LLDataEventDef.h>
#import <Lablib/LLDataReader.h>
#import <Lablib/LLDataFileReader.h>
#import <Lablib/LLDataToColorTransformer.h>
#import <Lablib/LLDataUtil.h>
#import <Lablib/LLDigitalOut.h>
#import <Lablib/LLDiodeStimulus.h>
#import <Lablib/LLDisplays.h>
#import <Lablib/LLDisplayGrid.h>
#import <Lablib/LLDisplayPhysical.h>
#import <Lablib/LLDisplayUtilities.h>
#import <Lablib/LLDistribution.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLDotProbDist.h>
#import <Lablib/LLDrawable.h>
#import <Lablib/LLEOTHistoryView.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEyeCalibrator.h>
#import <Lablib/LLEyeWindow.h>
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLEyeXYView.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLFilterExp.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLForceToFrameTransformer.h>
#import <Lablib/LLGitController.h>
#import <Lablib/LLHistView.h>
#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLGETransformer.h>
#import <Lablib/LLHeatMapView.h>
#import <Lablib/LLInchToCMTransformer.h>
#import <Lablib/LLIntToTextTransformer.h>
#import <Lablib/LLIntervalMonitor.h>
#import <Lablib/LLLaserCalibrator.h>
#import <Lablib/LLMatlabController.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLMonitorController.h>
#import <Lablib/LLMultiplierTransformer.h>
#import <Lablib/LLNE500Pump.h>
#import <Lablib/LLNIDAQTask.h>
#import <Lablib/LLNoiseProfile.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLNullDataDevice.h>
#import <Lablib/LLNullStimulus.h>
#import <Lablib/LLNumberMatchTransformer.h>
#import <Lablib/LLNumberNonMatchTransformer.h>
#import <Lablib/LLObserverKeys.h>
#import <Lablib/LLOptoTrain.h>
#import <Lablib/LLPhotodiodeTest.h>
#import <Lablib/LLPlaid.h>
#import <Lablib/LLPlotAxes.h>
#import <Lablib/LLPlotColors.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLPluginController.h>
#import <Lablib/LLPointDist.h>
#import <Lablib/LLProgressIndicator.h>
#import <Lablib/LLPulseProfile.h>
#import <Lablib/LLPulseTrain.h>
#import <Lablib/LLPulseTrainDevice.h>
#import <Lablib/LLRandomDots.h>
#import <Lablib/LLRewardCompute.h>
#import <Lablib/LLRDKUniform.h>
#import <Lablib/LLRDKMixture.h>
#import <Lablib/LLRDKBand.h>
#import <Lablib/LLScrollZoomWindow.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLSmoothHist.h>
#import <Lablib/LLSockets.h>
#import <Lablib/LLSounds.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLStandardFileNames.h>
#import <Lablib/LLStairCase.h>
#import <Lablib/LLStateSystem.h>
#import <Lablib/LLStimTrainDevice.h>
#import <Lablib/LLStimulusTrain.h>
#import <Lablib/LLSummaryController.h>
#import <Lablib/LLSVDSolver.h>
#import <Lablib/LLSymbolView.h>
#import <Lablib/LLSynthDataDevice.h>
#import <Lablib/LLSynthSaccade.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTaskMode.h>
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLTaskStatus.h>
#import <Lablib/LLTaskStatusImageTransformer.h>
#import <Lablib/LLTaskStatusTitleTransformer.h>
#import <Lablib/LLTaskStatusTransformer.h>
#import <Lablib/LLText.h>
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLViewScale.h>
#import <Lablib/LLViewUtilities.h>
#import <Lablib/LLVisualStimController.h>
#import <Lablib/LLVisualStimParams.h>
#import <Lablib/LLVisualStimulus.h>
#import <Lablib/LLWindowController.h>
#import <Lablib/LLXTView.h>
