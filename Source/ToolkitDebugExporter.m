#import "ToolkitDebugExporter.h"

static uint32_t toolkit_crc32(const uint8_t *buf, size_t len) {
    uint32_t crc = 0xFFFFFFFFu;
    for (size_t i = 0; i < len; i++) {
        crc ^= buf[i];
        for (int j = 0; j < 8; j++) {
            uint32_t mask = (uint32_t)-(int32_t)(crc & 1u);
            crc = (crc >> 1) ^ (0xEDB88320u & mask);
        }
    }
    return ~crc;
}

static void appendU16(NSMutableData *dst, uint16_t v) {
    uint8_t b[2] = { (uint8_t)(v & 0xFF), (uint8_t)((v >> 8) & 0xFF) };
    [dst appendBytes:b length:2];
}

static void appendU32(NSMutableData *dst, uint32_t v) {
    uint8_t b[4] = {
        (uint8_t)(v & 0xFF),
        (uint8_t)((v >> 8) & 0xFF),
        (uint8_t)((v >> 16) & 0xFF),
        (uint8_t)((v >> 24) & 0xFF)
    };
    [dst appendBytes:b length:4];
}

@implementation ToolkitDebugExporter

+ (NSData *)jsonDataForObject:(id)obj {
    NSError *err = nil;
    NSData *d = [NSJSONSerialization dataWithJSONObject:obj options:NSJSONWritingPrettyPrinted error:&err];
    if (!d || err) {
        return [@"{}" dataUsingEncoding:NSUTF8StringEncoding];
    }
    return d;
}

+ (NSDictionary<NSString *, NSData *> *)buildReportFilesForManager:(ToolkitDebugManager *)manager {
    ToolkitDebugLogger *logger = manager.logger;
    NSDictionary<NSString *, id> *crashCtx = [logger crashContextSnapshot];
    NSArray<ToolkitDiagnosticEvent *> *events = [logger allEvents];
    NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *health = [manager allModuleHealth];
    NSDictionary<NSString *, NSNumber *> *errCounts = [logger errorCountsByCode];

    NSDictionary *sessionSummary = @{
        @"sessionId": logger.sessionId ?: @"",
        @"debugEnabled": @(manager.debugEnabled),
        @"eventCount": @(events.count),
        @"errorCount": @(logger.errorCount),
        @"warningCount": @(logger.warningCount),
        @"lastFailure": logger.lastFailureSummary ?: @"None",
        @"crashContext": crashCtx ?: @{}
    };

    NSMutableString *jsonl = [NSMutableString string];
    for (ToolkitDiagnosticEvent *evt in events) {
        [jsonl appendString:[evt toJSONLine]];
        [jsonl appendString:@"\n"];
    }

    NSDictionary *mappingStatus = @{
        @"gameVersion": @"5.40.1196",
        @"bundleId": @"com.Heallios.WerewolvesVoiceOnline",
        @"unityFrameworkUUID": @"C7D3AED6-EC35-31EC-B0A9-D8678A884E79",
        @"metadataVersion": @31,
        @"resolutionMode": @"Dynamic il2cpp_class_get_field_from_name & il2cpp_class_get_method_from_name",
        @"verifiedClasses": @[
            @"RealTimeManagerPortal", @"InGameDataAdmin", @"MatchingData", @"DataAdmin",
            @"PlayerController", @"PlayerData", @"ItemThrow", @"InGameChatLogController",
            @"MessageLogViewData", @"MessageLogInGame", @"Helios.Ads.AdsManager", @"Helios.Ads.AdLoadLifecycle"
        ]
    };

    NSDictionary *errorSummary = @{
        @"totalErrors": @(logger.errorCount),
        @"totalWarnings": @(logger.warningCount),
        @"lastFailureSummary": logger.lastFailureSummary ?: @"None",
        @"countsByDiagnosticCode": errCounts ?: @{}
    };

    NSString *gameVer = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"5.40.1196";
    NSString *bundleId = [[NSBundle mainBundle] bundleIdentifier] ?: @"com.Heallios.WerewolvesVoiceOnline";
    NSDictionary *buildInfo = @{
        @"toolkit": @"Wolvesville Toolkit (AdsControl)",
        @"toolkitVersion": @"1.0.0",
        @"arch": @"arm64",
        @"bundleId": bundleId,
        @"gameVersion": gameVer,
        @"unityFrameworkUUID": @"C7D3AED6-EC35-31EC-B0A9-D8678A884E79"
    };

    NSString *readme = @"Wolvesville Toolkit Diagnostic Export\n"
                       @"Files:\n"
                       @"- session_summary.json: Session metadata, counters, and last crash-context snapshot\n"
                       @"- runtime_events.jsonl: Bounded chronological diagnostic events (sanitized; no chat content or credentials)\n"
                       @"- module_health.json: Per-module health states\n"
                       @"- mapping_status.json: Target game binary & IL2CPP class mapping summary\n"
                       @"- error_summary.json: Aggregated error counts by stable diagnostic code\n"
                       @"- build_info.json: Toolkit and target app build identity\n";

    return @{
        @"session_summary.json": [self jsonDataForObject:sessionSummary],
        @"runtime_events.jsonl": [jsonl dataUsingEncoding:NSUTF8StringEncoding] ?: [NSData data],
        @"module_health.json": [self jsonDataForObject:health],
        @"mapping_status.json": [self jsonDataForObject:mappingStatus],
        @"error_summary.json": [self jsonDataForObject:errorSummary],
        @"build_info.json": [self jsonDataForObject:buildInfo],
        @"README.txt": [readme dataUsingEncoding:NSUTF8StringEncoding] ?: [NSData data]
    };
}

+ (nullable NSData *)createZipArchiveWithFiles:(NSDictionary<NSString *, NSData *> *)files {
    if (files.count == 0) return nil;

    NSMutableData *archive = [NSMutableData data];
    NSMutableData *centralDir = [NSMutableData data];
    NSArray<NSString *> *sortedNames = [[files allKeys] sortedArrayUsingSelector:@selector(compare:)];
    uint16_t entryCount = 0;

    for (NSString *name in sortedNames) {
        NSData *fileData = files[name] ?: [NSData data];
        NSData *nameData = [name dataUsingEncoding:NSUTF8StringEncoding];
        if (!nameData || nameData.length == 0 || nameData.length > 0xFFFF) continue;

        uint32_t localHeaderOffset = (uint32_t)archive.length;
        uint32_t crc = toolkit_crc32((const uint8_t *)fileData.bytes, (size_t)fileData.length);
        uint32_t size32 = (uint32_t)fileData.length;
        uint16_t nameLen = (uint16_t)nameData.length;

        // Local file header (ZIP Store method 0)
        appendU32(archive, 0x04034B50u);
        appendU16(archive, 20);
        appendU16(archive, 0);
        appendU16(archive, 0);
        appendU16(archive, 0);
        appendU16(archive, 0);
        appendU32(archive, crc);
        appendU32(archive, size32);
        appendU32(archive, size32);
        appendU16(archive, nameLen);
        appendU16(archive, 0);
        [archive appendData:nameData];
        [archive appendData:fileData];

        // Central directory header
        appendU32(centralDir, 0x02014B50u);
        appendU16(centralDir, 20);
        appendU16(centralDir, 20);
        appendU16(centralDir, 0);
        appendU16(centralDir, 0);
        appendU16(centralDir, 0);
        appendU16(centralDir, 0);
        appendU32(centralDir, crc);
        appendU32(centralDir, size32);
        appendU32(centralDir, size32);
        appendU16(centralDir, nameLen);
        appendU16(centralDir, 0);
        appendU16(centralDir, 0);
        appendU16(centralDir, 0);
        appendU16(centralDir, 0);
        appendU32(centralDir, 0);
        appendU32(centralDir, localHeaderOffset);
        [centralDir appendData:nameData];

        entryCount++;
    }

    uint32_t centralOffset = (uint32_t)archive.length;
    [archive appendData:centralDir];
    uint32_t centralSize = (uint32_t)centralDir.length;

    // End of central directory record
    appendU32(archive, 0x06054B50u);
    appendU16(archive, 0);
    appendU16(archive, 0);
    appendU16(archive, entryCount);
    appendU16(archive, entryCount);
    appendU32(archive, centralSize);
    appendU32(archive, centralOffset);
    appendU16(archive, 0);

    return [archive copy];
}

+ (nullable NSURL *)exportDiagnosticZipForManager:(ToolkitDebugManager *)manager error:(NSError * _Nullable * _Nullable)error {
    NSDictionary<NSString *, NSData *> *files = [self buildReportFilesForManager:manager];
    NSData *zipData = [self createZipArchiveWithFiles:files];
    if (!zipData) {
        if (error) {
            *error = [NSError errorWithDomain:@"com.heallios.toolkit.debug"
                                         code:1
                                     userInfo:@{NSLocalizedDescriptionKey: @"Failed to encode ZIP archive"}];
        }
        return nil;
    }

    NSString *fileName = [NSString stringWithFormat:@"WolvesvilleToolkit_Debug_%@.zip", manager.logger.sessionId ?: @"session"];
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:fileName];
    if (![zipData writeToFile:path options:NSDataWritingAtomic error:error]) {
        return nil;
    }
    return [NSURL fileURLWithPath:path];
}

@end
