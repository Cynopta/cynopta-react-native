#import "CynoptaModule.h"

#import <CynoptaAppKit/CynoptaAppKit-Swift.h>

@interface CynoptaReactNativeIntegrationMarker : NSObject
@end

@implementation CynoptaReactNativeIntegrationMarker
@end

/**
 * Minimal React Native native module delegating to the Cynopta iOS SDK's CynoptaReactNativeBridge.
 */
@implementation CynoptaModule

RCT_EXPORT_MODULE(Cynopta)

+ (BOOL)requiresMainQueueSetup {
  return NO;
}

- (dispatch_queue_t)methodQueue {
  return dispatch_get_main_queue();
}

static void CynoptaReject(RCTPromiseRejectBlock reject, NSString *code, NSException *exception) {
  reject(code, exception.reason, nil);
}

RCT_EXPORT_METHOD(start:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    [CynoptaReactNativeBridge start];
    resolve(nil);
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_START_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(stop:(BOOL)deleteAllData
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    [CynoptaReactNativeBridge stopWithDeleteAllData:deleteAllData];
    resolve(nil);
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_STOP_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(isStarted:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    resolve(@([CynoptaReactNativeBridge isStarted]));
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_STATUS_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(isAuthorized:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    resolve(@([CynoptaReactNativeBridge isAuthorized]));
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_AUTH_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(getLicenseResult:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    NSDictionary<NSString *, id> *result = [CynoptaReactNativeBridge licenseResultMap];
    if (result == nil) {
      resolve(nil);
      return;
    }
    id isAuthorized = result[@"isAuthorized"];
    id status = result[@"status"];
    id reason = result[@"reason"];
    resolve(@{
      @"isAuthorized" : [isAuthorized isKindOfClass:[NSNumber class]] ? isAuthorized : @NO,
      @"status" : [status isKindOfClass:[NSString class]] ? status : @"Unknown",
      @"reason" : [reason isKindOfClass:[NSString class]] ? reason : @"",
    });
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_LICENSE_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(getVersionName:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    resolve([CynoptaReactNativeBridge versionName]);
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_VERSION_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(getVersionCode:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    resolve(@([CynoptaReactNativeBridge versionCode]));
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_VERSION_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(setReportingEnabled:(BOOL)enabled
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    [CynoptaReactNativeBridge setReportingEnabled:enabled];
    resolve(nil);
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_REPORTING_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(isReportingEnabled:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    resolve(@([CynoptaReactNativeBridge isReportingEnabled]));
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_REPORTING_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(evaluateActionTrust:(NSString *)actionName
                  nonce:(NSString *)nonceHex
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    [CynoptaReactNativeBridge evaluateActionTrust:actionName
                                         nonceHex:nonceHex
                                       completion:^(NSDictionary<NSString *, id> *result, NSError *error) {
      if (result != nil) {
        resolve(result);
      } else {
        reject(@"CYNOPTA_EVAL_ERROR", error.localizedDescription, error);
      }
    }];
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_EVAL_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(getLatestTrustEvaluation:(NSString *)nonceHex
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    [CynoptaReactNativeBridge getLatestTrustEvaluationWithNonceHex:nonceHex
                                                         completion:^(NSDictionary<NSString *, id> *result,
                                                                      NSError *error) {
      if (result != nil) {
        resolve(result);
      } else {
        reject(@"CYNOPTA_EVAL_ERROR", error.localizedDescription, error);
      }
    }];
  } @catch (NSException *exception) {
    CynoptaReject(reject, @"CYNOPTA_EVAL_ERROR", exception);
  }
}

RCT_EXPORT_METHOD(unsealPacket:(NSString *)nonceHex
                  sealedBase64:(NSString *)sealedBase64
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject) {
  @try {
    resolve([CynoptaReactNativeBridge unsealPacketWithNonceHex:nonceHex sealedBase64:sealedBase64]);
  } @catch (NSException *exception) {
    resolve(@"0");
  }
}

@end
