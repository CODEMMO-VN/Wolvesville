#import "Il2CppRuntimeBridge.h"
#import "AdsEntitlementService.h"
#import "AdsDiagnosticLogger.h"
#import "ToolkitDebugManager.h"
#import <dlfcn.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <stdatomic.h>
#import <stdint.h>
#import <UIKit/UIKit.h>

static atomic_bool gIl2CppAppTerminating = false;

@interface NSObject (AdMobSuppressionStubs)
- (nullable id)fullScreenContentDelegate;
- (void)adDidDismissFullScreenContent:(id)ad;
- (void)presentFromRootViewController:(nullable UIViewController *)rootViewController;
- (void)show;
@end

@implementation Il2CppLiveAdsSnapshot
@end

@implementation Il2CppThrowItemDiagnosticSnapshot
@end

// Opaque IL2CPP C API types
typedef struct Il2CppDomain Il2CppDomain;
typedef struct Il2CppAssembly Il2CppAssembly;
typedef struct Il2CppImage Il2CppImage;
typedef struct Il2CppClass Il2CppClass;
typedef struct Il2CppType Il2CppType;
typedef struct Il2CppObject Il2CppObject;
typedef struct Il2CppString Il2CppString;
typedef struct Il2CppArray Il2CppArray;
typedef struct FieldInfo FieldInfo;
typedef struct MethodInfo MethodInfo;

typedef Il2CppDomain *(*fn_il2cpp_domain_get)(void);
typedef const Il2CppAssembly **(*fn_il2cpp_domain_get_assemblies)(const Il2CppDomain *domain, size_t *size);
typedef const Il2CppImage *(*fn_il2cpp_assembly_get_image)(const Il2CppAssembly *assembly);
typedef Il2CppClass *(*fn_il2cpp_class_from_name)(const Il2CppImage *image, const char *namespaze, const char *name);
typedef const Il2CppType *(*fn_il2cpp_class_get_type)(Il2CppClass *klass);
typedef Il2CppObject *(*fn_il2cpp_type_get_object)(const Il2CppType *type);
typedef FieldInfo *(*fn_il2cpp_class_get_field_from_name)(Il2CppClass *klass, const char *name);
typedef void (*fn_il2cpp_field_get_value)(Il2CppObject *obj, FieldInfo *field, void *value);
typedef void (*fn_il2cpp_field_set_value)(Il2CppObject *obj, FieldInfo *field, void *value);
typedef const MethodInfo *(*fn_il2cpp_class_get_method_from_name)(Il2CppClass *klass, const char *name, int argsCount);
typedef Il2CppObject *(*fn_il2cpp_runtime_invoke)(const MethodInfo *method, void *obj, void **params, Il2CppObject **exc);
typedef void *(*fn_il2cpp_object_unbox)(Il2CppObject *obj);
typedef const uint16_t *(*fn_il2cpp_string_chars)(Il2CppString *str);
typedef int32_t (*fn_il2cpp_string_length)(Il2CppString *str);
typedef Il2CppString *(*fn_il2cpp_string_new)(const char *str);
typedef uint32_t (*fn_il2cpp_array_length)(Il2CppArray *array);
typedef uint32_t (*fn_il2cpp_array_object_header_size)(void);
typedef Il2CppClass *(*fn_il2cpp_object_get_class)(Il2CppObject *obj);
typedef const MethodInfo *(*fn_il2cpp_class_get_methods)(Il2CppClass *klass, void **iter);
typedef const char *(*fn_il2cpp_method_get_name)(const MethodInfo *method);
typedef uint32_t (*fn_il2cpp_method_get_param_count)(const MethodInfo *method);
typedef const Il2CppType *(*fn_il2cpp_method_get_param)(const MethodInfo *method, uint32_t index);
typedef bool (*fn_il2cpp_method_is_generic)(const MethodInfo *method);
typedef Il2CppClass *(*fn_il2cpp_class_from_type)(const Il2CppType *type);
typedef uintptr_t (*fn_il2cpp_gchandle_new)(Il2CppObject *obj, bool pinned);
typedef Il2CppObject *(*fn_il2cpp_gchandle_get_target)(uintptr_t gchandle);
typedef void (*fn_il2cpp_gchandle_free)(uintptr_t gchandle);
typedef void *(*fn_il2cpp_thread_current)(void);
typedef void *(*fn_il2cpp_thread_attach)(Il2CppDomain *domain);

@interface Il2CppRuntimeBridge ()
@property (nonatomic, assign) BOOL resolved;
@property (nonatomic, assign) BOOL available;
@property (nonatomic, assign, readwrite) Il2CppBridgeState lastBridgeState;
@property (nonatomic, assign) fn_il2cpp_domain_get p_domain_get;
@property (nonatomic, assign) fn_il2cpp_domain_get_assemblies p_domain_get_assemblies;
@property (nonatomic, assign) fn_il2cpp_assembly_get_image p_assembly_get_image;
@property (nonatomic, assign) fn_il2cpp_class_from_name p_class_from_name;
@property (nonatomic, assign) fn_il2cpp_class_get_type p_class_get_type;
@property (nonatomic, assign) fn_il2cpp_type_get_object p_type_get_object;
@property (nonatomic, assign) fn_il2cpp_class_get_field_from_name p_class_get_field_from_name;
@property (nonatomic, assign) fn_il2cpp_field_get_value p_field_get_value;
@property (nonatomic, assign) fn_il2cpp_field_set_value p_field_set_value;
@property (nonatomic, assign) fn_il2cpp_class_get_method_from_name p_class_get_method_from_name;
@property (nonatomic, assign) fn_il2cpp_runtime_invoke p_runtime_invoke;
@property (nonatomic, assign) fn_il2cpp_object_unbox p_object_unbox;
@property (nonatomic, assign) fn_il2cpp_string_chars p_string_chars;
@property (nonatomic, assign) fn_il2cpp_string_length p_string_length;
@property (nonatomic, assign) fn_il2cpp_string_new p_string_new;
@property (nonatomic, assign) fn_il2cpp_array_length p_array_length;
@property (nonatomic, assign) fn_il2cpp_array_object_header_size p_array_object_header_size;
@property (nonatomic, assign) fn_il2cpp_object_get_class p_object_get_class;
@property (nonatomic, assign) fn_il2cpp_class_get_methods p_class_get_methods;
@property (nonatomic, assign) fn_il2cpp_method_get_name p_method_get_name;
@property (nonatomic, assign) fn_il2cpp_method_get_param_count p_method_get_param_count;
@property (nonatomic, assign) fn_il2cpp_method_get_param p_method_get_param;
@property (nonatomic, assign) fn_il2cpp_method_is_generic p_method_is_generic;
@property (nonatomic, assign) fn_il2cpp_class_from_type p_class_from_type;
@property (nonatomic, assign) fn_il2cpp_gchandle_new p_gchandle_new;
@property (nonatomic, assign) fn_il2cpp_gchandle_get_target p_gchandle_get_target;
@property (nonatomic, assign) fn_il2cpp_gchandle_free p_gchandle_free;
@property (nonatomic, assign) fn_il2cpp_thread_current p_thread_current;
@property (nonatomic, assign) fn_il2cpp_thread_attach p_thread_attach;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSNumber *> *trackedAnonMsgHandles;
@property (nonatomic, assign) uintptr_t trackedAnonChatControllerPtr;
@property (nonatomic, assign) BOOL hasSavedEndMatchAdEnable;
@property (nonatomic, assign) BOOL savedEndMatchAdEnable;
@property (nonatomic, assign) BOOL hasSavedAllowShowBannerAds;
@property (nonatomic, assign) BOOL savedAllowShowBannerAds;
- (void)invokeVoidMethod:(const char *)methodName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass;
@end

@implementation Il2CppRuntimeBridge

+ (instancetype)sharedBridge {
    static Il2CppRuntimeBridge *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[Il2CppRuntimeBridge alloc] init];
    });
    return instance;
}

+ (NSString *)labelForBridgeState:(Il2CppBridgeState)state {
    switch (state) {
        case Il2CppBridgeStateWaitingForIl2Cpp: return @"WAITING_FOR_IL2CPP";
        case Il2CppBridgeStateClassNotFound: return @"CLASS_NOT_FOUND";
        case Il2CppBridgeStateMethodNotFound: return @"METHOD_NOT_FOUND";
        case Il2CppBridgeStateFieldNotFound: return @"FIELD_NOT_FOUND";
        case Il2CppBridgeStateSignatureMismatch: return @"SIGNATURE_MISMATCH";
        case Il2CppBridgeStateInvalidObject: return @"INVALID_OBJECT";
        case Il2CppBridgeStateRuntimeReady: return @"RUNTIME_READY";
        case Il2CppBridgeStateExecutionFailed: return @"EXECUTION_FAILED";
        case Il2CppBridgeStateExecutionConfirmed: return @"EXECUTION_CONFIRMED";
        case Il2CppBridgeStateNotInitialized:
        default: return @"NOT_INITIALIZED";
    }
}

+ (void)markApplicationTerminating {
    atomic_store(&gIl2CppAppTerminating, true);
}

+ (BOOL)isApplicationTerminating {
    return atomic_load(&gIl2CppAppTerminating);
}

- (BOOL)ensureResolved {
    if (atomic_load(&gIl2CppAppTerminating)) {
        self.available = NO;
        self.resolved = NO;
        self.lastBridgeState = Il2CppBridgeStateNotInitialized;
        return NO;
    }
    if (self.resolved && self.available && self.p_domain_get && self.p_domain_get() != NULL) {
        self.lastBridgeState = Il2CppBridgeStateRuntimeReady;
        return YES;
    }

    void *handle = RTLD_DEFAULT;
    if (!dlsym(handle, "il2cpp_domain_get")) {
        void *uf = dlopen("@rpath/UnityFramework.framework/UnityFramework", RTLD_LAZY | RTLD_NOLOAD);
        if (!uf) {
            uf = dlopen("Frameworks/UnityFramework.framework/UnityFramework", RTLD_LAZY | RTLD_NOLOAD);
        }
        if (uf) {
            handle = uf;
        }
    }

    self.p_domain_get = (fn_il2cpp_domain_get)dlsym(handle, "il2cpp_domain_get");
    self.p_domain_get_assemblies = (fn_il2cpp_domain_get_assemblies)dlsym(handle, "il2cpp_domain_get_assemblies");
    self.p_assembly_get_image = (fn_il2cpp_assembly_get_image)dlsym(handle, "il2cpp_assembly_get_image");
    self.p_class_from_name = (fn_il2cpp_class_from_name)dlsym(handle, "il2cpp_class_from_name");
    self.p_class_get_type = (fn_il2cpp_class_get_type)dlsym(handle, "il2cpp_class_get_type");
    self.p_type_get_object = (fn_il2cpp_type_get_object)dlsym(handle, "il2cpp_type_get_object");
    self.p_class_get_field_from_name = (fn_il2cpp_class_get_field_from_name)dlsym(handle, "il2cpp_class_get_field_from_name");
    self.p_field_get_value = (fn_il2cpp_field_get_value)dlsym(handle, "il2cpp_field_get_value");
    self.p_field_set_value = (fn_il2cpp_field_set_value)dlsym(handle, "il2cpp_field_set_value");
    self.p_class_get_method_from_name = (fn_il2cpp_class_get_method_from_name)dlsym(handle, "il2cpp_class_get_method_from_name");
    self.p_runtime_invoke = (fn_il2cpp_runtime_invoke)dlsym(handle, "il2cpp_runtime_invoke");
    self.p_object_unbox = (fn_il2cpp_object_unbox)dlsym(handle, "il2cpp_object_unbox");
    self.p_string_chars = (fn_il2cpp_string_chars)dlsym(handle, "il2cpp_string_chars");
    self.p_string_length = (fn_il2cpp_string_length)dlsym(handle, "il2cpp_string_length");
    self.p_string_new = (fn_il2cpp_string_new)dlsym(handle, "il2cpp_string_new");
    self.p_array_length = (fn_il2cpp_array_length)dlsym(handle, "il2cpp_array_length");
    self.p_array_object_header_size = (fn_il2cpp_array_object_header_size)dlsym(handle, "il2cpp_array_object_header_size");
    self.p_object_get_class = (fn_il2cpp_object_get_class)dlsym(handle, "il2cpp_object_get_class");
    self.p_class_get_methods = (fn_il2cpp_class_get_methods)dlsym(handle, "il2cpp_class_get_methods");
    self.p_method_get_name = (fn_il2cpp_method_get_name)dlsym(handle, "il2cpp_method_get_name");
    self.p_method_get_param_count = (fn_il2cpp_method_get_param_count)dlsym(handle, "il2cpp_method_get_param_count");
    self.p_method_get_param = (fn_il2cpp_method_get_param)dlsym(handle, "il2cpp_method_get_param");
    self.p_method_is_generic = (fn_il2cpp_method_is_generic)dlsym(handle, "il2cpp_method_is_generic");
    self.p_class_from_type = (fn_il2cpp_class_from_type)dlsym(handle, "il2cpp_class_from_type");
    self.p_gchandle_new = (fn_il2cpp_gchandle_new)dlsym(handle, "il2cpp_gchandle_new");
    self.p_gchandle_get_target = (fn_il2cpp_gchandle_get_target)dlsym(handle, "il2cpp_gchandle_get_target");
    self.p_gchandle_free = (fn_il2cpp_gchandle_free)dlsym(handle, "il2cpp_gchandle_free");
    self.p_thread_current = (fn_il2cpp_thread_current)dlsym(handle, "il2cpp_thread_current");
    self.p_thread_attach = (fn_il2cpp_thread_attach)dlsym(handle, "il2cpp_thread_attach");

    BOOL hasSymbols = (self.p_domain_get &&
                       self.p_domain_get_assemblies &&
                       self.p_assembly_get_image &&
                       self.p_class_from_name &&
                       self.p_class_get_type &&
                       self.p_type_get_object &&
                       self.p_class_get_field_from_name &&
                       self.p_field_get_value &&
                       self.p_class_get_method_from_name &&
                       self.p_runtime_invoke &&
                       self.p_object_unbox &&
                       self.p_string_chars &&
                       self.p_string_length &&
                       self.p_array_length &&
                       self.p_object_get_class);
    BOOL domainReady = (hasSymbols && self.p_domain_get() != NULL);
    Il2CppBridgeState prevState = self.lastBridgeState;
    self.available = domainReady;
    self.resolved = domainReady;
    self.lastBridgeState = domainReady ? Il2CppBridgeStateRuntimeReady : Il2CppBridgeStateWaitingForIl2Cpp;
    if (prevState != self.lastBridgeState) {
        [[ToolkitDebugManager sharedManager] recordRuntimeBridgeStage:@"il2cpp_availability"
                                                               class:@"UnityFramework"
                                                              method:@"ensureResolved"
                                                   expectedSignature:@"il2cpp_domain_get() != NULL"
                                                     actualSignature:domainReady ? @"DOMAIN_READY" : @"DOMAIN_NULL"
                                                                code:domainReady ? @"RUNTIME_READY" : @"WAITING_FOR_IL2CPP"
                                                            severity:domainReady ? ToolkitDiagnosticSeverityInfo : ToolkitDiagnosticSeverityWarning
                                                        runtimeState:[[self class] labelForBridgeState:self.lastBridgeState]
                                                              result:domainReady ? @"READY" : @"WAITING"];
    }
    return domainReady;
}

- (Il2CppClass *)findClassNamespace:(const char *)ns name:(const char *)name {
    if (![self ensureResolved]) return NULL;
    Il2CppDomain *domain = self.p_domain_get();
    if (!domain) return NULL;
    size_t count = 0;
    const Il2CppAssembly **assemblies = self.p_domain_get_assemblies(domain, &count);
    if (!assemblies) return NULL;

    for (size_t i = 0; i < count; i++) {
        const Il2CppImage *img = self.p_assembly_get_image(assemblies[i]);
        if (!img) continue;
        Il2CppClass *klass = self.p_class_from_name(img, ns, name);
        if (klass) return klass;
    }
    self.lastBridgeState = Il2CppBridgeStateClassNotFound;
    [[ToolkitDebugManager sharedManager] recordRuntimeBridgeStage:@"class_resolution"
                                                           class:[NSString stringWithUTF8String:(name ? name : "")]
                                                          method:@"findClassNamespace:name:"
                                               expectedSignature:[NSString stringWithUTF8String:(ns ? ns : "")]
                                                 actualSignature:@"NULL"
                                                            code:@"CLASS_NOT_FOUND"
                                                        severity:ToolkitDiagnosticSeverityError
                                                    runtimeState:@"CLASS_NOT_FOUND"
                                                          result:@"FAILED"];
    return NULL;
}

- (BOOL)isUnityObjectAlive:(Il2CppObject *)obj {
    if (!obj) return NO;
    Il2CppClass *unityObjClass = [self findClassNamespace:"UnityEngine" name:"Object"];
    if (!unityObjClass) return YES;
    FieldInfo *cachedPtrField = self.p_class_get_field_from_name(unityObjClass, "m_CachedPtr");
    if (!cachedPtrField) return YES;
    void *cachedPtr = NULL;
    self.p_field_get_value(obj, cachedPtrField, &cachedPtr);
    return (cachedPtr != NULL);
}

- (const MethodInfo *)findNonGenericUnityFindMethod:(const char *)methodName onObjectClass:(Il2CppClass *)unityObjClass {
    if (!unityObjClass || !methodName) return NULL;
    if (self.p_class_get_methods && self.p_method_get_name && self.p_method_get_param_count &&
        self.p_method_get_param && self.p_method_is_generic && self.p_class_from_type) {
        Il2CppClass *systemTypeClass = [self findClassNamespace:"System" name:"Type"];
        void *iter = NULL;
        const MethodInfo *m = NULL;
        while ((m = self.p_class_get_methods(unityObjClass, &iter)) != NULL) {
            const char *mn = self.p_method_get_name(m);
            if (!mn || strcmp(mn, methodName) != 0) continue;
            if (self.p_method_is_generic(m)) continue;
            if (self.p_method_get_param_count(m) != 1) continue;
            const Il2CppType *p0 = self.p_method_get_param(m, 0);
            if (systemTypeClass && p0 && self.p_class_from_type(p0) != systemTypeClass) continue;
            return m;
        }
    }
    return self.p_class_get_method_from_name(unityObjClass, methodName, 1);
}

- (Il2CppObject *)findActiveUnityObjectOfClass:(Il2CppClass *)targetClass {
    if (!targetClass || ![self ensureResolved]) return NULL;
    Il2CppClass *unityObjClass = [self findClassNamespace:"UnityEngine" name:"Object"];
    if (!unityObjClass) return NULL;
    const MethodInfo *findMethod = [self findNonGenericUnityFindMethod:"FindObjectOfType" onObjectClass:unityObjClass];
    if (!findMethod) return NULL;

    const Il2CppType *type = self.p_class_get_type(targetClass);
    if (!type) return NULL;
    Il2CppObject *typeObj = self.p_type_get_object(type);
    if (!typeObj) return NULL;

    void *params[1] = { typeObj };
    Il2CppObject *exc = NULL;
    Il2CppObject *found = self.p_runtime_invoke(findMethod, NULL, params, &exc);
    if (exc || !found) return NULL;
    return [self isUnityObjectAlive:found] ? found : NULL;
}

- (nullable Il2CppArray *)findAllUnityObjectsOfClass:(Il2CppClass *)targetClass {
    if (!targetClass || ![self ensureResolved]) return NULL;
    Il2CppClass *unityObjClass = [self findClassNamespace:"UnityEngine" name:"Object"];
    if (!unityObjClass) return NULL;
    const MethodInfo *findAllMethod = [self findNonGenericUnityFindMethod:"FindObjectsOfType" onObjectClass:unityObjClass];
    if (!findAllMethod) return NULL;

    const Il2CppType *type = self.p_class_get_type(targetClass);
    if (!type) return NULL;
    Il2CppObject *typeObj = self.p_type_get_object(type);
    if (!typeObj) return NULL;

    void *params[1] = { typeObj };
    Il2CppObject *exc = NULL;
    Il2CppObject *arr = self.p_runtime_invoke(findAllMethod, NULL, params, &exc);
    if (exc || !arr) return NULL;
    return (Il2CppArray *)arr;
}

- (nullable NSString *)nsStringFromIl2CppString:(Il2CppString *)str {
    if (!str || !self.p_string_chars || !self.p_string_length) return nil;
    int32_t len = self.p_string_length(str);
    if (len <= 0) return @"";
    const uint16_t *chars = self.p_string_chars(str);
    if (!chars) return nil;
    return [NSString stringWithCharacters:chars length:(NSUInteger)len];
}

- (nullable NSString *)readStringField:(const char *)fieldName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass {
    if (!obj || !klass) return nil;
    FieldInfo *f = self.p_class_get_field_from_name(klass, fieldName);
    if (!f) return nil;
    Il2CppString *s = NULL;
    self.p_field_get_value(obj, f, &s);
    return [self nsStringFromIl2CppString:s];
}

- (Il2CppObject *)readObjectField:(const char *)fieldName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass {
    if (!obj || !klass) return NULL;
    FieldInfo *f = self.p_class_get_field_from_name(klass, fieldName);
    if (!f) return NULL;
    Il2CppObject *outObj = NULL;
    self.p_field_get_value(obj, f, &outObj);
    return outObj;
}

- (int32_t)readInt32Field:(const char *)fieldName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass fallback:(int32_t)fallback {
    if (!obj || !klass) return fallback;
    FieldInfo *f = self.p_class_get_field_from_name(klass, fieldName);
    if (!f) return fallback;
    int32_t val = fallback;
    self.p_field_get_value(obj, f, &val);
    return val;
}

- (BOOL)readBoolField:(const char *)fieldName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass fallback:(BOOL)fallback {
    if (!obj || !klass) return fallback;
    FieldInfo *f = self.p_class_get_field_from_name(klass, fieldName);
    if (!f) return fallback;
    uint8_t val = fallback ? 1 : 0;
    self.p_field_get_value(obj, f, &val);
    return (val != 0);
}

- (BOOL)invokeBoolMethod:(const char *)methodName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass fallback:(BOOL)fallback {
    if (!obj || !klass) return fallback;
    const MethodInfo *m = self.p_class_get_method_from_name(klass, methodName, 0);
    if (!m) return fallback;
    Il2CppObject *exc = NULL;
    Il2CppObject *ret = self.p_runtime_invoke(m, obj, NULL, &exc);
    if (exc || !ret) return fallback;
    uint8_t *unboxed = (uint8_t *)self.p_object_unbox(ret);
    return unboxed ? (*unboxed != 0) : fallback;
}

- (BOOL)invokeBoolMethod:(const char *)methodName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass withInt32Arg:(int32_t)arg fallback:(BOOL)fallback {
    if (!obj || !klass) return fallback;
    const MethodInfo *m = self.p_class_get_method_from_name(klass, methodName, 1);
    if (!m) return fallback;
    void *params[1] = { &arg };
    Il2CppObject *exc = NULL;
    Il2CppObject *ret = self.p_runtime_invoke(m, obj, params, &exc);
    if (exc || !ret) return fallback;
    uint8_t *unboxed = (uint8_t *)self.p_object_unbox(ret);
    return unboxed ? (*unboxed != 0) : fallback;
}

- (void)ensureIl2CppThreadAttached {
    if (self.p_domain_get && self.p_thread_current && self.p_thread_attach) {
        Il2CppDomain *domain = self.p_domain_get();
        if (domain && self.p_thread_current() == NULL) {
            self.p_thread_attach(domain);
        }
    }
}

- (void)runOnMainThreadSync:(dispatch_block_t)block {
    dispatch_block_t wrapped = ^{
        [self ensureIl2CppThreadAttached];
        block();
    };
    if ([NSThread isMainThread]) {
        wrapped();
    } else {
        dispatch_sync(dispatch_get_main_queue(), wrapped);
    }
}

typedef struct {
    const char *className;
    IMP origIMP;
} AdSwizzleEntry;

static AdSwizzleEntry gPresentHooks[] = {
    {"GADInterstitialAd", NULL},
    {"GAMInterstitialAd", NULL},
    {"GADAppOpenAd", NULL},
};

static AdSwizzleEntry gShowFullScreenHooks[] = {
    {"GADUInterstitial", NULL},
    {"GAMUInterstitial", NULL},
    {"GADUAppOpenAd", NULL},
};

static AdSwizzleEntry gBannerWindowHooks[] = {
    {"GADBannerView", NULL},
    {"GAMBannerView", NULL},
    {"GADNativeTemplateView", NULL},
};

static AdSwizzleEntry gBannerShowHooks[] = {
    {"GADUBanner", NULL},
    {"GAMUBanner", NULL},
    {"GADUNativeTemplateAd", NULL},
};

static IMP findOrigIMP(AdSwizzleEntry *entries, size_t count, Class cls) {
    for (size_t i = 0; i < count; i++) {
        Class target = objc_getClass(entries[i].className);
        if (target && [cls isSubclassOfClass:target] && entries[i].origIMP) {
            return entries[i].origIMP;
        }
    }
    for (size_t i = 0; i < count; i++) {
        if (entries[i].origIMP) return entries[i].origIMP;
    }
    return NULL;
}

static void swizzleEntries(AdSwizzleEntry *entries, size_t count, SEL sel, IMP replacement) {
    for (size_t i = 0; i < count; i++) {
        Class cls = objc_getClass(entries[i].className);
        if (!cls) continue;
        Method m = class_getInstanceMethod(cls, sel);
        if (!m) continue;
        Class superCls = class_getSuperclass(cls);
        Method superM = superCls ? class_getInstanceMethod(superCls, sel) : NULL;
        // Never overwrite an inherited superclass method (e.g., UIView -didMoveToWindow) or double-swizzle
        if (m == superM) continue;
        IMP currentIMP = method_getImplementation(m);
        if (currentIMP == replacement) continue;
        entries[i].origIMP = method_setImplementation(m, replacement);
    }
}

static const void *kAdControlSuppressedAssocKey = &kAdControlSuppressedAssocKey;

static void dispatchSuppressedFullScreenCleanup(id adObj, const char *component, const char *methodName) {
    if (adObj && objc_getAssociatedObject(adObj, kAdControlSuppressedAssocKey)) {
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"ADS" message:@"CALLBACK_DUPLICATED: skipped duplicate ad dismiss dispatch"];
        return;
    }
    if (adObj) {
        objc_setAssociatedObject(adObj, kAdControlSuppressedAssocKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    [[AdsDiagnosticLogger sharedLogger] logCategory:@"ADS"
                                            message:[NSString stringWithFormat:@"AD_REQUESTED -> AD_SUPPRESSED_BY_TEST_MODE (%s.%s)", component, methodName]];
    [[ToolkitDebugManager sharedManager] recordModule:@"Ads Control"
                                            component:[NSString stringWithUTF8String:component]
                                               method:[NSString stringWithUTF8String:methodName]
                                             category:@"ADS"
                                                 code:@"AD_SUPPRESSED_BY_TEST_MODE"
                                             severity:ToolkitDiagnosticSeverityInfo
                                         runtimeState:@"AD_SUPPRESSED_BY_TEST_MODE"
                                           matchState:nil
                                               result:@"Suppressed ad presentation; dispatching dismiss callback"
                                         errorDetails:nil];
    id delegate = nil;
    if (adObj && [adObj respondsToSelector:@selector(fullScreenContentDelegate)]) {
        delegate = ((id (*)(id, SEL))objc_msgSend)(adObj, @selector(fullScreenContentDelegate));
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        if (delegate && [delegate respondsToSelector:@selector(adDidDismissFullScreenContent:)]) {
            ((void (*)(id, SEL, id))objc_msgSend)(delegate, @selector(adDidDismissFullScreenContent:), adObj);
        } else if (adObj && [adObj respondsToSelector:@selector(adDidDismissFullScreenContent:)]) {
            ((void (*)(id, SEL, id))objc_msgSend)(adObj, @selector(adDidDismissFullScreenContent:), adObj);
        }
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"ADS" message:@"AD_DISMISSED: cleanup & loading dismiss dispatched"];
        [[Il2CppRuntimeBridge sharedBridge] invokeInterstitialHideCallbackIfSafe];
    });
}

static void adscontrol_gadInterstitialPresent(id self, SEL _cmd, UIViewController *vc) {
    if ([AdsEntitlementService isAdsControlSuppressionActive]) {
        dispatchSuppressedFullScreenCleanup(self, class_getName([self class]), "presentFromRootViewController:");
        return;
    }
    IMP orig = findOrigIMP(gPresentHooks, sizeof(gPresentHooks) / sizeof(gPresentHooks[0]), [self class]);
    if (orig) {
        ((void (*)(id, SEL, UIViewController *))orig)(self, _cmd, vc);
    }
}

static void adscontrol_gaduFullScreenShow(id self, SEL _cmd) {
    if ([AdsEntitlementService isAdsControlSuppressionActive]) {
        dispatchSuppressedFullScreenCleanup(self, class_getName([self class]), "show");
        return;
    }
    IMP orig = findOrigIMP(gShowFullScreenHooks, sizeof(gShowFullScreenHooks) / sizeof(gShowFullScreenHooks[0]), [self class]);
    if (orig) {
        ((void (*)(id, SEL))orig)(self, _cmd);
    }
}

static void adscontrol_gadBannerDidMoveToWindow(UIView *self, SEL _cmd) {
    IMP orig = findOrigIMP(gBannerWindowHooks, sizeof(gBannerWindowHooks) / sizeof(gBannerWindowHooks[0]), [self class]);
    if (orig) {
        ((void (*)(id, SEL))orig)(self, _cmd);
    }
    if ([AdsEntitlementService isAdsControlSuppressionActive]) {
        self.hidden = YES;
    }
}

static void adscontrol_gaduBannerShow(id self, SEL _cmd) {
    if ([AdsEntitlementService isAdsControlSuppressionActive]) {
        [[ToolkitDebugManager sharedManager] recordModule:@"Ads Control"
                                                component:[NSString stringWithUTF8String:class_getName([self class])]
                                                   method:@"show"
                                                 category:@"ADS"
                                                     code:@"AD_SUPPRESSED_BY_TEST_MODE"
                                                 severity:ToolkitDiagnosticSeverityInfo
                                             runtimeState:@"AD_SUPPRESSED_BY_TEST_MODE"
                                               matchState:nil
                                                   result:@"Suppressed banner/native ad show in Test Mode"
                                             errorDetails:nil];
        return;
    }
    IMP orig = findOrigIMP(gBannerShowHooks, sizeof(gBannerShowHooks) / sizeof(gBannerShowHooks[0]), [self class]);
    if (orig) {
        ((void (*)(id, SEL))orig)(self, _cmd);
    }
}

static void hideAdBannerViewsRecursively(UIView *view) {
    if (!view) return;
    NSString *clsName = NSStringFromClass([view class]);
    if ([clsName isEqualToString:@"GADBannerView"] ||
        [clsName isEqualToString:@"GAMBannerView"] ||
        [clsName isEqualToString:@"GADNativeTemplateView"]) {
        view.hidden = YES;
    }
    for (UIView *sub in view.subviews) {
        hideAdBannerViewsRecursively(sub);
    }
}

- (void)installAdMobSuppressionHooksIfNeeded {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        swizzleEntries(gPresentHooks, sizeof(gPresentHooks) / sizeof(gPresentHooks[0]),
                       @selector(presentFromRootViewController:), (IMP)adscontrol_gadInterstitialPresent);
        swizzleEntries(gShowFullScreenHooks, sizeof(gShowFullScreenHooks) / sizeof(gShowFullScreenHooks[0]),
                       @selector(show), (IMP)adscontrol_gaduFullScreenShow);
        swizzleEntries(gBannerWindowHooks, sizeof(gBannerWindowHooks) / sizeof(gBannerWindowHooks[0]),
                       @selector(didMoveToWindow), (IMP)adscontrol_gadBannerDidMoveToWindow);
        swizzleEntries(gBannerShowHooks, sizeof(gBannerShowHooks) / sizeof(gBannerShowHooks[0]),
                       @selector(show), (IMP)adscontrol_gaduBannerShow);
    });
}

- (void)applyAdsControlTestSuppressionWithEnabled:(BOOL)enabled {
    [self installAdMobSuppressionHooksIfNeeded];
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;

        if (enabled) {
            if (@available(iOS 13.0, *)) {
                for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
                    if ([scene isKindOfClass:[UIWindowScene class]]) {
                        for (UIWindow *win in ((UIWindowScene *)scene).windows) {
                            hideAdBannerViewsRecursively(win);
                        }
                    }
                }
            }
        }

        if (![strongSelf ensureResolved]) return;

        Il2CppClass *dataAdminClass = [strongSelf findClassNamespace:"" name:"DataAdmin"];
        Il2CppObject *dataAdminObj = dataAdminClass ? [strongSelf findActiveUnityObjectOfClass:dataAdminClass] : NULL;
        if (dataAdminObj) {
            Il2CppObject *cssData = [strongSelf readObjectField:"clientSettingSystemData" onObject:dataAdminObj ofClass:dataAdminClass];
            if (cssData) {
                Il2CppClass *cssDataClass = strongSelf.p_object_get_class(cssData);
                Il2CppObject *settingObj = [strongSelf readObjectField:"setting" onObject:cssData ofClass:cssDataClass];
                if (settingObj) {
                    Il2CppClass *settingClass = strongSelf.p_object_get_class(settingObj);
                    FieldInfo *bannerField = strongSelf.p_class_get_field_from_name(settingClass, "isAllowShowBannerAds");
                    if (bannerField && strongSelf.p_field_set_value) {
                        if (enabled) {
                            if (!strongSelf.hasSavedAllowShowBannerAds) {
                                strongSelf.savedAllowShowBannerAds = [strongSelf readBoolField:"isAllowShowBannerAds" onObject:settingObj ofClass:settingClass fallback:YES];
                                strongSelf.hasSavedAllowShowBannerAds = YES;
                            }
                            uint8_t zero = 0;
                            strongSelf.p_field_set_value(settingObj, bannerField, &zero);
                        } else if (strongSelf.hasSavedAllowShowBannerAds) {
                            uint8_t orig = strongSelf.savedAllowShowBannerAds ? 1 : 0;
                            strongSelf.p_field_set_value(settingObj, bannerField, &orig);
                            strongSelf.hasSavedAllowShowBannerAds = NO;
                        }
                    }

                    Il2CppObject *endMatchObj = [strongSelf readObjectField:"endMatchAdSetting" onObject:settingObj ofClass:settingClass];
                    if (endMatchObj) {
                        Il2CppClass *emClass = strongSelf.p_object_get_class(endMatchObj);
                        FieldInfo *allowField = strongSelf.p_class_get_field_from_name(emClass, "isAllowToShowInterstitialAds");
                        if (allowField && strongSelf.p_field_set_value) {
                            if (enabled) {
                                if (!strongSelf.hasSavedEndMatchAdEnable) {
                                    strongSelf.savedEndMatchAdEnable = [strongSelf readBoolField:"isAllowToShowInterstitialAds" onObject:endMatchObj ofClass:emClass fallback:YES];
                                    strongSelf.hasSavedEndMatchAdEnable = YES;
                                }
                                uint8_t zero = 0;
                                strongSelf.p_field_set_value(endMatchObj, allowField, &zero);
                            } else if (strongSelf.hasSavedEndMatchAdEnable) {
                                uint8_t orig = strongSelf.savedEndMatchAdEnable ? 1 : 0;
                                strongSelf.p_field_set_value(endMatchObj, allowField, &orig);
                                strongSelf.hasSavedEndMatchAdEnable = NO;
                            }
                        }
                    }
                }
            }
        }

        if (enabled) {
            Il2CppClass *adsMgrClass = [strongSelf findClassNamespace:"Helios.Ads" name:"AdsManager"];
            Il2CppObject *adsMgrObj = adsMgrClass ? [strongSelf findActiveUnityObjectOfClass:adsMgrClass] : NULL;
            if (adsMgrObj && [strongSelf isUnityObjectAlive:adsMgrObj]) {
                [strongSelf invokeVoidMethod:"HideBannerAds" onObject:adsMgrObj ofClass:adsMgrClass];
            }
        }
    }];
}

- (void)invokeInterstitialHideCallbackIfSafe {
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;

        // Dismiss any stray AdMob/SKStore presented view controller so no black backdrop remains
        if (@available(iOS 13.0, *)) {
            for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
                if (![scene isKindOfClass:[UIWindowScene class]]) continue;
                for (UIWindow *win in ((UIWindowScene *)scene).windows) {
                    UIViewController *presented = win.rootViewController.presentedViewController;
                    if (presented) {
                        NSString *pCls = NSStringFromClass([presented class]);
                        if ([pCls hasPrefix:@"GAD"] || [pCls hasPrefix:@"GAM"] || [pCls containsString:@"Ad"]) {
                            [presented dismissViewControllerAnimated:NO completion:nil];
                            [[AdsDiagnosticLogger sharedLogger] logCategory:@"ADS" message:[NSString stringWithFormat:@"OVERLAY_REMOVED: dismissed %@", pCls]];
                        }
                    }
                }
            }
        }

        if (![strongSelf ensureResolved]) return;
        Il2CppClass *adsMgrClass = [strongSelf findClassNamespace:"Helios.Ads" name:"AdsManager"];
        Il2CppObject *adsMgrObj = adsMgrClass ? [strongSelf findActiveUnityObjectOfClass:adsMgrClass] : NULL;
        if (adsMgrObj && [strongSelf isUnityObjectAlive:adsMgrObj]) {
            [strongSelf invokeVoidMethod:"InterstitialAdsHideCallback" onObject:adsMgrObj ofClass:adsMgrClass];
        }

        // Also clear UtilityUI.ShowLoadingWaiting(false, "") so dark loading overlay never remains
        Il2CppClass *uiUtilClass = [strongSelf findClassNamespace:"" name:"UtilityUI"];
        if (uiUtilClass) {
            const MethodInfo *hideLoading = strongSelf.p_class_get_method_from_name(uiUtilClass, "ShowLoadingWaiting", 2);
            BOOL sigValid = (hideLoading != NULL &&
                             (!strongSelf.p_method_is_generic || !strongSelf.p_method_is_generic(hideLoading)) &&
                             (!strongSelf.p_method_get_param_count || strongSelf.p_method_get_param_count(hideLoading) == 2));
            if (sigValid) {
                uint8_t show = 0;
                Il2CppString *ownerStr = strongSelf.p_string_new ? strongSelf.p_string_new("") : NULL;
                void *args[2] = { &show, ownerStr };
                Il2CppObject *exc = NULL;
                strongSelf.p_runtime_invoke(hideLoading, NULL, args, &exc);
            }
        }
    }];
}

- (BOOL)flushLoginPreferencesIfNeeded {
    [[NSUserDefaults standardUserDefaults] synchronize];
    if (atomic_load(&gIl2CppAppTerminating)) {
        return NO;
    }
    __block BOOL flushed = NO;
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) return;
        Il2CppClass *ppClass = [strongSelf findClassNamespace:"UnityEngine" name:"PlayerPrefs"];
        if (!ppClass) return;
        const MethodInfo *saveMethod = strongSelf.p_class_get_method_from_name(ppClass, "Save", 0);
        if (!saveMethod) return;
        Il2CppObject *exc = NULL;
        strongSelf.p_runtime_invoke(saveMethod, NULL, NULL, &exc);
        flushed = (exc == NULL);
    }];
    return flushed;
}

- (Il2CppLiveAdsSnapshot *)captureLiveAdsDiagnostics {
    __block Il2CppLiveAdsSnapshot *snap = [[Il2CppLiveAdsSnapshot alloc] init];

    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            snap.il2cppLoaded = NO;
            snap.diagnosticDetail = @"UnityFramework IL2CPP symbols not loaded";
            return;
        }
        snap.il2cppLoaded = YES;

        Il2CppClass *dataAdminClass = [strongSelf findClassNamespace:"" name:"DataAdmin"];
        Il2CppObject *dataAdminObj = [strongSelf findActiveUnityObjectOfClass:dataAdminClass];
        snap.dataAdminFound = (dataAdminObj != NULL);
        if (dataAdminObj) {
            snap.allowShowInterstitialAds = [strongSelf invokeBoolMethod:"IsAllowShowInterstitialAds"
                                                              onObject:dataAdminObj
                                                               ofClass:dataAdminClass
                                                              fallback:NO];
        }

        Il2CppClass *adsMgrClass = [strongSelf findClassNamespace:"Helios.Ads" name:"AdsManager"];
        Il2CppObject *adsMgrObj = [strongSelf findActiveUnityObjectOfClass:adsMgrClass];
        snap.adsManagerFound = (adsMgrObj != NULL);
        if (adsMgrObj) {
            // Inspect Helios.Ads.AdsService._lifecycle (AdLoadLifecycle) for SDK init & in-flight load state
            Il2CppObject *adsServiceObj = [strongSelf readObjectField:"_adsService" onObject:adsMgrObj ofClass:adsMgrClass];
            if (adsServiceObj) {
                Il2CppClass *adsSvcClass = strongSelf.p_object_get_class(adsServiceObj);
                Il2CppObject *lifecycleObj = [strongSelf readObjectField:"_lifecycle" onObject:adsServiceObj ofClass:adsSvcClass];
                if (lifecycleObj) {
                    Il2CppClass *lcClass = strongSelf.p_object_get_class(lifecycleObj);
                    snap.sdkInitialized = [strongSelf invokeBoolMethod:"get_IsInitialized"
                                                              onObject:lifecycleObj
                                                               ofClass:lcClass
                                                              fallback:NO];
                    Il2CppArray *inFlightArr = (Il2CppArray *)[strongSelf readObjectField:"_loadInFlight" onObject:lifecycleObj ofClass:lcClass];
                    if (inFlightArr) {
                        uint32_t len = MIN(strongSelf.p_array_length(inFlightArr), 8U);
                        uint32_t hdr = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32U;
                        const uint8_t *flags = (const uint8_t *)((uintptr_t)inFlightArr + hdr);
                        for (uint32_t idx = 0; idx < len; idx++) {
                            if (flags[idx] != 0) {
                                snap.adLoading = YES;
                                break;
                            }
                        }
                    }
                }
            }

            // Helios.Ads.AdsManager.IsAdsAvailable(AdType) takes 1 enum arg: BANNER=0, REWARD_VIDEO=1, INTERSTITIAL=2
            BOOL rewardAvail = [strongSelf invokeBoolMethod:"IsAdsAvailable"
                                                   onObject:adsMgrObj
                                                    ofClass:adsMgrClass
                                               withInt32Arg:1
                                                   fallback:NO];
            BOOL interAvail = [strongSelf invokeBoolMethod:"IsAdsAvailable"
                                                  onObject:adsMgrObj
                                                   ofClass:adsMgrClass
                                              withInt32Arg:2
                                                  fallback:NO];
            snap.adsAvailable = (rewardAvail || interAvail);
        }

        snap.diagnosticDetail = [NSString stringWithFormat:@"DataAdmin=%@ PolicyAllow=%@ AdsMgr=%@ SdkInit=%@ Loading=%@ AdAvail=%@",
                                 snap.dataAdminFound ? @"YES" : @"NO",
                                 snap.allowShowInterstitialAds ? @"YES" : @"NO",
                                 snap.adsManagerFound ? @"YES" : @"NO",
                                 snap.sdkInitialized ? @"YES" : @"NO",
                                 snap.adLoading ? @"YES" : @"NO",
                                 snap.adsAvailable ? @"YES" : @"NO"];
    }];
    return snap;
}

- (void)writeInt32Field:(const char *)fieldName value:(int32_t)val onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass {
    if (!obj || !klass || !self.p_field_set_value) return;
    FieldInfo *f = self.p_class_get_field_from_name(klass, fieldName);
    if (!f) return;
    self.p_field_set_value(obj, f, &val);
}

- (void)invokeVoidMethod:(const char *)methodName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass {
    if (!obj || !klass) return;
    const MethodInfo *m = self.p_class_get_method_from_name(klass, methodName, 0);
    if (!m) {
        self.lastBridgeState = Il2CppBridgeStateMethodNotFound;
        [[ToolkitDebugManager sharedManager] recordRuntimeBridgeStage:@"method_resolution"
                                                               class:nil
                                                              method:[NSString stringWithUTF8String:(methodName ? methodName : "")]
                                                   expectedSignature:@"0 args"
                                                     actualSignature:@"NULL"
                                                                code:@"METHOD_NOT_FOUND"
                                                            severity:ToolkitDiagnosticSeverityError
                                                        runtimeState:@"METHOD_NOT_FOUND"
                                                              result:@"FAILED"];
        return;
    }
    Il2CppObject *exc = NULL;
    self.p_runtime_invoke(m, obj, NULL, &exc);
    if (exc) {
        self.lastBridgeState = Il2CppBridgeStateExecutionFailed;
        [[ToolkitDebugManager sharedManager] recordRuntimeBridgeStage:@"runtime_invocation"
                                                               class:nil
                                                              method:[NSString stringWithUTF8String:(methodName ? methodName : "")]
                                                   expectedSignature:@"0 args"
                                                     actualSignature:@"MANAGED_EXCEPTION"
                                                                code:@"EXECUTION_FAILED"
                                                            severity:ToolkitDiagnosticSeverityError
                                                        runtimeState:@"EXECUTION_FAILED"
                                                              result:@"FAILED"];
    }
}

- (Il2CppObject *)invokeObjectMethod:(const char *)methodName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass {
    if (!obj || !klass) return NULL;
    const MethodInfo *m = self.p_class_get_method_from_name(klass, methodName, 0);
    if (!m) {
        self.lastBridgeState = Il2CppBridgeStateMethodNotFound;
        return NULL;
    }
    Il2CppObject *exc = NULL;
    Il2CppObject *ret = self.p_runtime_invoke(m, obj, NULL, &exc);
    if (exc) {
        self.lastBridgeState = Il2CppBridgeStateExecutionFailed;
        return NULL;
    }
    return ret;
}

- (void)invokeVoidMethod:(const char *)methodName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass withObjectArg:(Il2CppObject *)arg {
    if (!obj || !klass) return;
    const MethodInfo *m = self.p_class_get_method_from_name(klass, methodName, 1);
    if (!m) {
        self.lastBridgeState = Il2CppBridgeStateMethodNotFound;
        return;
    }
    void *params[1] = { arg };
    Il2CppObject *exc = NULL;
    self.p_runtime_invoke(m, obj, params, &exc);
    if (exc) {
        self.lastBridgeState = Il2CppBridgeStateExecutionFailed;
    }
}

- (void)setGameObject:(Il2CppObject *)goObj active:(BOOL)active {
    if (!goObj || ![self isUnityObjectAlive:goObj]) return;
    Il2CppClass *goClass = [self findClassNamespace:"UnityEngine" name:"GameObject"];
    if (!goClass) return;
    const MethodInfo *m = self.p_class_get_method_from_name(goClass, "SetActive", 1);
    if (!m) {
        self.lastBridgeState = Il2CppBridgeStateMethodNotFound;
        return;
    }
    uint8_t val = active ? 1 : 0;
    void *params[1] = { &val };
    Il2CppObject *exc = NULL;
    self.p_runtime_invoke(m, goObj, params, &exc);
    if (exc) {
        self.lastBridgeState = Il2CppBridgeStateExecutionFailed;
    }
}

- (nullable ThrowItemCatalogEntry *)catalogEntryFromItemThrowObj:(Il2CppObject *)itemObj itemClass:(Il2CppClass *)itemClass {
    if (!itemObj || !itemClass) return nil;
    BOOL isGift = [self readBoolField:"isGift" onObject:itemObj ofClass:itemClass fallback:NO];
    if (isGift) return nil;
    NSString *itemId = [self readStringField:"item_id" onObject:itemObj ofClass:itemClass];
    if (itemId.length == 0) return nil;
    int32_t owned = [self readInt32Field:"owned" onObject:itemObj ofClass:itemClass fallback:0];
    int32_t qty = [self readInt32Field:"quantity" onObject:itemObj ofClass:itemClass fallback:0];
    if (MAX(owned, qty) <= 0) return nil;

    ThrowItemCatalogEntry *entry = [[ThrowItemCatalogEntry alloc] init];
    entry.itemId = itemId;
    entry.itemName = [self readStringField:"tem_name" onObject:itemObj ofClass:itemClass] ?: itemId;
    entry.itemInstanceId = [self readStringField:"itemInstanceID" onObject:itemObj ofClass:itemClass] ?: @"";
    entry.owned = owned;
    entry.quantity = qty;
    entry.isGift = NO;
    return entry;
}

- (NSArray<ThrowItemCatalogEntry *> *)collectAvailableThrowItemsLockedWithInGameObj:(nullable Il2CppObject *)inGameObj
                                                                       inGameClass:(nullable Il2CppClass *)inGameClass
                                                                         itemClass:(Il2CppClass *)itemClass
                                                                     modelCheckedOut:(BOOL *)modelCheckedOut
                                                                   modelListCountOut:(NSInteger *)modelListCountOut {
    NSMutableArray<ThrowItemCatalogEntry *> *results = [NSMutableArray array];
    NSMutableSet<NSString *> *seenIds = [NSMutableSet set];
    if (modelCheckedOut) *modelCheckedOut = NO;
    if (modelListCountOut) *modelListCountOut = 0;
    if (!itemClass) return results;

    if (inGameObj && inGameClass) {
        Il2CppObject *selectedObj = [self readObjectField:"itemThrow" onObject:inGameObj ofClass:inGameClass];
        ThrowItemCatalogEntry *selectedEntry = [self catalogEntryFromItemThrowObj:selectedObj itemClass:itemClass];
        if (selectedEntry) {
            [results addObject:selectedEntry];
            [seenIds addObject:selectedEntry.itemId];
        }
    }

    Il2CppClass *throwModelClass = [self findClassNamespace:"" name:"ThrowItemsModel"];
    Il2CppObject *throwModelObj = throwModelClass ? [self findActiveUnityObjectOfClass:throwModelClass] : NULL;
    Il2CppObject *throwListObj = (throwModelObj && [self isUnityObjectAlive:throwModelObj])
        ? [self readObjectField:"listThrowItems" onObject:throwModelObj ofClass:throwModelClass]
        : NULL;
    if (throwListObj) {
        if (modelCheckedOut) *modelCheckedOut = YES;
        Il2CppClass *listCls = self.p_object_get_class(throwListObj);
        int32_t listSize = [self readInt32Field:"_size" onObject:throwListObj ofClass:listCls fallback:0];
        Il2CppArray *listItems = (Il2CppArray *)[self readObjectField:"_items" onObject:throwListObj ofClass:listCls];
        if (listItems && listSize > 0) {
            if (modelListCountOut) *modelListCountOut = listSize;
            uint32_t cap = self.p_array_length(listItems);
            uint32_t cnt = MIN((uint32_t)listSize, MIN(cap, 128U));
            uint32_t hdr = self.p_array_object_header_size ? self.p_array_object_header_size() : 32U;
            Il2CppObject **elems = (Il2CppObject **)((uintptr_t)listItems + hdr);
            for (uint32_t idx = 0; idx < cnt; idx++) {
                ThrowItemCatalogEntry *entry = [self catalogEntryFromItemThrowObj:elems[idx] itemClass:itemClass];
                if (entry && ![seenIds containsObject:entry.itemId]) {
                    [results addObject:entry];
                    [seenIds addObject:entry.itemId];
                }
            }
        }
    }
    return results;
}

- (NSArray<ThrowItemCatalogEntry *> *)fetchAvailableThrowItems {
    __block NSArray<ThrowItemCatalogEntry *> *items = @[];
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) return;
        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppClass *itemClass = [strongSelf findClassNamespace:"" name:"ItemThrow"];
        if (!itemClass) return;
        Il2CppObject *inGameObj = inGameClass ? [strongSelf findActiveUnityObjectOfClass:inGameClass] : NULL;
        items = [strongSelf collectAvailableThrowItemsLockedWithInGameObj:inGameObj
                                                              inGameClass:inGameClass
                                                                itemClass:itemClass
                                                          modelCheckedOut:NULL
                                                        modelListCountOut:NULL];
    }];
    return items;
}

- (Il2CppThrowItemDiagnosticSnapshot *)inspectOrExecuteThrowItemWithEnabled:(BOOL)enabled
                                                            targetSeatIndex:(NSInteger)targetSeatIdx
                                               executeSingleAuthorizedThrow:(BOOL)executeThrow {
    return [self inspectOrExecuteThrowItemWithEnabled:enabled
                                      targetSeatIndex:targetSeatIdx
                                       selectedItemId:nil
                         executeSingleAuthorizedThrow:executeThrow];
}

- (Il2CppThrowItemDiagnosticSnapshot *)inspectOrExecuteThrowItemWithEnabled:(BOOL)enabled
                                                            targetSeatIndex:(NSInteger)targetSeatIdx
                                                             selectedItemId:(nullable NSString *)selectedItemId
                                               executeSingleAuthorizedThrow:(BOOL)executeThrow {
    __block Il2CppThrowItemDiagnosticSnapshot *snap = [[Il2CppThrowItemDiagnosticSnapshot alloc] init];
    snap.targetSeatIndex = targetSeatIdx;
    snap.localZeroBasedSeatIndex = -1;
    snap.targetZeroBasedSeatIndex = -1;
    snap.sendStage = ThrowItemStageIdle;
    if (!enabled) {
        snap.diagnosticCode = ThrowItemDiagModuleDisabled;
        snap.diagnosticDetail = @"MODULE_DISABLED: Spam Throw Item is OFF";
        return snap;
    }

    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            snap.il2cppLoaded = NO;
            snap.diagnosticCode = ThrowItemDiagIl2CppNotReady;
            snap.diagnosticDetail = @"IL2CPP_NOT_READY: UnityFramework IL2CPP symbols not loaded";
            return;
        }
        snap.il2cppLoaded = YES;

        Il2CppClass *portalClass = [strongSelf findClassNamespace:"" name:"RealTimeManagerPortal"];
        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppClass *pcClass = [strongSelf findClassNamespace:"" name:"PlayerController"];
        Il2CppClass *itemClass = [strongSelf findClassNamespace:"" name:"ItemThrow"];
        if (!portalClass || !inGameClass || !pcClass || !itemClass) {
            strongSelf.lastBridgeState = Il2CppBridgeStateClassNotFound;
            snap.diagnosticCode = ThrowItemDiagClassNotResolved;
            snap.diagnosticDetail = @"CLASS_NOT_RESOLVED: Missing RealTimeManagerPortal/InGameDataAdmin/PlayerController/ItemThrow";
            return;
        }

        const MethodInfo *sendThrowMethod = strongSelf.p_class_get_method_from_name(portalClass, "SendThrowItem", 4);
        if (!sendThrowMethod) {
            strongSelf.lastBridgeState = Il2CppBridgeStateMethodNotFound;
            snap.diagnosticCode = ThrowItemDiagMethodNotResolved;
            snap.diagnosticDetail = @"METHOD_NOT_RESOLVED: RealTimeManagerPortal.SendThrowItem(4) missing";
            return;
        }
        if (strongSelf.p_method_get_param_count && strongSelf.p_method_is_generic &&
            (strongSelf.p_method_is_generic(sendThrowMethod) || strongSelf.p_method_get_param_count(sendThrowMethod) != 4)) {
            strongSelf.lastBridgeState = Il2CppBridgeStateSignatureMismatch;
            snap.diagnosticCode = ThrowItemDiagMethodNotResolved;
            snap.diagnosticDetail = @"SIGNATURE_MISMATCH: SendThrowItem expected non-generic 4-arg signature";
            return;
        }

        FieldInfo *itemField = strongSelf.p_class_get_field_from_name(inGameClass, "itemThrow");
        FieldInfo *mineField = strongSelf.p_class_get_field_from_name(inGameClass, "playerControllerMine");
        FieldInfo *rosterField = strongSelf.p_class_get_field_from_name(inGameClass, "lsPlayerController");
        FieldInfo *seatField = strongSelf.p_class_get_field_from_name(pcClass, "SeatIndex");
        FieldInfo *idField = strongSelf.p_class_get_field_from_name(itemClass, "item_id");
        if (!itemField || !mineField || !rosterField || !seatField || !idField) {
            strongSelf.lastBridgeState = Il2CppBridgeStateFieldNotFound;
            snap.diagnosticCode = ThrowItemDiagFieldNotResolved;
            snap.diagnosticDetail = @"FIELD_NOT_RESOLVED: Required ThrowItem/Match field missing";
            return;
        }

        Il2CppObject *portalObj = [strongSelf findActiveUnityObjectOfClass:portalClass];
        Il2CppObject *inGameObj = [strongSelf readObjectField:"_inGameDataAdmin" onObject:portalObj ofClass:portalClass];
        if (!inGameObj) {
            inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        }
        if (!portalObj || !inGameObj || ![strongSelf isUnityObjectAlive:inGameObj] ||
            [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO]) {
            strongSelf.lastBridgeState = Il2CppBridgeStateInvalidObject;
            snap.inMatch = NO;
            snap.diagnosticCode = ThrowItemDiagInvalidMatchState;
            snap.diagnosticDetail = @"INVALID_MATCH_STATE: Portal or InGameDataAdmin inactive";
            return;
        }

        int32_t stage = [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0];
        if (stage <= 0 || stage == 8 || stage == 10) {
            snap.inMatch = NO;
            snap.diagnosticCode = ThrowItemDiagInvalidMatchState;
            snap.diagnosticDetail = [NSString stringWithFormat:@"INVALID_MATCH_STATE: gameStage=%d", stage];
            return;
        }
        snap.inMatch = YES;

        Il2CppObject *pcMine = [strongSelf readObjectField:"playerControllerMine" onObject:inGameObj ofClass:inGameClass];
        int32_t localSeat = (pcMine && [strongSelf isUnityObjectAlive:pcMine])
            ? [strongSelf readInt32Field:"SeatIndex" onObject:pcMine ofClass:pcClass fallback:0]
            : 0;
        snap.localSeatIndex = localSeat;
        if (localSeat <= 0) {
            snap.diagnosticCode = ThrowItemDiagInvalidMatchState;
            snap.diagnosticDetail = @"INVALID_MATCH_STATE: Local player seat not assigned";
            return;
        }

        // Resolve 0-based local PlayerData.seatIdx (used by SendThrowItem & GameMiscController.OnShowItemThrowAsync)
        Il2CppClass *pdClass = [strongSelf findClassNamespace:"" name:"PlayerData"];
        int32_t localZeroIdx = localSeat - 1;
        if (pdClass) {
            Il2CppObject *minePd = [strongSelf readObjectField:"playerData" onObject:pcMine ofClass:pcClass];
            if (minePd) {
                int32_t pdSeat = [strongSelf readInt32Field:"seatIdx" onObject:minePd ofClass:pdClass fallback:-1];
                if (pdSeat >= 0) {
                    localZeroIdx = pdSeat;
                }
            }
        }
        snap.localZeroBasedSeatIndex = localZeroIdx;

        // Collect owned non-gift items from InGameDataAdmin.itemThrow & ThrowItemsModel.listThrowItems
        BOOL modelChecked = NO;
        NSInteger modelListCount = 0;
        NSArray<ThrowItemCatalogEntry *> *catalog = [strongSelf collectAvailableThrowItemsLockedWithInGameObj:inGameObj
                                                                                                   inGameClass:inGameClass
                                                                                                     itemClass:itemClass
                                                                                               modelCheckedOut:&modelChecked
                                                                                             modelListCountOut:&modelListCount];

        ThrowItemCatalogEntry *chosen = nil;
        if (selectedItemId.length > 0) {
            for (ThrowItemCatalogEntry *entry in catalog) {
                if ([entry.itemId isEqualToString:selectedItemId]) {
                    chosen = entry;
                    break;
                }
            }
            if (!chosen) {
                snap.selectedItemId = selectedItemId;
                snap.diagnosticCode = ThrowItemDiagItemNotAvailable;
                snap.diagnosticDetail = [NSString stringWithFormat:@"ITEM_NOT_AVAILABLE: Selected item '%@' not owned/valid — please re-select", selectedItemId];
                return;
            }
        } else {
            chosen = catalog.firstObject;
        }

        if (!chosen || chosen.itemId.length == 0 || [chosen availableCount] <= 0) {
            snap.diagnosticCode = ThrowItemDiagItemNotAvailable;
            if (modelChecked && modelListCount == 0) {
                snap.diagnosticDetail = @"ITEM_NOT_AVAILABLE: ThrowItemsModel.listThrowItems empty (NO_OWNED_ITEMS)";
            } else if (modelChecked) {
                snap.diagnosticDetail = @"ITEM_NOT_AVAILABLE: No owned/quantity > 0 item in InGameDataAdmin.itemThrow or ThrowItemsModel";
            } else {
                snap.diagnosticDetail = @"ITEM_NOT_AVAILABLE: InGameDataAdmin.itemThrow unselected & ThrowItemsModel unavailable";
            }
            return;
        }

        NSString *itemId = chosen.itemId;
        snap.selectedItemId = chosen.itemId;
        snap.selectedItemName = chosen.itemName;
        snap.ownedQuantity = [chosen availableCount];

        // Resolve 0-based target index in lsPlayerController[] matching 1-based SeatIndex == targetSeatIdx
        BOOL targetFound = NO;
        BOOL localIndexAlive = NO;
        int32_t targetZeroIdx = -1;
        Il2CppObject *listObj = [strongSelf readObjectField:"lsPlayerController" onObject:inGameObj ofClass:inGameClass];
        if (listObj && targetSeatIdx >= 1 && targetSeatIdx <= 16) {
            Il2CppArray *arr = (Il2CppArray *)listObj;
            uint32_t len = MIN(strongSelf.p_array_length(arr), 32U);
            uint32_t hdr = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32U;
            Il2CppObject **elems = (Il2CppObject **)((uintptr_t)arr + hdr);
            if (localZeroIdx >= 0 && (uint32_t)localZeroIdx < len) {
                Il2CppObject *fromPc = elems[localZeroIdx];
                localIndexAlive = (fromPc != NULL && [strongSelf isUnityObjectAlive:fromPc]);
            }
            for (uint32_t i = 0; i < len; i++) {
                Il2CppObject *pc = elems[i];
                if (!pc || ![strongSelf isUnityObjectAlive:pc]) continue;
                int32_t seat = [strongSelf readInt32Field:"SeatIndex" onObject:pc ofClass:pcClass fallback:0];
                if (seat == (int32_t)targetSeatIdx) {
                    targetFound = YES;
                    targetZeroIdx = (int32_t)i;
                    break;
                }
            }
        }
        snap.targetZeroBasedSeatIndex = targetZeroIdx;
        if (!targetFound || targetZeroIdx < 0 || !localIndexAlive) {
            snap.diagnosticCode = ThrowItemDiagInvalidTarget;
            snap.diagnosticDetail = !localIndexAlive
                ? [NSString stringWithFormat:@"INVALID_TARGET: Local slot [%d] inactive in lsPlayerController", localZeroIdx]
                : [NSString stringWithFormat:@"INVALID_TARGET: Seat %ld not active in roster", (long)targetSeatIdx];
            return;
        }

        if (!executeThrow) {
            snap.diagnosticCode = ThrowItemDiagActionSucceeded;
            snap.diagnosticDetail = [NSString stringWithFormat:@"READY: %@ (qty=%ld) seat %ld[%d] -> %ld[%d]",
                                     chosen.itemName, (long)snap.ownedQuantity,
                                     (long)localSeat, localZeroIdx, (long)targetSeatIdx, targetZeroIdx];
            return;
        }

        if (!strongSelf.p_string_new) {
            snap.diagnosticCode = ThrowItemDiagUnknownFailure;
            snap.diagnosticDetail = @"UNKNOWN_FAILURE: il2cpp_string_new symbol missing";
            return;
        }
        int32_t seatFromArg = localZeroIdx;
        int32_t seatToArg = targetZeroIdx;
        Il2CppString *itemIdStr = strongSelf.p_string_new([itemId UTF8String]);
        int32_t qtyArg = 1;
        void *params[4] = { &seatFromArg, &seatToArg, itemIdStr, &qtyArg };
        Il2CppObject *exc = NULL;
        strongSelf.p_runtime_invoke(sendThrowMethod, portalObj, params, &exc);
        if (exc) {
            strongSelf.lastBridgeState = Il2CppBridgeStateExecutionFailed;
            snap.actionInvoked = NO;
            snap.sendStage = ThrowItemStageRejected;
            snap.diagnosticCode = ThrowItemDiagActionRejected;
            snap.diagnosticDetail = @"ACTION_REJECTED: SendThrowItem raised managed exception";
            return;
        }
        strongSelf.lastBridgeState = Il2CppBridgeStateExecutionConfirmed;
        snap.actionInvoked = YES;
        snap.sendStage = ThrowItemStageRequestSent;
        snap.visualDispatched = YES;
        snap.diagnosticCode = ThrowItemDiagActionSucceeded;
        snap.diagnosticDetail = [NSString stringWithFormat:@"REQUEST_SENT & LOCAL_VISUAL_DISPATCHED: %@ (idx %d -> %d); awaiting ResponseThrowStuff",
                                 chosen.itemName, seatFromArg, seatToArg];
    }];
    return snap;
}

- (void)ensureChatTrackingStorage {
    if (!self.trackedAnonMsgHandles) {
        self.trackedAnonMsgHandles = [NSMutableDictionary dictionary];
    }
}

- (void)dealloc {
    [self clearTrackedAnonHandlesLocked];
}

- (void)clearTrackedAnonHandlesLocked {
    if (self.p_gchandle_free && self.trackedAnonMsgHandles.count > 0) {
        for (NSNumber *handleNum in self.trackedAnonMsgHandles.allValues) {
            uintptr_t handle = (uintptr_t)[handleNum unsignedLongLongValue];
            if (handle != 0) {
                self.p_gchandle_free(handle);
            }
        }
    }
    [self.trackedAnonMsgHandles removeAllObjects];
    self.trackedAnonChatControllerPtr = 0;
}

- (BOOL)isChatControllerUiReadyForReload:(Il2CppObject *)chatCtrl ofClass:(Il2CppClass *)chatCtrlClass {
    if (!chatCtrl || !chatCtrlClass) return NO;
    Il2CppObject *scrollerObj = [self readObjectField:"_enhancedScroller" onObject:chatCtrl ofClass:chatCtrlClass];
    Il2CppObject *chatCanvasObj = [self readObjectField:"_rectChatCanvas" onObject:chatCtrl ofClass:chatCtrlClass];
    Il2CppObject *checkTxtObj = [self readObjectField:"_txtCheckTextSize" onObject:chatCtrl ofClass:chatCtrlClass];
    return (scrollerObj != NULL && [self isUnityObjectAlive:scrollerObj] &&
            chatCanvasObj != NULL && [self isUnityObjectAlive:chatCanvasObj] &&
            checkTxtObj != NULL && [self isUnityObjectAlive:checkTxtObj]);
}

- (BOOL)applyFirstNightCurtainRemovalWithEnabled:(BOOL)enabled
                                    updatedCount:(NSUInteger *)updatedCount
                                diagnosticDetail:(NSString * _Nullable *)diagnosticDetail {
    if (updatedCount) *updatedCount = 0;
    if (!enabled) {
        if (diagnosticDetail) *diagnosticDetail = @"CURTAIN_OFF: Default first-night curtain active";
        return NO;
    }

    __block BOOL success = NO;
    __block NSUInteger hiddenCards = 0;
    __block NSString *detail = @"CURTAIN_IDLE: Pending";

    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            detail = @"IL2CPP_NOT_READY: UnityFramework IL2CPP symbols not loaded";
            return;
        }

        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppClass *pcClass = [strongSelf findClassNamespace:"" name:"PlayerController"];
        Il2CppClass *goClass = [strongSelf findClassNamespace:"UnityEngine" name:"GameObject"];
        if (!inGameClass || !pcClass || !goClass) {
            strongSelf.lastBridgeState = Il2CppBridgeStateClassNotFound;
            detail = @"CLASS_NOT_RESOLVED: Missing InGameDataAdmin/PlayerController/GameObject";
            return;
        }

        const MethodInfo *hideMethod = strongSelf.p_class_get_method_from_name(pcClass, "HideCurtainFirstNight", 0);
        const MethodInfo *activeSelfMethod = strongSelf.p_class_get_method_from_name(goClass, "get_activeSelf", 0);
        FieldInfo *rosterField = strongSelf.p_class_get_field_from_name(inGameClass, "lsPlayerController");
        FieldInfo *curtainField = strongSelf.p_class_get_field_from_name(pcClass, "_goCurtainFirstNight");
        if (!hideMethod || !activeSelfMethod || !rosterField || !curtainField) {
            strongSelf.lastBridgeState = Il2CppBridgeStateMethodNotFound;
            detail = @"SYMBOL_NOT_RESOLVED: HideCurtainFirstNight/_goCurtainFirstNight missing";
            return;
        }

        Il2CppObject *inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        if (!inGameObj || ![strongSelf isUnityObjectAlive:inGameObj] ||
            [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO]) {
            strongSelf.lastBridgeState = Il2CppBridgeStateInvalidObject;
            detail = @"INACTIVE_MATCH: InGameDataAdmin unavailable (Lobby)";
            return;
        }

        int32_t stage = [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0];
        if (stage < 2 || stage > 7) {
            detail = [NSString stringWithFormat:@"STAGE_GUARD: Waiting for match stage (stage=%d)", stage];
            return;
        }

        Il2CppObject *listObj = [strongSelf readObjectField:"lsPlayerController" onObject:inGameObj ofClass:inGameClass];
        if (!listObj) {
            detail = @"ROSTER_UNAVAILABLE: lsPlayerController is NULL";
            return;
        }

        // InGameDataAdmin.lsPlayerController is a C# array (PlayerController[])
        uint32_t arrLen = strongSelf.p_array_length((Il2CppArray *)listObj);
        if (arrLen == 0) {
            detail = @"ROSTER_EMPTY: No active player cards";
            return;
        }
        uint32_t headerSize = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32;
        Il2CppObject **slots = (Il2CppObject **)((uintptr_t)listObj + headerSize);
        int32_t limit = (int32_t)MIN(arrLen, 32U);

        for (int32_t i = 0; i < limit; i++) {
            Il2CppObject *pcObj = slots[i];
            if (!pcObj || ![strongSelf isUnityObjectAlive:pcObj]) continue;
            Il2CppObject *curtainGo = [strongSelf readObjectField:"_goCurtainFirstNight" onObject:pcObj ofClass:pcClass];
            if (!curtainGo || ![strongSelf isUnityObjectAlive:curtainGo]) continue;

            Il2CppObject *activeExc = NULL;
            Il2CppObject *activeRes = strongSelf.p_runtime_invoke(activeSelfMethod, curtainGo, NULL, &activeExc);
            if (activeExc || !activeRes) continue;
            uint8_t isActive = *(uint8_t *)strongSelf.p_object_unbox(activeRes);
            if (!isActive) continue;

            Il2CppObject *hideExc = NULL;
            strongSelf.p_runtime_invoke(hideMethod, pcObj, NULL, &hideExc);
            if (!hideExc) {
                hiddenCards++;
            }
        }

        strongSelf.lastBridgeState = Il2CppBridgeStateExecutionConfirmed;
        success = YES;
        detail = [NSString stringWithFormat:@"CURTAIN_REMOVED: %lu card(s) hidden (Night stage=3)",
                  (unsigned long)hiddenCards];
    }];

    if (updatedCount) *updatedCount = hiddenCards;
    if (diagnosticDetail) *diagnosticDetail = detail;
    return success;
}

- (F002MatchSnapshot *)captureF002MatchStateSnapshot {
    __block F002MatchSnapshot *snap = [[F002MatchSnapshot alloc] init];
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            snap.il2cppLoaded = NO;
            snap.diagnosticDetail = @"IL2CPP_NOT_READY";
            return;
        }
        snap.il2cppLoaded = YES;

        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppClass *pcClass = [strongSelf findClassNamespace:"" name:"PlayerController"];
        if (!inGameClass) {
            snap.diagnosticDetail = @"CLASS_NOT_FOUND: InGameDataAdmin";
            return;
        }
        Il2CppObject *inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        if (!inGameObj || ![strongSelf isUnityObjectAlive:inGameObj]) {
            snap.inMatch = NO;
            Il2CppClass *homeClass = [strongSelf findClassNamespace:"" name:"HomeController"];
            Il2CppObject *homeObj = homeClass ? [strongSelf findActiveUnityObjectOfClass:homeClass] : NULL;
            snap.homeReady = (homeObj != NULL && [strongSelf isUnityObjectAlive:homeObj]);
            snap.diagnosticDetail = snap.homeReady
                ? @"HOME_READY: HomeController active"
                : @"NO_ACTIVE_MATCH: Lobby or InGameDataAdmin inactive";
            return;
        }

        snap.isQuitting = [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO];
        snap.gameStage = [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0];
        snap.realtimeConnectionState = [strongSelf readInt32Field:"_realtimeConnectionState" onObject:inGameObj ofClass:inGameClass fallback:0];
        snap.inMatch = (!snap.isQuitting && snap.gameStage > 0 && snap.gameStage != 8 && snap.gameStage != 10);
        if (!snap.inMatch) {
            Il2CppClass *homeClass = [strongSelf findClassNamespace:"" name:"HomeController"];
            Il2CppObject *homeObj = homeClass ? [strongSelf findActiveUnityObjectOfClass:homeClass] : NULL;
            snap.homeReady = (homeObj != NULL && [strongSelf isUnityObjectAlive:homeObj]);
        }

        Il2CppObject *matchingObj = [strongSelf readObjectField:"matchingData" onObject:inGameObj ofClass:inGameClass];
        if (matchingObj) {
            Il2CppClass *matchClass = strongSelf.p_object_get_class(matchingObj);
            NSString *mid = [strongSelf readStringField:"matchId" onObject:matchingObj ofClass:matchClass];
            if (mid.length > 0) {
                snap.matchId = mid;
            }
        }

        Il2CppObject *pcMine = [strongSelf readObjectField:"playerControllerMine" onObject:inGameObj ofClass:inGameClass];
        if (pcMine && pcClass && [strongSelf isUnityObjectAlive:pcMine]) {
            snap.localPlayerDead = [strongSelf readBoolField:"isDead" onObject:pcMine ofClass:pcClass fallback:NO];
            snap.localSeatIndex = [strongSelf readInt32Field:"SeatIndex" onObject:pcMine ofClass:pcClass fallback:-1];
        }

        snap.diagnosticDetail = [NSString stringWithFormat:@"stage=%ld conn=%@ dead=%@",
                                 (long)snap.gameStage,
                                 [F002OutToHomeModels labelForConnectionState:snap.realtimeConnectionState],
                                 snap.localPlayerDead ? @"YES" : @"NO"];
    }];
    return snap;
}

- (BOOL)executeF002OutToHomeWithoutQuitMessageWithSnapshot:(F002MatchSnapshot * _Nullable *)snapshotOut
                                          diagnosticDetail:(NSString * _Nullable *)detailOut {
    F002MatchSnapshot *snap = [self captureF002MatchStateSnapshot];
    if (snapshotOut) *snapshotOut = snap;

    if (!snap.il2cppLoaded) {
        if (detailOut) *detailOut = @"OUT_HOME_ERROR: IL2CPP runtime not ready";
        return NO;
    }
    if (!snap.inMatch) {
        if (detailOut) *detailOut = @"OUT_HOME_ERROR: Not in an active match";
        return NO;
    }

    __block BOOL dispatched = NO;
    __block NSString *detail = @"OUT_HOME_ERROR: Unknown failure";
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            detail = @"OUT_HOME_ERROR: Bridge unavailable";
            return;
        }
        Il2CppClass *evClass = [strongSelf findClassNamespace:"" name:"InGameEventManager"];
        if (!evClass) {
            strongSelf.lastBridgeState = Il2CppBridgeStateClassNotFound;
            detail = @"OUT_HOME_ERROR: InGameEventManager class not found";
            return;
        }
        Il2CppObject *evObj = [strongSelf findActiveUnityObjectOfClass:evClass];
        if (!evObj || ![strongSelf isUnityObjectAlive:evObj]) {
            strongSelf.lastBridgeState = Il2CppBridgeStateInvalidObject;
            detail = @"OUT_HOME_ERROR: InGameEventManager instance inactive";
            return;
        }
        const MethodInfo *quitMethod = strongSelf.p_class_get_method_from_name(evClass, "OnEventPlayerWantToQuit", 1);
        if (!quitMethod) {
            strongSelf.lastBridgeState = Il2CppBridgeStateMethodNotFound;
            detail = @"OUT_HOME_ERROR: OnEventPlayerWantToQuit(1) not resolved";
            return;
        }

        // Invoke OnEventPlayerWantToQuit(false) WITHOUT SendQuitGameMessage / ActionReportSuicidal(10)
        uint8_t isEndGame = 0;
        void *params[1] = { &isEndGame };
        Il2CppObject *exc = NULL;
        strongSelf.p_runtime_invoke(quitMethod, evObj, params, &exc);
        if (exc) {
            strongSelf.lastBridgeState = Il2CppBridgeStateExecutionFailed;
            detail = @"OUT_HOME_ERROR: Exception in OnEventPlayerWantToQuit(false)";
            return;
        }

        // Trigger RealTimeManagerPortal.WaitGameConnectionCleanUpAndBackToHome() so scene transitions back to Home
        BOOL cleanupStarted = NO;
        Il2CppClass *rtmClass = [strongSelf findClassNamespace:"" name:"RealTimeManagerPortal"];
        Il2CppObject *rtmObj = rtmClass ? [strongSelf findActiveUnityObjectOfClass:rtmClass] : NULL;
        if (rtmObj && [strongSelf isUnityObjectAlive:rtmObj]) {
            const MethodInfo *cleanupMethod = strongSelf.p_class_get_method_from_name(rtmClass, "WaitGameConnectionCleanUpAndBackToHome", 0);
            if (cleanupMethod) {
                Il2CppObject *cleanupExc = NULL;
                strongSelf.p_runtime_invoke(cleanupMethod, rtmObj, NULL, &cleanupExc);
                cleanupStarted = (cleanupExc == NULL);
            }
        }

        snap.voluntaryLeaveEventSent = NO;
        snap.disconnectTriggered = YES;
        strongSelf.lastBridgeState = Il2CppBridgeStateExecutionConfirmed;
        dispatched = YES;
        detail = cleanupStarted
            ? @"DISCONNECT_DISPATCHED: OnEventPlayerWantToQuit(false) + WaitGameConnectionCleanUpAndBackToHome invoked"
            : @"DISCONNECT_DISPATCHED: OnEventPlayerWantToQuit(false) invoked (fallback BackToMenuScene armed)";
    }];

    if (detailOut) *detailOut = detail;
    return dispatched;
}

- (BOOL)forceF002BackToMenuSceneFallback {
    __block BOOL invoked = NO;
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) return;

        Il2CppClass *uiUtilClass = [strongSelf findClassNamespace:"" name:"UtilityUI"];
        if (uiUtilClass) {
            const MethodInfo *hideLoading = strongSelf.p_class_get_method_from_name(uiUtilClass, "ShowLoadingWaiting", 2);
            BOOL sigValid = (hideLoading != NULL &&
                             (!strongSelf.p_method_is_generic || !strongSelf.p_method_is_generic(hideLoading)) &&
                             (!strongSelf.p_method_get_param_count || strongSelf.p_method_get_param_count(hideLoading) == 2));
            if (sigValid) {
                uint8_t show = 0;
                Il2CppString *ownerStr = strongSelf.p_string_new ? strongSelf.p_string_new("") : NULL;
                void *args[2] = { &show, ownerStr };
                Il2CppObject *exc = NULL;
                strongSelf.p_runtime_invoke(hideLoading, NULL, args, &exc);
            }
        }

        Il2CppClass *mmClass = [strongSelf findClassNamespace:"" name:"HloMatchmaking"];
        Il2CppObject *mmObj = mmClass ? [strongSelf findActiveUnityObjectOfClass:mmClass] : NULL;
        if (mmObj && [strongSelf isUnityObjectAlive:mmObj]) {
            const MethodInfo *backMethod = strongSelf.p_class_get_method_from_name(mmClass, "BackToMenuScene", 2);
            if (backMethod) {
                int32_t reason = 6;
                uint8_t needReset = 1;
                void *args[2] = { &reason, &needReset };
                Il2CppObject *exc = NULL;
                strongSelf.p_runtime_invoke(backMethod, mmObj, args, &exc);
                invoked = (exc == NULL);
            }
        }
    }];
    return invoked;
}

- (NSArray<AnonymousIdentityEntry *> *)inspectAndApplyAnonymousIdentityDisplayWithEnabled:(BOOL)enabled
                                                                         diagnosticDetail:(NSString * _Nullable *)detailOut {
    __block NSMutableArray<AnonymousIdentityEntry *> *entries = [NSMutableArray array];
    __block NSString *detail = @"OFF (default chat display)";
    if (!enabled) {
        if (detailOut) *detailOut = detail;
        return entries;
    }

    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            detail = @"IL2CPP_NOT_READY";
            return;
        }

        Il2CppClass *chatCtrlClass = [strongSelf findClassNamespace:"" name:"InGameChatLogController"];
        Il2CppClass *viewDataClass = [strongSelf findClassNamespace:"" name:"MessageLogViewData"];
        Il2CppClass *msgInGameClass = [strongSelf findClassNamespace:"" name:"MessageLogInGame"];
        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppClass *pcClass = [strongSelf findClassNamespace:"" name:"PlayerController"];
        Il2CppClass *pdClass = [strongSelf findClassNamespace:"" name:"PlayerData"];
        if (!chatCtrlClass || !viewDataClass || !msgInGameClass || !inGameClass || !pcClass || !pdClass) {
            detail = @"CLASS_NOT_FOUND";
            return;
        }

        [strongSelf ensureChatTrackingStorage];
        Il2CppObject *chatCtrl = [strongSelf findActiveUnityObjectOfClass:chatCtrlClass];
        Il2CppObject *inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        if (!chatCtrl || ![strongSelf isUnityObjectAlive:chatCtrl] ||
            !inGameObj || ![strongSelf isUnityObjectAlive:inGameObj] ||
            [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO]) {
            [strongSelf clearTrackedAnonHandlesLocked];
            detail = @"INACTIVE_MATCH (Lobby)";
            return;
        }

        if (strongSelf.trackedAnonChatControllerPtr != 0 &&
            strongSelf.trackedAnonChatControllerPtr != (uintptr_t)chatCtrl) {
            [strongSelf clearTrackedAnonHandlesLocked];
        }
        strongSelf.trackedAnonChatControllerPtr = (uintptr_t)chatCtrl;

        int32_t stage = [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0];
        if (stage < 3 || stage > 7) {
            [strongSelf clearTrackedAnonHandlesLocked];
            detail = [NSString stringWithFormat:@"STAGE_GUARD (stage=%d)", stage];
            return;
        }

        uint32_t hdr = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32;

        // Build verified playerId -> SeatIndex map from lsPlayerController (PlayerController[] C# array)
        NSMutableDictionary<NSString *, NSNumber *> *playerIdToSeat = [NSMutableDictionary dictionary];
        Il2CppObject *rosterObj = [strongSelf readObjectField:"lsPlayerController" onObject:inGameObj ofClass:inGameClass];
        if (rosterObj) {
            uint32_t rCap = strongSelf.p_array_length((Il2CppArray *)rosterObj);
            int32_t rLimit = (int32_t)MIN(rCap, 32U);
            Il2CppObject **rSlots = (Il2CppObject **)((uintptr_t)rosterObj + hdr);
            for (int32_t r = 0; r < rLimit; r++) {
                Il2CppObject *pcObj = rSlots[r];
                if (!pcObj || ![strongSelf isUnityObjectAlive:pcObj]) continue;
                Il2CppObject *pdObj = [strongSelf readObjectField:"playerData" onObject:pcObj ofClass:pcClass];
                if (!pdObj) continue;
                NSString *pid = [strongSelf readStringField:"id" onObject:pdObj ofClass:pdClass];
                int32_t sIdx = [strongSelf readInt32Field:"seatIdx" onObject:pdObj ofClass:pdClass fallback:-1];
                if (pid.length > 0 && sIdx >= 0 && sIdx < 32) {
                    playerIdToSeat[pid] = @(sIdx);
                }
            }
        }

        Il2CppObject *listViewDataObj = [strongSelf readObjectField:"_lsMessageViewData" onObject:chatCtrl ofClass:chatCtrlClass];
        if (!listViewDataObj) {
            detail = @"NO_CHAT_VIEW_DATA";
            return;
        }
        Il2CppClass *listViewDataClass = strongSelf.p_object_get_class(listViewDataObj);
        Il2CppObject *viewItemsObj = [strongSelf readObjectField:"_items" onObject:listViewDataObj ofClass:listViewDataClass];
        int32_t viewSize = [strongSelf readInt32Field:"_size" onObject:listViewDataObj ofClass:listViewDataClass fallback:0];
        if (!viewItemsObj || viewSize <= 0) {
            detail = @"NO_MESSAGES_YET";
            return;
        }

        uint32_t rowCap = strongSelf.p_array_length((Il2CppArray *)viewItemsObj);
        uint32_t rowCount = MIN((uint32_t)viewSize, rowCap);
        Il2CppObject **rowElems = (Il2CppObject **)((uintptr_t)viewItemsObj + hdr);

        FieldInfo *hideSeatField = strongSelf.p_class_get_field_from_name(msgInGameClass, "isHideSeat");
        BOOL changedUiMask = NO;
        NSUInteger resolvedCount = 0;
        NSUInteger maskedCount = 0;

        for (uint32_t i = 0; i < rowCount; i++) {
            Il2CppObject *rowObj = rowElems[i];
            if (!rowObj) continue;
            Il2CppObject *innerList = [strongSelf readObjectField:"_lsMessage" onObject:rowObj ofClass:viewDataClass];
            if (!innerList) continue;
            Il2CppClass *innerClass = strongSelf.p_object_get_class(innerList);
            Il2CppObject *innerItems = [strongSelf readObjectField:"_items" onObject:innerList ofClass:innerClass];
            int32_t innerSize = [strongSelf readInt32Field:"_size" onObject:innerList ofClass:innerClass fallback:0];
            if (!innerItems || innerSize <= 0) continue;

            uint32_t mCap = strongSelf.p_array_length((Il2CppArray *)innerItems);
            uint32_t mCount = MIN((uint32_t)innerSize, mCap);
            Il2CppObject **msgElems = (Il2CppObject **)((uintptr_t)innerItems + hdr);

            for (uint32_t j = 0; j < mCount; j++) {
                Il2CppObject *msgObj = msgElems[j];
                if (!msgObj) continue;

                int32_t chanel = [strongSelf readInt32Field:"chanel" onObject:msgObj ofClass:msgInGameClass fallback:2];
                BOOL isHideSeat = [strongSelf readBoolField:"isHideSeat" onObject:msgObj ofClass:msgInGameClass fallback:NO];
                BOOL isTargetRoleChannel = (chanel == 4 || chanel == 5 || chanel == 6 || isHideSeat);
                if (!isTargetRoleChannel) continue;

                int32_t rawSeat = [strongSelf readInt32Field:"seatIdx" onObject:msgObj ofClass:msgInGameClass fallback:-1];
                NSString *senderId = [strongSelf readStringField:"playerId" onObject:msgObj ofClass:msgInGameClass];
                NSString *senderName = [strongSelf readStringField:"displayNameToShow" onObject:msgObj ofClass:msgInGameClass];
                if (senderName.length == 0) {
                    senderName = [strongSelf readStringField:"displayName" onObject:msgObj ofClass:msgInGameClass];
                }

                NSInteger verifiedSeat = -1;
                if (rawSeat >= 0 && rawSeat < 32) {
                    verifiedSeat = rawSeat;
                } else if (senderId.length > 0 && playerIdToSeat[senderId] != nil) {
                    NSInteger mappedSeat = [playerIdToSeat[senderId] integerValue];
                    if (mappedSeat >= 0 && mappedSeat < 32) {
                        verifiedSeat = mappedSeat;
                    }
                }

                AnonymousIdentityEntry *entry = [[AnonymousIdentityEntry alloc] init];
                entry.channel = chanel;
                entry.rawSeatIndex = rawSeat;
                entry.senderId = senderId ?: @"";
                entry.senderName = senderName.length > 0 ? senderName : @"Unknown";
                entry.isHideSeat = isHideSeat;

                if (verifiedSeat >= 0) {
                    entry.displaySeatNumber = verifiedSeat + 1;
                    entry.status = AnonymousIdentityStatusResolved;
                    resolvedCount++;

                    // Only unmask UI flag when valid non-negative seat was legitimately sent by server
                    if (isHideSeat && hideSeatField && strongSelf.p_field_set_value) {
                        if (strongSelf.p_gchandle_new && strongSelf.p_gchandle_get_target && strongSelf.p_gchandle_free) {
                            NSString *msgPtrKey = [NSString stringWithFormat:@"%p", msgObj];
                            if (!strongSelf.trackedAnonMsgHandles[msgPtrKey]) {
                                uintptr_t gc = strongSelf.p_gchandle_new(msgObj, false);
                                if (gc != 0) {
                                    strongSelf.trackedAnonMsgHandles[msgPtrKey] = @((unsigned long long)gc);
                                }
                            }
                        }
                        uint8_t zero = 0;
                        strongSelf.p_field_set_value(msgObj, hideSeatField, &zero);
                        changedUiMask = YES;
                    }
                } else if (senderId.length > 0) {
                    entry.status = AnonymousIdentityStatusUnmapped;
                    maskedCount++;
                } else {
                    entry.status = AnonymousIdentityStatusServerMasked;
                    maskedCount++;
                }

                [entries addObject:entry];
                if (entries.count > 20) {
                    [entries removeObjectAtIndex:0];
                }
            }
        }

        if (changedUiMask && [strongSelf isChatControllerUiReadyForReload:chatCtrl ofClass:chatCtrlClass]) {
            const MethodInfo *reloadMethod = strongSelf.p_class_get_method_from_name(chatCtrlClass, "Reload", 0);
            BOOL reloadValid = (reloadMethod != NULL &&
                                (!strongSelf.p_method_is_generic || !strongSelf.p_method_is_generic(reloadMethod)) &&
                                (!strongSelf.p_method_get_param_count || strongSelf.p_method_get_param_count(reloadMethod) == 0));
            if (reloadValid) {
                Il2CppObject *exc = NULL;
                strongSelf.p_runtime_invoke(reloadMethod, chatCtrl, NULL, &exc);
            }
        }

        detail = [NSString stringWithFormat:@"Resolved=%lu | ServerMasked/Unmapped=%lu",
                  (unsigned long)resolvedCount, (unsigned long)maskedCount];
    }];

    if (detailOut) *detailOut = detail;
    return [entries copy];
}

- (void)restoreAnonymousIdentityMaskIfNeeded {
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || strongSelf.trackedAnonMsgHandles.count == 0) return;
        if (![strongSelf ensureResolved] || !strongSelf.p_gchandle_get_target) {
            [strongSelf clearTrackedAnonHandlesLocked];
            return;
        }

        Il2CppClass *msgInGameClass = [strongSelf findClassNamespace:"" name:"MessageLogInGame"];
        Il2CppClass *chatCtrlClass = [strongSelf findClassNamespace:"" name:"InGameChatLogController"];
        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        FieldInfo *hideSeatField = msgInGameClass ? strongSelf.p_class_get_field_from_name(msgInGameClass, "isHideSeat") : NULL;

        BOOL restoredAny = NO;
        if (hideSeatField && strongSelf.p_field_set_value) {
            uint8_t one = 1;
            for (NSNumber *handleNum in strongSelf.trackedAnonMsgHandles.allValues) {
                uintptr_t handle = (uintptr_t)[handleNum unsignedLongLongValue];
                if (handle == 0) continue;
                Il2CppObject *msgObj = strongSelf.p_gchandle_get_target(handle);
                if (msgObj) {
                    strongSelf.p_field_set_value(msgObj, hideSeatField, &one);
                    restoredAny = YES;
                }
            }
        }

        [strongSelf clearTrackedAnonHandlesLocked];

        if (restoredAny && chatCtrlClass && inGameClass) {
            Il2CppObject *chatCtrl = [strongSelf findActiveUnityObjectOfClass:chatCtrlClass];
            Il2CppObject *inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
            int32_t stage = inGameObj ? [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0] : 0;
            if (chatCtrl && [strongSelf isUnityObjectAlive:chatCtrl] &&
                inGameObj && [strongSelf isUnityObjectAlive:inGameObj] &&
                ![strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO] &&
                stage >= 3 && stage <= 7 &&
                [strongSelf isChatControllerUiReadyForReload:chatCtrl ofClass:chatCtrlClass]) {
                const MethodInfo *reloadMethod = strongSelf.p_class_get_method_from_name(chatCtrlClass, "Reload", 0);
                BOOL reloadValid = (reloadMethod != NULL &&
                                    (!strongSelf.p_method_is_generic || !strongSelf.p_method_is_generic(reloadMethod)) &&
                                    (!strongSelf.p_method_get_param_count || strongSelf.p_method_get_param_count(reloadMethod) == 0));
                if (reloadValid) {
                    Il2CppObject *exc = NULL;
                    strongSelf.p_runtime_invoke(reloadMethod, chatCtrl, NULL, &exc);
                }
            }
        }
    }];
}

#pragma mark - SpamChat Runtime Bridge (5.41.1874)

- (SpamChatRuntimeSnapshot *)captureSpamChatSnapshotForMessage:(nullable NSString *)message {
    SpamChatRuntimeSnapshot *snap = [[SpamChatRuntimeSnapshot alloc] init];
    if ([Il2CppRuntimeBridge isApplicationTerminating]) {
        snap.reason = @"Application terminating";
        return snap;
    }

    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            snap.reason = @"IL2CPP runtime not ready";
            return;
        }
        snap.il2cppLoaded = YES;

        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppClass *chatCtrlClass = [strongSelf findClassNamespace:"" name:"InGameChatLogController"];
        Il2CppClass *miscCtrlClass = [strongSelf findClassNamespace:"" name:"GameMiscController"];
        Il2CppClass *pcClass = [strongSelf findClassNamespace:"" name:"PlayerController"];
        Il2CppClass *pdClass = [strongSelf findClassNamespace:"" name:"PlayerData"];
        Il2CppClass *viewDataClass = [strongSelf findClassNamespace:"" name:"MessageLogViewData"];
        Il2CppClass *msgInGameClass = [strongSelf findClassNamespace:"" name:"MessageLogInGame"];
        if (!inGameClass || !chatCtrlClass || !miscCtrlClass || !pcClass || !pdClass || !viewDataClass || !msgInGameClass) {
            snap.reason = @"Required chat IL2CPP classes missing";
            return;
        }

        Il2CppObject *inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        if (!inGameObj || ![strongSelf isUnityObjectAlive:inGameObj] ||
            [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO]) {
            snap.reason = @"Not in active match (Lobby)";
            return;
        }

        int32_t stage = [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0];
        snap.gameStage = stage;
        if (stage < 3 || stage > 7) {
            snap.reason = [NSString stringWithFormat:@"Match stage (%d) cannot send chat", stage];
            return;
        }
        snap.inMatch = YES;

        // InGameDataAdmin.RealtimeConnectionState: 2 = ConnectIntentCompleted, 4 = Reconnected
        int32_t connState = [strongSelf readInt32Field:"_realtimeConnectionState" onObject:inGameObj ofClass:inGameClass fallback:0];
        snap.realtimeConnected = (connState == 2 || connState == 4);
        if (!snap.realtimeConnected) {
            snap.reason = [NSString stringWithFormat:@"Realtime disconnected (state=%d)", connState];
            return;
        }

        Il2CppObject *chatCtrl = [strongSelf findActiveUnityObjectOfClass:chatCtrlClass];
        Il2CppObject *miscCtrl = [strongSelf findActiveUnityObjectOfClass:miscCtrlClass];
        if (!chatCtrl || ![strongSelf isUnityObjectAlive:chatCtrl] ||
            !miscCtrl || ![strongSelf isUnityObjectAlive:miscCtrl]) {
            snap.reason = @"Chat controller inactive";
            return;
        }
        snap.controllerAlive = YES;
        snap.controllerPointer = (uintptr_t)chatCtrl;

        Il2CppObject *minePc = [strongSelf readObjectField:"playerControllerMine" onObject:inGameObj ofClass:inGameClass];
        Il2CppObject *minePd = (minePc && [strongSelf isUnityObjectAlive:minePc])
            ? [strongSelf readObjectField:"playerData" onObject:minePc ofClass:pcClass]
            : NULL;
        int32_t localSeat = minePd ? [strongSelf readInt32Field:"seatIdx" onObject:minePd ofClass:pdClass fallback:-1] : -1;
        snap.localSeatIndex = localSeat;
        if (localSeat < 0) {
            snap.reason = @"Local seat unavailable";
            return;
        }

        NSString *needle = [message stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
        NSUInteger matchCount = 0;
        Il2CppObject *listViewDataObj = [strongSelf readObjectField:"_lsMessageViewData" onObject:chatCtrl ofClass:chatCtrlClass];
        if (listViewDataObj && needle.length > 0 && strongSelf.p_array_length && strongSelf.p_object_get_class) {
            uint32_t hdr = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32;
            Il2CppClass *listViewDataClass = strongSelf.p_object_get_class(listViewDataObj);
            Il2CppObject *viewItemsObj = [strongSelf readObjectField:"_items" onObject:listViewDataObj ofClass:listViewDataClass];
            int32_t viewSize = [strongSelf readInt32Field:"_size" onObject:listViewDataObj ofClass:listViewDataClass fallback:0];
            if (viewItemsObj && viewSize > 0) {
                uint32_t rowCap = strongSelf.p_array_length((Il2CppArray *)viewItemsObj);
                uint32_t rowCount = MIN((uint32_t)viewSize, rowCap);
                Il2CppObject **rowElems = (Il2CppObject **)((uintptr_t)viewItemsObj + hdr);
                for (uint32_t i = 0; i < rowCount; i++) {
                    Il2CppObject *rowObj = rowElems[i];
                    if (!rowObj) continue;
                    Il2CppObject *innerList = [strongSelf readObjectField:"_lsMessage" onObject:rowObj ofClass:viewDataClass];
                    if (!innerList) continue;
                    Il2CppClass *innerClass = strongSelf.p_object_get_class(innerList);
                    Il2CppObject *innerItems = [strongSelf readObjectField:"_items" onObject:innerList ofClass:innerClass];
                    int32_t innerSize = [strongSelf readInt32Field:"_size" onObject:innerList ofClass:innerClass fallback:0];
                    if (!innerItems || innerSize <= 0) continue;
                    uint32_t mCap = strongSelf.p_array_length((Il2CppArray *)innerItems);
                    uint32_t mCount = MIN((uint32_t)innerSize, mCap);
                    Il2CppObject **msgElems = (Il2CppObject **)((uintptr_t)innerItems + hdr);
                    for (uint32_t j = 0; j < mCount; j++) {
                        Il2CppObject *msgObj = msgElems[j];
                        if (!msgObj) continue;
                        int32_t mSeat = [strongSelf readInt32Field:"seatIdx" onObject:msgObj ofClass:msgInGameClass fallback:-1];
                        if (mSeat != localSeat) continue;
                        NSString *mText = [strongSelf readStringField:"message" onObject:msgObj ofClass:msgInGameClass];
                        if (mText && [mText isEqualToString:needle]) {
                            matchCount++;
                        }
                    }
                }
            }
        }
        snap.matchingMessageCount = matchCount;
        snap.reason = @"Ready";
    }];
    return snap;
}

- (BOOL)dispatchSpamChatMessage:(NSString *)message
          expectedControllerPtr:(uintptr_t)expectedCtrlPtr
                      reasonOut:(NSString * _Nullable * _Nullable)reasonOut {
    NSString *trimmed = [message stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
    if (trimmed.length == 0) {
        if (reasonOut) *reasonOut = @"Message content is empty";
        return NO;
    }
    if ([Il2CppRuntimeBridge isApplicationTerminating]) {
        if (reasonOut) *reasonOut = @"Application terminating";
        return NO;
    }

    __block BOOL ok = NO;
    __block NSString *errReason = nil;
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved] || !strongSelf.p_string_new) {
            errReason = @"IL2CPP runtime not ready";
            return;
        }

        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppClass *chatCtrlClass = [strongSelf findClassNamespace:"" name:"InGameChatLogController"];
        Il2CppClass *miscCtrlClass = [strongSelf findClassNamespace:"" name:"GameMiscController"];
        if (!inGameClass || !chatCtrlClass || !miscCtrlClass) {
            errReason = @"Required chat IL2CPP classes missing";
            return;
        }

        Il2CppObject *inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        if (!inGameObj || ![strongSelf isUnityObjectAlive:inGameObj] ||
            [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO]) {
            errReason = @"Not in active match";
            return;
        }

        int32_t stage = [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0];
        int32_t connState = [strongSelf readInt32Field:"_realtimeConnectionState" onObject:inGameObj ofClass:inGameClass fallback:0];
        if (stage < 3 || stage > 7 || (connState != 2 && connState != 4)) {
            errReason = @"Match stage or connection invalid";
            return;
        }

        Il2CppObject *chatCtrl = [strongSelf findActiveUnityObjectOfClass:chatCtrlClass];
        Il2CppObject *miscCtrl = [strongSelf findActiveUnityObjectOfClass:miscCtrlClass];
        if (!chatCtrl || ![strongSelf isUnityObjectAlive:chatCtrl] ||
            (expectedCtrlPtr != 0 && (uintptr_t)chatCtrl != expectedCtrlPtr) ||
            !miscCtrl || ![strongSelf isUnityObjectAlive:miscCtrl]) {
            errReason = @"Chat controller destroyed or replaced";
            return;
        }

        const MethodInfo *sendClickedMethod = strongSelf.p_class_get_method_from_name(miscCtrlClass, "OnSendChatMessageClicked", 1);
        if (!sendClickedMethod ||
            (strongSelf.p_method_is_generic && strongSelf.p_method_is_generic(sendClickedMethod)) ||
            (strongSelf.p_method_get_param_count && strongSelf.p_method_get_param_count(sendClickedMethod) != 1)) {
            errReason = @"OnSendChatMessageClicked signature mismatch";
            return;
        }

        Il2CppString *il2Msg = strongSelf.p_string_new([trimmed UTF8String]);
        if (!il2Msg) {
            errReason = @"Failed to allocate IL2CPP string";
            return;
        }

        void *params[1] = { il2Msg };
        Il2CppObject *exc = NULL;
        strongSelf.p_runtime_invoke(sendClickedMethod, miscCtrl, params, &exc);
        if (exc != NULL) {
            errReason = @"IL2CPP exception during OnSendChatMessageClicked";
            return;
        }
        ok = YES;
    }];

    if (!ok && reasonOut) {
        *reasonOut = errReason ?: @"Chat dispatch failed";
    }
    return ok;
}

@end
