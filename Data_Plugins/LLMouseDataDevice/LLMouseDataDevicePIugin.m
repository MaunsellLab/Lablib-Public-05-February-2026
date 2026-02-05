//
// LLMouseDataDevicePIugin.m
// LLMouseDataDevice
//
// Copyright 2017-2026. All rights reserved.
//
// This is a dummy object that inherits from LLMouseDataDevice.  It is needed to avoid name 
// conflicts with LLMouseDataDevice, which exists in Lablib, a framework included in this project.

#import <Lablib/LLMouseDataDevicePIugin.h>

@implementation LLMouseDataDevicePIugin

+ (NSInteger)version;
{
	return kLLPluginVersion;
}

@end
