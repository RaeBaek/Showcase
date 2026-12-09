//
//  MovieFiltersEditorBridge.m
//  Showcase
//

#import <CoreFoundation/CoreFoundation.h>
#import <React/RCTBridgeModule.h>

static NSString *const MovieFiltersEditorFinished = @"ShowcaseMovieFiltersEditorFinished";

@interface MovieFiltersEditorBridge : NSObject <RCTBridgeModule>
@end

@implementation MovieFiltersEditorBridge

RCT_EXPORT_MODULE()

+ (BOOL)requiresMainQueueSetup
{
    return NO;
}

RCT_EXPORT_METHOD(applyFilters:(NSString *)requestID
                  sortOrder:(NSString *)sortOrder
                  ratedSevenOrHigher:(NSNumber *)ratedSevenOrHigher)
{
    if (![requestID isKindOfClass:[NSString class]] ||
        ![sortOrder isKindOfClass:[NSString class]] ||
        ![ratedSevenOrHigher isKindOfClass:[NSNumber class]] ||
        CFGetTypeID((__bridge CFTypeRef)ratedSevenOrHigher) != CFBooleanGetTypeID()) {
        return;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:MovieFiltersEditorFinished
                                                            object:requestID
                                                          userInfo:@{
                                                              @"sortOrder": sortOrder,
                                                              @"ratedSevenOrHigher": ratedSevenOrHigher
                                                          }];
    });
}

RCT_EXPORT_METHOD(cancel:(NSString *)requestID)
{
    if (![requestID isKindOfClass:[NSString class]]) {
        return;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:MovieFiltersEditorFinished
                                                            object:requestID];
    });
}

@end
