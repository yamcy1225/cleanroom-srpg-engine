import Foundation

public enum SaveKind: String, Codable, CaseIterable, Sendable {
    case autosave
    case manual
    case quicksave
}

public struct SaveSlotMetadata: Codable, Equatable, Sendable {
    public var slotID: String
    public var kind: SaveKind
    public var displayName: String
    public var updatedAt: Date
    public var turnNumber: Int
    public var playtimeSeconds: Int
    public var schemaVersion: Int
    public var deviceID: String

    public init(
        slotID: String,
        kind: SaveKind,
        displayName: String,
        updatedAt: Date,
        turnNumber: Int,
        playtimeSeconds: Int,
        schemaVersion: Int,
        deviceID: String
    ) {
        self.slotID = slotID
        self.kind = kind
        self.displayName = displayName
        self.updatedAt = updatedAt
        self.turnNumber = turnNumber
        self.playtimeSeconds = playtimeSeconds
        self.schemaVersion = schemaVersion
        self.deviceID = deviceID
    }
}

public struct SaveGameDocument: Codable, Equatable, Sendable {
    public var schemaVersion: Int
    public var metadata: SaveSlotMetadata
    public var campaignID: String
    public var battleState: BattleState

    public init(schemaVersion: Int, metadata: SaveSlotMetadata, campaignID: String, battleState: BattleState) {
        self.schemaVersion = schemaVersion
        self.metadata = metadata
        self.campaignID = campaignID
        self.battleState = battleState
    }
}

public struct LegacySaveDocumentV0: Codable, Equatable, Sendable {
    public var slotID: String
    public var updatedAt: Date
    public var battleState: BattleState

    public init(slotID: String, updatedAt: Date, battleState: BattleState) {
        self.slotID = slotID
        self.updatedAt = updatedAt
        self.battleState = battleState
    }
}

public enum SaveRepositoryError: Error, LocalizedError, Sendable {
    case loadFailed(String)
    case saveFailed(String)
    case migrationFailed(String)
    case cloudUnavailable(String)

    public var errorDescription: String? {
        switch self {
        case .loadFailed(let message),
             .saveFailed(let message),
             .migrationFailed(let message),
             .cloudUnavailable(let message):
            return message
        }
    }
}

public protocol SaveRepository: Sendable {
    func listSlots() throws -> [SaveSlotMetadata]
    func load(slotID: String) throws -> SaveGameDocument?
    func save(_ document: SaveGameDocument) throws
    func delete(slotID: String) throws
}

public enum SaveMigrator {
    public static func migrate(data: Data) throws -> SaveGameDocument {
        let decoder = SRPGJSON.makeDecoder()

        if let save = try? decoder.decode(SaveGameDocument.self, from: data) {
            if save.schemaVersion > currentSaveSchemaVersion {
                throw SaveRepositoryError.migrationFailed("Save schema \(save.schemaVersion) is newer than supported version \(currentSaveSchemaVersion).")
            }
            return save
        }

        do {
            let legacy = try decoder.decode(LegacySaveDocumentV0.self, from: data)
            let metadata = SaveSlotMetadata(
                slotID: legacy.slotID,
                kind: .manual,
                displayName: "Migrated \(legacy.slotID)",
                updatedAt: legacy.updatedAt,
                turnNumber: legacy.battleState.turnNumber,
                playtimeSeconds: 0,
                schemaVersion: currentSaveSchemaVersion,
                deviceID: "legacy-import"
            )
            return SaveGameDocument(
                schemaVersion: currentSaveSchemaVersion,
                metadata: metadata,
                campaignID: "legacy-campaign",
                battleState: legacy.battleState
            )
        } catch {
            throw SaveRepositoryError.migrationFailed("Could not migrate save data: \(error.localizedDescription)")
        }
    }
}

public struct LocalSaveRepository: SaveRepository, Sendable {
    public var rootDirectory: URL

    public init(rootDirectory: URL) {
        self.rootDirectory = rootDirectory
    }

    public func listSlots() throws -> [SaveSlotMetadata] {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: rootDirectory.path) else {
            return []
        }

        return try fileManager.contentsOfDirectory(at: rootDirectory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .compactMap { try load(slotID: $0.deletingPathExtension().lastPathComponent)?.metadata }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    public func load(slotID: String) throws -> SaveGameDocument? {
        let url = slotURL(for: slotID)
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: url.path) else {
            return nil
        }

        do {
            let data = try Data(contentsOf: url)
            return try SaveMigrator.migrate(data: data)
        } catch let error as SaveRepositoryError {
            throw error
        } catch {
            throw SaveRepositoryError.loadFailed("Could not load slot \(slotID): \(error.localizedDescription)")
        }
    }

    public func save(_ document: SaveGameDocument) throws {
        let fileManager = FileManager.default
        do {
            try fileManager.createDirectory(at: rootDirectory, withIntermediateDirectories: true)
            let data = try SRPGJSON.makeEncoder().encode(document)
            try data.write(to: slotURL(for: document.metadata.slotID), options: .atomic)
        } catch {
            throw SaveRepositoryError.saveFailed("Could not save slot \(document.metadata.slotID): \(error.localizedDescription)")
        }
    }

    public func delete(slotID: String) throws {
        let fileManager = FileManager.default
        let url = slotURL(for: slotID)
        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }

    private func slotURL(for slotID: String) -> URL {
        rootDirectory.appendingPathComponent("\(slotID).json")
    }
}

public protocol CloudSaveAdapter: Sendable {
    func listSlots() throws -> [SaveSlotMetadata]
    func load(slotID: String) throws -> SaveGameDocument?
    func save(_ document: SaveGameDocument) throws
    func delete(slotID: String) throws
}

public struct UnconfiguredCloudSaveAdapter: CloudSaveAdapter, Sendable {
    public init() {}

    public func listSlots() throws -> [SaveSlotMetadata] {
        throw SaveRepositoryError.cloudUnavailable("Cloud adapter is not configured yet.")
    }

    public func load(slotID: String) throws -> SaveGameDocument? {
        throw SaveRepositoryError.cloudUnavailable("Cloud adapter is not configured yet.")
    }

    public func save(_ document: SaveGameDocument) throws {
        throw SaveRepositoryError.cloudUnavailable("Cloud adapter is not configured yet.")
    }

    public func delete(slotID: String) throws {
        throw SaveRepositoryError.cloudUnavailable("Cloud adapter is not configured yet.")
    }
}

public struct CloudSaveRepository: SaveRepository, Sendable {
    public var adapter: any CloudSaveAdapter

    public init(adapter: any CloudSaveAdapter = UnconfiguredCloudSaveAdapter()) {
        self.adapter = adapter
    }

    public func listSlots() throws -> [SaveSlotMetadata] {
        try adapter.listSlots()
    }

    public func load(slotID: String) throws -> SaveGameDocument? {
        try adapter.load(slotID: slotID)
    }

    public func save(_ document: SaveGameDocument) throws {
        try adapter.save(document)
    }

    public func delete(slotID: String) throws {
        try adapter.delete(slotID: slotID)
    }
}

public struct SyncConflict: Codable, Equatable, Sendable {
    public var localMetadata: SaveSlotMetadata
    public var cloudMetadata: SaveSlotMetadata
    public var reason: String

    public init(localMetadata: SaveSlotMetadata, cloudMetadata: SaveSlotMetadata, reason: String) {
        self.localMetadata = localMetadata
        self.cloudMetadata = cloudMetadata
        self.reason = reason
    }
}

public enum SyncDecision: Equatable, Sendable {
    case noChange
    case uploadLocal
    case downloadCloud
    case conflict(SyncConflict)
}

public enum SyncConflictChoice: String, Codable, Sendable {
    case keepLocal
    case keepCloud
}

public struct SyncDiagnostics: Codable, Equatable, Sendable {
    public var messages: [String]

    public init(messages: [String]) {
        self.messages = messages
    }
}

public struct SyncCoordinator: Sendable {
    public init() {}

    public func compare(local: SaveGameDocument?, cloud: SaveGameDocument?) -> SyncDecision {
        switch (local, cloud) {
        case (nil, nil):
            return .noChange
        case (.some, nil):
            return .uploadLocal
        case (nil, .some):
            return .downloadCloud
        case let (.some(localSave), .some(cloudSave)):
            if localSave == cloudSave {
                return .noChange
            }
            return .conflict(
                SyncConflict(
                    localMetadata: localSave.metadata,
                    cloudMetadata: cloudSave.metadata,
                    reason: "Both local and cloud saves changed. Manual selection is required."
                )
            )
        }
    }

    public func resolve(local: SaveGameDocument, cloud: SaveGameDocument, choice: SyncConflictChoice) -> (document: SaveGameDocument, diagnostics: SyncDiagnostics) {
        switch choice {
        case .keepLocal:
            return (
                document: local,
                diagnostics: SyncDiagnostics(messages: ["Conflict resolved by choosing local slot \(local.metadata.slotID)."])
            )
        case .keepCloud:
            return (
                document: cloud,
                diagnostics: SyncDiagnostics(messages: ["Conflict resolved by choosing cloud slot \(cloud.metadata.slotID)."])
            )
        }
    }
}

