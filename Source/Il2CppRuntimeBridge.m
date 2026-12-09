#import "Il2CppRuntimeBridge.h"
#import "ToolkitDebugManager.h"
#import <dlfcn.h>
#import <stdint.h>

@implementation Il2CppLiveMatchSnapshot
@end

@implementation Il2CppLiveAdsSnapshot
@end

@implementation Il2CppThrowItemDiagnosticSnapshot
@end

@implementation Il2CppLiveChatSnapshot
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
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSNumber *> *trackedChatRowHandles;
@property (nonatomic, strong) NSMutableArray<NSString *> *trackedChatRowOrder;
@property (nonatomic, assign) uintptr_t trackedChatControllerPtr;
@property (nonatomic, assign) uintptr_t trackedChatListPtr;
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

- (BOOL)ensureResolved {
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

- (HiddenRoleMatchState)mapGameStage:(int32_t)stage {
    // TimeSystem.Stage (TypeDefIndex 5990):
    // 1=Waiting, 2=RolePick, 3=Night, 4=EndNight, 5=Day, 6=Voting, 7=EndVoting, 8=End, 9=DelayResultVoting, 10=DelayResultEndgame
    switch (stage) {
        case 1: return HiddenRoleMatchStateWaiting;
        case 2: return HiddenRoleMatchStateRolePick;
        case 3:
        case 4: return HiddenRoleMatchStateNight;
        case 5: return HiddenRoleMatchStateDay;
        case 6:
        case 7:
        case 9: return HiddenRoleMatchStateVoting;
        case 8:
        case 10: return HiddenRoleMatchStateEnd;
        default: return HiddenRoleMatchStateLobby;
    }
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

- (Il2CppLiveMatchSnapshot *)captureLiveMatchSnapshot {
    __block Il2CppLiveMatchSnapshot *snap = [[Il2CppLiveMatchSnapshot alloc] init];
    snap.players = @[];
    snap.matchState = HiddenRoleMatchStateLobby;

    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            snap.il2cppLoaded = NO;
            snap.diagnosticDetail = @"UnityFramework IL2CPP symbols not loaded";
            return;
        }
        snap.il2cppLoaded = YES;

        // RealTimeManagerPortal (MonoBehaviour) holds _inGameDataAdmin (SingletonMono<InGameDataAdmin> -> MonoBehaviour)
        Il2CppClass *portalClass = [strongSelf findClassNamespace:"" name:"RealTimeManagerPortal"];
        Il2CppObject *portalObj = [strongSelf findActiveUnityObjectOfClass:portalClass];
        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppObject *inGameObj = [strongSelf readObjectField:"_inGameDataAdmin" onObject:portalObj ofClass:portalClass];
        if (!inGameObj && inGameClass) {
            inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        }
        if (inGameObj && ![strongSelf isUnityObjectAlive:inGameObj]) {
            inGameObj = NULL;
        }
        if (inGameObj && [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO]) {
            snap.inMatch = NO;
            snap.matchState = HiddenRoleMatchStateLobby;
            snap.diagnosticDetail = @"IL2CPP active: InGameDataAdmin.isQuitting == YES (Match teardown)";
            return;
        }

        Il2CppClass *pcClass = [strongSelf findClassNamespace:"" name:"PlayerController"];
        Il2CppArray *fallbackPCs = NULL;
        uint32_t fallbackCount = 0;
        if (!inGameObj) {
            fallbackPCs = [strongSelf findAllUnityObjectsOfClass:pcClass];
            fallbackCount = fallbackPCs ? strongSelf.p_array_length(fallbackPCs) : 0;
        }

        if (!inGameObj && fallbackCount == 0) {
            snap.inMatch = NO;
            snap.matchState = HiddenRoleMatchStateLobby;
            snap.diagnosticDetail = @"IL2CPP active: Portal/PlayerController not active (Lobby / Menu)";
            return;
        }

        snap.inMatch = YES;
        int32_t stage = inGameObj ? [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:5] : 5;
        snap.matchState = [strongSelf mapGameStage:stage];
        snap.voiceChannelJoined = inGameObj ? [strongSelf readInt32Field:"channelVoiceJoined" onObject:inGameObj ofClass:inGameClass fallback:0] : 0;

        Il2CppObject *matchingObj = inGameObj ? [strongSelf readObjectField:"matchingData" onObject:inGameObj ofClass:inGameClass] : NULL;
        Il2CppClass *matchingClass = [strongSelf findClassNamespace:"" name:"MatchingData"];
        NSString *matchId = [strongSelf readStringField:"matchId" onObject:matchingObj ofClass:matchingClass];
        if (matchId.length == 0) {
            Il2CppClass *dataAdminClass = [strongSelf findClassNamespace:"" name:"DataAdmin"];
            Il2CppObject *dataAdminObj = [strongSelf findActiveUnityObjectOfClass:dataAdminClass];
            matchId = [strongSelf readStringField:"currentMatchId" onObject:dataAdminObj ofClass:dataAdminClass];
        }
        if (matchId.length == 0) {
            matchId = @"live-match";
        }
        snap.matchId = matchId;

        Il2CppArray *itemsArray = NULL;
        uint32_t safeCount = 0;

        Il2CppObject *listObj = inGameObj ? [strongSelf readObjectField:"lsPlayerController" onObject:inGameObj ofClass:inGameClass] : NULL;
        if (listObj) {
            Il2CppClass *actualListClass = strongSelf.p_object_get_class(listObj);
            FieldInfo *itemsField = actualListClass ? strongSelf.p_class_get_field_from_name(actualListClass, "_items") : NULL;
            if (itemsField) {
                int32_t listSize = [strongSelf readInt32Field:"_size" onObject:listObj ofClass:actualListClass fallback:0];
                itemsArray = (Il2CppArray *)[strongSelf readObjectField:"_items" onObject:listObj ofClass:actualListClass];
                if (itemsArray && listSize > 0) {
                    uint32_t arrLen = strongSelf.p_array_length(itemsArray);
                    safeCount = (uint32_t)MIN((uint32_t)listSize, MIN(arrLen, 32U));
                }
            } else {
                // InGameDataAdmin.lsPlayerController is PlayerController[] (raw Il2CppArray*)
                itemsArray = (Il2CppArray *)listObj;
                uint32_t arrLen = strongSelf.p_array_length(itemsArray);
                safeCount = MIN(arrLen, 32U);
            }
        }
        if (safeCount == 0 && fallbackCount > 0) {
            itemsArray = fallbackPCs;
            safeCount = MIN(fallbackCount, 32U);
        }
        if (!itemsArray || safeCount == 0) {
            snap.diagnosticDetail = [NSString stringWithFormat:@"InMatch (%@) stage=%d; roster size=0", matchId, stage];
            return;
        }

        uint32_t arrHdrSize = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32U;
        Il2CppObject **elements = (Il2CppObject **)((uintptr_t)itemsArray + arrHdrSize);

        Il2CppClass *pdClass = [strongSelf findClassNamespace:"" name:"PlayerData"];
        NSMutableArray<HiddenRolePlayerRecord *> *parsed = [NSMutableArray arrayWithCapacity:safeCount];

        for (uint32_t i = 0; i < safeCount; i++) {
            Il2CppObject *pc = elements[i];
            if (!pc || ![strongSelf isUnityObjectAlive:pc]) continue;

            BOOL isMine = [strongSelf readBoolField:"isMine" onObject:pc ofClass:pcClass fallback:NO];
            BOOL isDead = [strongSelf invokeBoolMethod:"get_isDead" onObject:pc ofClass:pcClass fallback:NO];
            int32_t seatIdx = [strongSelf readInt32Field:"SeatIndex" onObject:pc ofClass:pcClass fallback:(int32_t)(i + 1)];

            Il2CppObject *pd = [strongSelf readObjectField:"playerData" onObject:pc ofClass:pcClass];
            if (isMine) {
                snap.localPlayerDead = isDead;
                snap.localPlayerSilencerMuted = [strongSelf readBoolField:"isSilencerMuted" onObject:pd ofClass:pdClass fallback:NO];
            }
            NSString *pid = [strongSelf readStringField:"id" onObject:pd ofClass:pdClass];
            if (pid.length == 0) {
                pid = [NSString stringWithFormat:@"seat_%d", seatIdx];
            }
            NSString *displayName = [strongSelf readStringField:"displayName" onObject:pd ofClass:pdClass];
            if (displayName.length == 0) {
                displayName = [NSString stringWithFormat:@"Player %d", seatIdx];
            }

            int32_t roleCode = [strongSelf readInt32Field:"roleCode" onObject:pd ofClass:pdClass fallback:0];
            NSString *roleName = [HiddenRolePlayerRecord roleNameForRoleCode:roleCode];

            HiddenRolePlayerRecord *rec = [[HiddenRolePlayerRecord alloc] init];
            rec.playerId = pid;
            rec.displayName = displayName;
            rec.matchId = matchId;
            rec.timestamp = [NSDate date];
            rec.isLocalPlayer = isMine;
            rec.roleStatus = isDead ? @"Dead" : @"Alive";
            rec.roleAbility = @"Client Runtime";
            rec.faction = ![roleName isEqualToString:@"Unknown"] ? roleName : @"Unknown";

            if (![roleName isEqualToString:@"Unknown"] && roleCode > 1) {
                rec.roleId = [roleName lowercaseString];
                rec.roleDisplayName = roleName;
                rec.verificationStatus = HiddenRoleStatusVerified;
                rec.dataSource = isMine ? @"IL2CPP Local Player" : @"IL2CPP Client Runtime";
            } else {
                rec.roleId = @"unknown";
                rec.roleDisplayName = @"Unknown";
                rec.verificationStatus = HiddenRoleStatusServerProtected;
                rec.dataSource = @"IL2CPP Client (Not Exposed)";
            }
            [parsed addObject:rec];
        }

        snap.players = [parsed copy];
        snap.diagnosticDetail = [NSString stringWithFormat:@"IL2CPP Match=%@ Stage=%d Players=%lu",
                                 matchId, stage, (unsigned long)parsed.count];
    }];
    return snap;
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

- (void)restoreTrackedCardEntry:(NSDictionary *)entry gameObjClass:(Il2CppClass *)goClass imageClass:(Il2CppClass *)imgClass {
    if (!entry || [entry[@"originallyRevealed"] boolValue]) return;
    Il2CppObject *pcObj = [entry[@"pcPtr"] pointerValue];
    if (pcObj && [self isUnityObjectAlive:pcObj]) {
        Il2CppClass *pcClass = [self findClassNamespace:"" name:"PlayerController"];
        if (pcClass && [self invokeBoolMethod:"get_isDead" onObject:pcObj ofClass:pcClass fallback:NO]) {
            // Game officially reveals dead players' roles; do not hide game-owned badge
            return;
        }
    }
    Il2CppObject *maskObj = [entry[@"maskPtr"] pointerValue];
    if (maskObj && [self isUnityObjectAlive:maskObj]) {
        [self setGameObject:maskObj active:NO];
    }
    Il2CppObject *imgObj = [entry[@"imgPtr"] pointerValue];
    Il2CppObject *origSprite = [entry[@"origSpritePtr"] pointerValue];
    if (imgObj && imgClass && [self isUnityObjectAlive:imgObj]) {
        if (!origSprite || [self isUnityObjectAlive:origSprite]) {
            [self invokeVoidMethod:"set_sprite" onObject:imgObj ofClass:imgClass withObjectArg:origSprite];
        }
    }
}

- (NSUInteger)applyPlayerCardRoleIndicatorsWithAuthorizedRoles:(NSDictionary<NSString *, NSNumber *> *)authorizedRoleCodesByPlayerId
                                                 trackedCards:(NSMutableDictionary<NSString *, NSMutableDictionary *> *)trackedCards {
    __block NSUInteger activeCount = 0;
    if (!trackedCards) return 0;

    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            return;
        }

        Il2CppClass *goClass = [strongSelf findClassNamespace:"UnityEngine" name:"GameObject"];
        Il2CppClass *imgClass = [strongSelf findClassNamespace:"UnityEngine.UI" name:"Image"];
        Il2CppClass *portalClass = [strongSelf findClassNamespace:"" name:"RealTimeManagerPortal"];
        Il2CppObject *portalObj = [strongSelf findActiveUnityObjectOfClass:portalClass];
        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        Il2CppObject *inGameObj = [strongSelf readObjectField:"_inGameDataAdmin" onObject:portalObj ofClass:portalClass];
        if (!inGameObj && inGameClass) {
            inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        }
        if (inGameObj && ![strongSelf isUnityObjectAlive:inGameObj]) {
            inGameObj = NULL;
        }
        if (inGameObj && [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO]) {
            for (NSDictionary *entry in trackedCards.allValues) {
                [strongSelf restoreTrackedCardEntry:entry gameObjClass:goClass imageClass:imgClass];
            }
            [trackedCards removeAllObjects];
            return;
        }
        int32_t cardStage = inGameObj ? [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0] : 0;
        if (cardStage < 3 || cardStage == 8 || cardStage == 10) {
            if (cardStage == 8 || cardStage == 10) {
                for (NSDictionary *entry in trackedCards.allValues) {
                    [strongSelf restoreTrackedCardEntry:entry gameObjClass:goClass imageClass:imgClass];
                }
                [trackedCards removeAllObjects];
            }
            // Defer card UI mutation during Waiting(1) / RolePick(2) / End(8,10) so Unity scene objects finish initializing
            return;
        }

        Il2CppClass *pcClass = [strongSelf findClassNamespace:"" name:"PlayerController"];
        Il2CppClass *pdClass = [strongSelf findClassNamespace:"" name:"PlayerData"];
        if (!pcClass || !pdClass || !goClass) return;

        Il2CppArray *itemsArray = NULL;
        uint32_t safeCount = 0;
        Il2CppObject *listObj = inGameObj ? [strongSelf readObjectField:"lsPlayerController" onObject:inGameObj ofClass:inGameClass] : NULL;
        if (listObj) {
            Il2CppClass *actualListClass = strongSelf.p_object_get_class(listObj);
            FieldInfo *itemsField = actualListClass ? strongSelf.p_class_get_field_from_name(actualListClass, "_items") : NULL;
            if (itemsField) {
                int32_t listSize = [strongSelf readInt32Field:"_size" onObject:listObj ofClass:actualListClass fallback:0];
                itemsArray = (Il2CppArray *)[strongSelf readObjectField:"_items" onObject:listObj ofClass:actualListClass];
                if (itemsArray && listSize > 0) {
                    safeCount = (uint32_t)MIN((uint32_t)listSize, MIN(strongSelf.p_array_length(itemsArray), 32U));
                }
            } else {
                itemsArray = (Il2CppArray *)listObj;
                safeCount = MIN(strongSelf.p_array_length(itemsArray), 32U);
            }
        }
        if (safeCount == 0) {
            Il2CppArray *fallbackPCs = [strongSelf findAllUnityObjectsOfClass:pcClass];
            if (fallbackPCs) {
                itemsArray = fallbackPCs;
                safeCount = MIN(strongSelf.p_array_length(fallbackPCs), 32U);
            }
        }

        if (!itemsArray || safeCount == 0) {
            for (NSDictionary *entry in trackedCards.allValues) {
                [strongSelf restoreTrackedCardEntry:entry gameObjClass:goClass imageClass:imgClass];
            }
            [trackedCards removeAllObjects];
            return;
        }

        uint32_t arrHdrSize = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32U;
        Il2CppObject **elements = (Il2CppObject **)((uintptr_t)itemsArray + arrHdrSize);
        NSMutableSet<NSString *> *liveKeys = [NSMutableSet setWithCapacity:safeCount];

        for (uint32_t i = 0; i < safeCount; i++) {
            Il2CppObject *pc = elements[i];
            if (!pc || ![strongSelf isUnityObjectAlive:pc]) continue;

            NSString *key = [NSString stringWithFormat:@"%p", pc];
            [liveKeys addObject:key];

            Il2CppObject *maskObj = [strongSelf readObjectField:"_goMaskRoleRevealed" onObject:pc ofClass:pcClass];
            if (!maskObj || ![strongSelf isUnityObjectAlive:maskObj]) continue;
            Il2CppObject *imgObj = [strongSelf readObjectField:"_imgRoleRevealed" onObject:pc ofClass:pcClass];
            Il2CppObject *assetsMgrObj = [strongSelf readObjectField:"_assetsManager" onObject:pc ofClass:pcClass];
            if (!imgObj || ![strongSelf isUnityObjectAlive:imgObj] || !assetsMgrObj) continue;

            Il2CppObject *pd = [strongSelf readObjectField:"playerData" onObject:pc ofClass:pcClass];
            int32_t seatIdx = [strongSelf readInt32Field:"SeatIndex" onObject:pc ofClass:pcClass fallback:(int32_t)(i + 1)];
            NSString *pid = [strongSelf readStringField:"id" onObject:pd ofClass:pdClass];
            if (pid.length == 0) {
                pid = [NSString stringWithFormat:@"seat_%d", seatIdx];
            }
            int32_t liveRoleCode = pd ? [strongSelf readInt32Field:"roleCode" onObject:pd ofClass:pdClass fallback:0] : 0;

            int32_t targetRoleCode = 0;
            if (liveRoleCode > 1) {
                targetRoleCode = liveRoleCode;
            } else if (pid.length > 0 && authorizedRoleCodesByPlayerId[pid] != nil) {
                targetRoleCode = [authorizedRoleCodesByPlayerId[pid] intValue];
            }

            BOOL currentlyActive = [strongSelf invokeBoolMethod:"get_activeSelf" onObject:maskObj ofClass:goClass fallback:NO];
            NSMutableDictionary *entry = trackedCards[key];
            if (entry && (![entry[@"playerId"] isEqualToString:pid] || [entry[@"pcPtr"] pointerValue] != pc)) {
                [strongSelf restoreTrackedCardEntry:entry gameObjClass:goClass imageClass:imgClass];
                [trackedCards removeObjectForKey:key];
                entry = nil;
            }

            if (targetRoleCode > 1) {
                if (!entry) {
                    if (currentlyActive) {
                        entry = [@{
                            @"originallyRevealed": @YES,
                            @"playerId": pid,
                            @"pcPtr": [NSValue valueWithPointer:pc],
                            @"roleCode": @(targetRoleCode)
                        } mutableCopy];
                    } else {
                        Il2CppObject *origSprite = (imgObj && imgClass && [strongSelf isUnityObjectAlive:imgObj])
                            ? [strongSelf invokeObjectMethod:"get_sprite" onObject:imgObj ofClass:imgClass]
                            : NULL;
                        entry = [@{
                            @"originallyRevealed": @NO,
                            @"playerId": pid,
                            @"roleCode": @(0),
                            @"pcPtr": [NSValue valueWithPointer:pc],
                            @"maskPtr": [NSValue valueWithPointer:maskObj],
                            @"imgPtr": [NSValue valueWithPointer:imgObj],
                            @"origSpritePtr": [NSValue valueWithPointer:origSprite]
                        } mutableCopy];
                    }
                    trackedCards[key] = entry;
                }

                if ([entry[@"originallyRevealed"] boolValue]) {
                    activeCount++;
                    continue;
                }

                if ([entry[@"roleCode"] intValue] != targetRoleCode || !currentlyActive) {
                    if (liveRoleCode <= 1 && pd) {
                        // Temporarily apply authorized test fixture roleCode for ShowRevealRoleUI(), then restore immediately
                        [strongSelf writeInt32Field:"roleCode" value:targetRoleCode onObject:pd ofClass:pdClass];
                        [strongSelf invokeVoidMethod:"ShowRevealRoleUI" onObject:pc ofClass:pcClass];
                        [strongSelf writeInt32Field:"roleCode" value:liveRoleCode onObject:pd ofClass:pdClass];
                    } else {
                        [strongSelf invokeVoidMethod:"ShowRevealRoleUI" onObject:pc ofClass:pcClass];
                    }
                    [strongSelf setGameObject:maskObj active:YES];
                    entry[@"roleCode"] = @(targetRoleCode);
                }
                activeCount++;
            } else if (entry && ![entry[@"originallyRevealed"] boolValue]) {
                [strongSelf restoreTrackedCardEntry:entry gameObjClass:goClass imageClass:imgClass];
                [trackedCards removeObjectForKey:key];
            }
        }

        // Prune stale card keys no longer present in live roster
        NSArray<NSString *> *allKeys = [trackedCards.allKeys copy];
        for (NSString *k in allKeys) {
            if (![liveKeys containsObject:k]) {
                [strongSelf restoreTrackedCardEntry:trackedCards[k] gameObjClass:goClass imageClass:imgClass];
                [trackedCards removeObjectForKey:k];
            }
        }
    }];
    return activeCount;
}

- (void)clearTrackedPlayerCardRoleIndicators:(NSMutableDictionary<NSString *, NSMutableDictionary *> *)trackedCards {
    if (!trackedCards || trackedCards.count == 0) return;
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            [trackedCards removeAllObjects];
            return;
        }
        Il2CppClass *goClass = [strongSelf findClassNamespace:"UnityEngine" name:"GameObject"];
        Il2CppClass *imgClass = [strongSelf findClassNamespace:"UnityEngine.UI" name:"Image"];
        for (NSDictionary *entry in trackedCards.allValues) {
            [strongSelf restoreTrackedCardEntry:entry gameObjClass:goClass imageClass:imgClass];
        }
        [trackedCards removeAllObjects];
    }];
}

- (Il2CppThrowItemDiagnosticSnapshot *)inspectOrExecuteThrowItemWithEnabled:(BOOL)enabled
                                                            targetSeatIndex:(NSInteger)targetSeatIdx
                                               executeSingleAuthorizedThrow:(BOOL)executeThrow {
    __block Il2CppThrowItemDiagnosticSnapshot *snap = [[Il2CppThrowItemDiagnosticSnapshot alloc] init];
    snap.targetSeatIndex = targetSeatIdx;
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

        // Check selected InGameDataAdmin.itemThrow, falling back to owned ThrowItemsModel.listThrowItems
        Il2CppObject *itemObj = [strongSelf readObjectField:"itemThrow" onObject:inGameObj ofClass:inGameClass];
        NSString *itemId = [strongSelf readStringField:"item_id" onObject:itemObj ofClass:itemClass];
        NSString *itemName = [strongSelf readStringField:"tem_name" onObject:itemObj ofClass:itemClass];
        int32_t owned = itemObj ? [strongSelf readInt32Field:"owned" onObject:itemObj ofClass:itemClass fallback:0] : 0;
        int32_t qty = itemObj ? [strongSelf readInt32Field:"quantity" onObject:itemObj ofClass:itemClass fallback:0] : 0;
        NSInteger bestCount = MAX(owned, qty);
        BOOL modelChecked = NO;
        NSInteger modelListCount = 0;

        if (!itemObj || itemId.length == 0 || bestCount <= 0) {
            Il2CppClass *throwModelClass = [strongSelf findClassNamespace:"" name:"ThrowItemsModel"];
            Il2CppObject *throwModelObj = throwModelClass ? [strongSelf findActiveUnityObjectOfClass:throwModelClass] : NULL;
            Il2CppObject *throwListObj = (throwModelObj && [strongSelf isUnityObjectAlive:throwModelObj])
                ? [strongSelf readObjectField:"listThrowItems" onObject:throwModelObj ofClass:throwModelClass]
                : NULL;
            if (throwListObj) {
                modelChecked = YES;
                Il2CppClass *listCls = strongSelf.p_object_get_class(throwListObj);
                int32_t listSize = [strongSelf readInt32Field:"_size" onObject:throwListObj ofClass:listCls fallback:0];
                Il2CppArray *listItems = (Il2CppArray *)[strongSelf readObjectField:"_items" onObject:throwListObj ofClass:listCls];
                if (listItems && listSize > 0) {
                    modelListCount = listSize;
                    uint32_t cap = strongSelf.p_array_length(listItems);
                    uint32_t cnt = MIN((uint32_t)listSize, MIN(cap, 128U));
                    uint32_t hdr = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32U;
                    Il2CppObject **elems = (Il2CppObject **)((uintptr_t)listItems + hdr);
                    for (uint32_t idx = 0; idx < cnt; idx++) {
                        Il2CppObject *cand = elems[idx];
                        if (!cand) continue;
                        BOOL isGift = [strongSelf readBoolField:"isGift" onObject:cand ofClass:itemClass fallback:NO];
                        if (isGift) continue;
                        NSString *candId = [strongSelf readStringField:"item_id" onObject:cand ofClass:itemClass];
                        int32_t candOwned = [strongSelf readInt32Field:"owned" onObject:cand ofClass:itemClass fallback:0];
                        int32_t candQty = [strongSelf readInt32Field:"quantity" onObject:cand ofClass:itemClass fallback:0];
                        NSInteger candBest = MAX(candOwned, candQty);
                        if (candId.length > 0 && candBest > 0) {
                            itemObj = cand;
                            itemId = candId;
                            itemName = [strongSelf readStringField:"tem_name" onObject:cand ofClass:itemClass];
                            bestCount = candBest;
                            break;
                        }
                    }
                }
            }
        }

        snap.selectedItemId = itemId;
        snap.selectedItemName = itemName;
        snap.ownedQuantity = bestCount;

        if (!itemObj || itemId.length == 0 || snap.ownedQuantity <= 0) {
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

        // Validate targetSeatIdx exists in live lsPlayerController[]
        BOOL targetFound = NO;
        Il2CppObject *listObj = [strongSelf readObjectField:"lsPlayerController" onObject:inGameObj ofClass:inGameClass];
        if (listObj && targetSeatIdx >= 1 && targetSeatIdx <= 16) {
            Il2CppArray *arr = (Il2CppArray *)listObj;
            uint32_t len = MIN(strongSelf.p_array_length(arr), 32U);
            uint32_t hdr = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32U;
            Il2CppObject **elems = (Il2CppObject **)((uintptr_t)arr + hdr);
            for (uint32_t i = 0; i < len; i++) {
                Il2CppObject *pc = elems[i];
                if (!pc || ![strongSelf isUnityObjectAlive:pc]) continue;
                int32_t seat = [strongSelf readInt32Field:"SeatIndex" onObject:pc ofClass:pcClass fallback:0];
                if (seat == (int32_t)targetSeatIdx) {
                    targetFound = YES;
                    break;
                }
            }
        }
        if (!targetFound) {
            snap.diagnosticCode = ThrowItemDiagInvalidTarget;
            snap.diagnosticDetail = [NSString stringWithFormat:@"INVALID_TARGET: Seat %ld not active in roster", (long)targetSeatIdx];
            return;
        }

        if (!executeThrow) {
            snap.diagnosticCode = ThrowItemDiagActionSucceeded;
            snap.diagnosticDetail = [NSString stringWithFormat:@"READY: item=%@ (qty=%ld) seat %ld -> %ld",
                                     itemId, (long)snap.ownedQuantity, (long)localSeat, (long)targetSeatIdx];
            return;
        }

        if (!strongSelf.p_string_new) {
            snap.diagnosticCode = ThrowItemDiagUnknownFailure;
            snap.diagnosticDetail = @"UNKNOWN_FAILURE: il2cpp_string_new symbol missing";
            return;
        }
        int32_t seatFromArg = localSeat;
        int32_t seatToArg = (int32_t)targetSeatIdx;
        Il2CppString *itemIdStr = strongSelf.p_string_new([itemId UTF8String]);
        int32_t qtyArg = 1;
        void *params[4] = { &seatFromArg, &seatToArg, itemIdStr, &qtyArg };
        Il2CppObject *exc = NULL;
        strongSelf.p_runtime_invoke(sendThrowMethod, portalObj, params, &exc);
        if (exc) {
            strongSelf.lastBridgeState = Il2CppBridgeStateExecutionFailed;
            snap.actionInvoked = NO;
            snap.diagnosticCode = ThrowItemDiagActionRejected;
            snap.diagnosticDetail = @"ACTION_REJECTED: SendThrowItem raised managed exception";
            return;
        }
        strongSelf.lastBridgeState = Il2CppBridgeStateExecutionConfirmed;
        snap.actionInvoked = YES;
        snap.diagnosticCode = ThrowItemDiagActionSucceeded;
        snap.diagnosticDetail = [NSString stringWithFormat:@"EXECUTION_CONFIRMED (Client Dispatch): SendThrowItem(%d -> %d, %@, 1); awaiting ResponseThrowStuff",
                                 seatFromArg, seatToArg, itemId];
    }];
    return snap;
}

- (void)ensureChatTrackingStorage {
    if (!self.trackedChatRowHandles) {
        self.trackedChatRowHandles = [NSMutableDictionary dictionary];
    }
    if (!self.trackedChatRowOrder) {
        self.trackedChatRowOrder = [NSMutableArray array];
    }
}

- (void)clearTrackedChatHandles {
    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        if (strongSelf.p_gchandle_free && strongSelf.trackedChatRowHandles.count > 0) {
            for (NSNumber *handleNum in strongSelf.trackedChatRowHandles.allValues) {
                uintptr_t handle = (uintptr_t)[handleNum unsignedLongLongValue];
                if (handle != 0) {
                    strongSelf.p_gchandle_free(handle);
                }
            }
        }
        [strongSelf.trackedChatRowHandles removeAllObjects];
        [strongSelf.trackedChatRowOrder removeAllObjects];
        strongSelf.trackedChatControllerPtr = 0;
        strongSelf.trackedChatListPtr = 0;
    }];
}

- (int64_t)readInt64Field:(const char *)fieldName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass fallback:(int64_t)fallback {
    if (!obj || !klass) return fallback;
    FieldInfo *f = self.p_class_get_field_from_name(klass, fieldName);
    if (!f) return fallback;
    int64_t val = fallback;
    self.p_field_get_value(obj, f, &val);
    return val;
}

- (nullable NSString *)extractMessagesFromViewRow:(Il2CppObject *)rowObj
                                    viewDataClass:(Il2CppClass *)viewDataClass
                                   msgInGameClass:(Il2CppClass *)msgInGameClass
                                       headerSize:(uint32_t)hdr
                               allowedChannelMask:(NSUInteger)allowedChannelMask
                                        collected:(NSMutableArray<MultiChannelChatMessage *> *)collected
                                 occurrenceCounts:(NSMutableDictionary<NSString *, NSNumber *> *)occurrenceCounts
                                    rowHasAllowed:(BOOL *)outRowHasAllowed {
    if (!rowObj || !viewDataClass || !msgInGameClass) return nil;
    Il2CppObject *innerList = [self readObjectField:"_lsMessage" onObject:rowObj ofClass:viewDataClass];
    if (!innerList) return nil;
    Il2CppClass *innerListClass = self.p_object_get_class(innerList);
    Il2CppObject *innerItems = [self readObjectField:"_items" onObject:innerList ofClass:innerListClass];
    int32_t innerSize = [self readInt32Field:"_size" onObject:innerList ofClass:innerListClass fallback:0];
    if (!innerItems || innerSize <= 0) return nil;

    uint32_t innerCap = self.p_array_length((Il2CppArray *)innerItems);
    uint32_t innerCount = MIN((uint32_t)innerSize, innerCap);
    Il2CppObject **msgElems = (Il2CppObject **)((uintptr_t)innerItems + hdr);

    NSString *rowKey = nil;
    BOOL rowHasAllowed = NO;
    for (uint32_t j = 0; j < innerCount; j++) {
        Il2CppObject *msgObj = msgElems[j];
        if (!msgObj) continue;

        NSString *msgId = [self readStringField:"id" onObject:msgObj ofClass:msgInGameClass];
        NSString *playerId = [self readStringField:"playerId" onObject:msgObj ofClass:msgInGameClass];
        NSString *displayName = [self readStringField:"displayNameToShow" onObject:msgObj ofClass:msgInGameClass];
        if (displayName.length == 0) {
            displayName = [self readStringField:"displayName" onObject:msgObj ofClass:msgInGameClass];
        }
        NSString *content = [self readStringField:"message" onObject:msgObj ofClass:msgInGameClass];
        if (content.length == 0) {
            content = [self readStringField:"content" onObject:msgObj ofClass:msgInGameClass];
        }
        int32_t seatIdx = [self readInt32Field:"seatIdx" onObject:msgObj ofClass:msgInGameClass fallback:-1];
        BOOL isDead = [self readBoolField:"isDead" onObject:msgObj ofClass:msgInGameClass fallback:NO];
        int32_t msgStage = [self readInt32Field:"stage" onObject:msgObj ofClass:msgInGameClass fallback:0];
        int32_t chanel = [self readInt32Field:"chanel" onObject:msgObj ofClass:msgInGameClass fallback:MultiChannelChatChannelPublic];
        int32_t typeChatLog = [self readInt32Field:"typeChatLog" onObject:msgObj ofClass:msgInGameClass fallback:0];
        int64_t ts = [self readInt64Field:"timestamp" onObject:msgObj ofClass:msgInGameClass fallback:0];

        NSString *baseSig = [NSString stringWithFormat:@"%d|%d|%@|%lld|%d|%@",
                             chanel, seatIdx, playerId ?: @"", ts, typeChatLog, content ?: @""];
        NSUInteger occ = [occurrenceCounts[baseSig] unsignedIntegerValue];
        occurrenceCounts[baseSig] = @(occ + 1);

        MultiChannelChatChannel ch = (MultiChannelChatChannel)chanel;
        MultiChannelChatMessage *model = [[MultiChannelChatMessage alloc] initWithMessageId:msgId
                                                                                   playerId:playerId
                                                                                 senderName:displayName
                                                                                  seatIndex:seatIdx
                                                                                    channel:ch
                                                                                logChatType:typeChatLog
                                                                                      stage:msgStage
                                                                                  timestamp:ts
                                                                                    content:content ?: @""
                                                                                     isDead:isDead
                                                                         isAuthorizedSource:YES
                                                                                 dataStatus:MultiChannelChatDataStatusAuthorizedLiveData
                                                                            occurrenceIndex:occ];
        [collected addObject:model];
        if (!rowKey) {
            rowKey = model.messageKey;
        }
        BOOL isSystemRow = (ch == 0 || ch == MultiChannelChatChannelNone) && (typeChatLog >= 3 && typeChatLog <= 9);
        if ((ch >= MultiChannelChatChannelPublic && ch <= MultiChannelChatChannelHell &&
             (allowedChannelMask & (1u << ch)) != 0) ||
            (isSystemRow && (allowedChannelMask & (1u << MultiChannelChatChannelPublic)) != 0)) {
            rowHasAllowed = YES;
        }
    }
    if (outRowHasAllowed) {
        *outRowHasAllowed = rowHasAllowed;
    }
    return rowKey;
}

- (Il2CppLiveChatSnapshot *)captureLiveChatSnapshotWithAllowedChannelMask:(NSUInteger)allowedChannelMask
                                                              applyFilter:(BOOL)applyFilter {
    __block Il2CppLiveChatSnapshot *snap = [[Il2CppLiveChatSnapshot alloc] init];
    snap.messages = @[];

    __weak typeof(self) weakSelf = self;
    [self runOnMainThreadSync:^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || ![strongSelf ensureResolved]) {
            snap.il2cppLoaded = NO;
            snap.diagnosticDetail = @"UnityFramework IL2CPP symbols not loaded";
            return;
        }
        snap.il2cppLoaded = YES;
        [strongSelf ensureChatTrackingStorage];

        Il2CppClass *chatCtrlClass = [strongSelf findClassNamespace:"" name:"InGameChatLogController"];
        Il2CppClass *viewDataClass = [strongSelf findClassNamespace:"" name:"MessageLogViewData"];
        Il2CppClass *msgInGameClass = [strongSelf findClassNamespace:"" name:"MessageLogInGame"];
        Il2CppClass *inGameClass = [strongSelf findClassNamespace:"" name:"InGameDataAdmin"];
        if (!chatCtrlClass || !viewDataClass || !msgInGameClass || !inGameClass) {
            strongSelf.lastBridgeState = Il2CppBridgeStateClassNotFound;
            snap.chatControllerFound = NO;
            snap.diagnosticDetail = @"CLASS_NOT_FOUND: InGameChatLogController/MessageLogViewData/MessageLogInGame";
            return;
        }

        Il2CppObject *chatCtrl = [strongSelf findActiveUnityObjectOfClass:chatCtrlClass];
        if (!chatCtrl || ![strongSelf isUnityObjectAlive:chatCtrl]) {
            [strongSelf clearTrackedChatHandles];
            snap.chatControllerFound = NO;
            snap.inMatch = NO;
            snap.diagnosticDetail = @"InGameChatLogController inactive (Lobby/No Match)";
            return;
        }
        snap.chatControllerFound = YES;

        Il2CppObject *inGameObj = [strongSelf readObjectField:"_ingameDataAdmin" onObject:chatCtrl ofClass:chatCtrlClass];
        if (!inGameObj || ![strongSelf isUnityObjectAlive:inGameObj]) {
            inGameObj = [strongSelf findActiveUnityObjectOfClass:inGameClass];
        }
        BOOL quitting = (inGameObj && [strongSelf readBoolField:"isQuitting" onObject:inGameObj ofClass:inGameClass fallback:NO]);
        int32_t stage = inGameObj ? [strongSelf readInt32Field:"gameStage" onObject:inGameObj ofClass:inGameClass fallback:0] : 0;
        snap.inMatch = (inGameObj != NULL && !quitting && stage > 0 && stage != 8 && stage != 10);
        snap.channelChatJoined = inGameObj ? [strongSelf readInt32Field:"channelChatJoined" onObject:inGameObj ofClass:inGameClass fallback:0] : 0;

        if (!snap.inMatch) {
            [strongSelf clearTrackedChatHandles];
            snap.diagnosticDetail = @"Match inactive or ended";
            return;
        }

        Il2CppObject *listViewDataObj = [strongSelf readObjectField:"_lsMessageViewData" onObject:chatCtrl ofClass:chatCtrlClass];
        if (!listViewDataObj) {
            snap.diagnosticDetail = @"InGameChatLogController._lsMessageViewData is NULL";
            return;
        }

        // Guard against stale GCHandles across match transitions / controller or list recreation
        uintptr_t ctrlPtr = (uintptr_t)chatCtrl;
        uintptr_t listPtr = (uintptr_t)listViewDataObj;
        if ((strongSelf.trackedChatControllerPtr != 0 && strongSelf.trackedChatControllerPtr != ctrlPtr) ||
            (strongSelf.trackedChatListPtr != 0 && strongSelf.trackedChatListPtr != listPtr)) {
            [strongSelf clearTrackedChatHandles];
        }
        strongSelf.trackedChatControllerPtr = ctrlPtr;
        strongSelf.trackedChatListPtr = listPtr;

        Il2CppClass *listViewDataClass = strongSelf.p_object_get_class(listViewDataObj);
        Il2CppObject *viewItemsObj = [strongSelf readObjectField:"_items" onObject:listViewDataObj ofClass:listViewDataClass];
        int32_t viewSize = [strongSelf readInt32Field:"_size" onObject:listViewDataObj ofClass:listViewDataClass fallback:0];
        if (!viewItemsObj || viewSize < 0) {
            snap.diagnosticDetail = @"_lsMessageViewData._items invalid";
            return;
        }

        uint32_t hdr = strongSelf.p_array_object_header_size ? strongSelf.p_array_object_header_size() : 32U;
        uint32_t arrCap = strongSelf.p_array_length((Il2CppArray *)viewItemsObj);
        uint32_t count = MIN((uint32_t)viewSize, arrCap);
        Il2CppObject **rowElems = (Il2CppObject **)((uintptr_t)viewItemsObj + hdr);

        NSMutableArray<MultiChannelChatMessage *> *collected = [NSMutableArray array];
        NSMutableArray<NSString *> *liveVisibleKeys = [NSMutableArray arrayWithCapacity:count];
        NSMutableDictionary<NSString *, NSNumber *> *rowAllowedByKey = [NSMutableDictionary dictionary];
        NSMutableDictionary<NSString *, NSNumber *> *occurrenceCounts = [NSMutableDictionary dictionary];

        BOOL canUseGCHandle = (strongSelf.p_gchandle_new != NULL &&
                               strongSelf.p_gchandle_get_target != NULL &&
                               strongSelf.p_gchandle_free != NULL);

        for (uint32_t i = 0; i < count; i++) {
            Il2CppObject *rowObj = rowElems[i];
            if (!rowObj) continue;

            BOOL rowHasAllowed = NO;
            NSString *rowKey = [strongSelf extractMessagesFromViewRow:rowObj
                                                        viewDataClass:viewDataClass
                                                       msgInGameClass:msgInGameClass
                                                           headerSize:hdr
                                                   allowedChannelMask:allowedChannelMask
                                                            collected:collected
                                                     occurrenceCounts:occurrenceCounts
                                                        rowHasAllowed:&rowHasAllowed];
            if (rowKey) {
                [liveVisibleKeys addObject:rowKey];
                rowAllowedByKey[rowKey] = @(rowHasAllowed);
                if (canUseGCHandle) {
                    NSNumber *existingHandle = strongSelf.trackedChatRowHandles[rowKey];
                    if (existingHandle) {
                        uintptr_t existingVal = (uintptr_t)[existingHandle unsignedLongLongValue];
                        Il2CppObject *oldTarget = strongSelf.p_gchandle_get_target(existingVal);
                        if (oldTarget != rowObj) {
                            strongSelf.p_gchandle_free(existingVal);
                            uintptr_t gc = strongSelf.p_gchandle_new(rowObj, false);
                            if (gc != 0) {
                                strongSelf.trackedChatRowHandles[rowKey] = @((unsigned long long)gc);
                            } else {
                                [strongSelf.trackedChatRowHandles removeObjectForKey:rowKey];
                            }
                        }
                    } else {
                        uintptr_t gc = strongSelf.p_gchandle_new(rowObj, false);
                        if (gc != 0) {
                            strongSelf.trackedChatRowHandles[rowKey] = @((unsigned long long)gc);
                            [strongSelf.trackedChatRowOrder addObject:rowKey];
                        }
                    }
                }
            }
        }

        // Also evaluate previously tracked (possibly currently hidden) rows so turning a channel back ON restores them
        NSMutableArray<NSString *> *desiredVisibleKeys = [NSMutableArray array];
        for (NSString *key in strongSelf.trackedChatRowOrder) {
            NSNumber *cachedAllowed = rowAllowedByKey[key];
            if (cachedAllowed != nil) {
                if ([cachedAllowed boolValue]) {
                    [desiredVisibleKeys addObject:key];
                }
                continue;
            }
            if (!canUseGCHandle) continue;
            NSNumber *handleNum = strongSelf.trackedChatRowHandles[key];
            if (!handleNum) continue;
            Il2CppObject *rowObj = strongSelf.p_gchandle_get_target((uintptr_t)[handleNum unsignedLongLongValue]);
            if (!rowObj) continue;

            BOOL rowHasAllowed = NO;
            [strongSelf extractMessagesFromViewRow:rowObj
                                     viewDataClass:viewDataClass
                                    msgInGameClass:msgInGameClass
                                        headerSize:hdr
                                allowedChannelMask:allowedChannelMask
                                         collected:collected
                                  occurrenceCounts:occurrenceCounts
                                     rowHasAllowed:&rowHasAllowed];
            if (rowHasAllowed) {
                [desiredVisibleKeys addObject:key];
            }
        }

        snap.messages = collected;
        snap.totalTrackedRowCount = strongSelf.trackedChatRowOrder.count;
        snap.visibleRowCount = liveVisibleKeys.count;

        BOOL chatStageReadyForFilter = (stage >= 3 && stage <= 7);
        Il2CppObject *scrollerObj = [strongSelf readObjectField:"_enhancedScroller" onObject:chatCtrl ofClass:chatCtrlClass];
        Il2CppObject *chatCanvasObj = [strongSelf readObjectField:"_rectChatCanvas" onObject:chatCtrl ofClass:chatCtrlClass];
        Il2CppObject *checkTxtObj = [strongSelf readObjectField:"_txtCheckTextSize" onObject:chatCtrl ofClass:chatCtrlClass];
        BOOL chatUiReadyForReload = (scrollerObj != NULL && [strongSelf isUnityObjectAlive:scrollerObj] &&
                                     chatCanvasObj != NULL && [strongSelf isUnityObjectAlive:chatCanvasObj] &&
                                     checkTxtObj != NULL && [strongSelf isUnityObjectAlive:checkTxtObj]);

        if (applyFilter && chatStageReadyForFilter && chatUiReadyForReload && canUseGCHandle &&
            ![liveVisibleKeys isEqualToArray:desiredVisibleKeys]) {
            const MethodInfo *clearMethod = strongSelf.p_class_get_method_from_name(listViewDataClass, "Clear", 0);
            const MethodInfo *addMethod = strongSelf.p_class_get_method_from_name(listViewDataClass, "Add", 1);
            const MethodInfo *reloadMethod = strongSelf.p_class_get_method_from_name(chatCtrlClass, "Reload", 0);
            if (!clearMethod || !addMethod || !reloadMethod) {
                strongSelf.lastBridgeState = Il2CppBridgeStateMethodNotFound;
            } else {
                BOOL methodsValid = ((!strongSelf.p_method_is_generic ||
                                      (!strongSelf.p_method_is_generic(clearMethod) &&
                                       !strongSelf.p_method_is_generic(addMethod) &&
                                       !strongSelf.p_method_is_generic(reloadMethod))) &&
                                     (!strongSelf.p_method_get_param_count ||
                                      (strongSelf.p_method_get_param_count(clearMethod) == 0 &&
                                       strongSelf.p_method_get_param_count(addMethod) == 1 &&
                                       strongSelf.p_method_get_param_count(reloadMethod) == 0)));
                if (!methodsValid) {
                    strongSelf.lastBridgeState = Il2CppBridgeStateSignatureMismatch;
                } else {
                    Il2CppObject *exc = NULL;
                    strongSelf.p_runtime_invoke(clearMethod, listViewDataObj, NULL, &exc);
                    if (exc) {
                        strongSelf.lastBridgeState = Il2CppBridgeStateExecutionFailed;
                    } else {
                        BOOL addFailed = NO;
                        for (NSString *key in desiredVisibleKeys) {
                            NSNumber *handleNum = strongSelf.trackedChatRowHandles[key];
                            if (!handleNum) continue;
                            Il2CppObject *rowObj = strongSelf.p_gchandle_get_target((uintptr_t)[handleNum unsignedLongLongValue]);
                            if (!rowObj) continue;
                            void *addParams[1] = { rowObj };
                            Il2CppObject *addExc = NULL;
                            strongSelf.p_runtime_invoke(addMethod, listViewDataObj, addParams, &addExc);
                            if (addExc) {
                                addFailed = YES;
                                break;
                            }
                        }
                        if (addFailed) {
                            strongSelf.lastBridgeState = Il2CppBridgeStateExecutionFailed;
                        } else {
                            Il2CppObject *reloadExc = NULL;
                            strongSelf.p_runtime_invoke(reloadMethod, chatCtrl, NULL, &reloadExc);
                            if (reloadExc) {
                                strongSelf.lastBridgeState = Il2CppBridgeStateExecutionFailed;
                            } else {
                                strongSelf.lastBridgeState = Il2CppBridgeStateExecutionConfirmed;
                                snap.filterApplied = YES;
                                snap.visibleRowCount = desiredVisibleKeys.count;
                            }
                        }
                    }
                }
            }
        }

        snap.diagnosticDetail = [NSString stringWithFormat:@"LIVE_CHAT: %lu msgs (%lu/%lu rows visible, chJoined=%ld)",
                                 (unsigned long)collected.count,
                                 (unsigned long)snap.visibleRowCount,
                                 (unsigned long)snap.totalTrackedRowCount,
                                 (long)snap.channelChatJoined];
    }];

    return snap;
}

@end
