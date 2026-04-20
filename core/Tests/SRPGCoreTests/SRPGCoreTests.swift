import Foundation
import XCTest
@testable import SRPGCore

final class SRPGCoreTests: XCTestCase {
    func testPathfinderRespectsBlockingTerrainAndOccupiedTiles() throws {
        let map = MapData(
            id: "test-map",
            name: "Test Map",
            width: 5,
            height: 5,
            defaultTerrain: .plains,
            tiles: [
                TileData(position: GridPoint(x: 1, y: 2), terrain: .water),
                TileData(position: GridPoint(x: 3, y: 2), terrain: .forest)
            ]
        )
        let mover = UnitData(
            id: "ally",
            displayName: "Ally",
            unitClass: "fighter",
            side: .player,
            level: 1,
            experience: 0,
            position: GridPoint(x: 1, y: 1),
            currentHP: 20,
            currentMP: 5,
            stats: UnitStats(maxHP: 20, maxMP: 5, attack: 7, defense: 5, magic: 2, resistance: 3, move: 3),
            skills: [],
            items: [],
            equipment: []
        )
        let blocker = UnitData(
            id: "blocker",
            displayName: "Blocker",
            unitClass: "fighter",
            side: .player,
            level: 1,
            experience: 0,
            position: GridPoint(x: 2, y: 1),
            currentHP: 20,
            currentMP: 5,
            stats: UnitStats(maxHP: 20, maxMP: 5, attack: 7, defense: 5, magic: 2, resistance: 3, move: 3),
            skills: [],
            items: [],
            equipment: []
        )
        let state = BattleState(
            id: "path-test",
            title: "Path Test",
            map: map,
            units: [mover, blocker],
            objectives: [],
            turnNumber: 1,
            activeSide: .player
        )

        let reachable = Pathfinder().reachablePositions(for: mover, in: state)

        XCTAssertFalse(reachable.contains(GridPoint(x: 1, y: 2)))
        XCTAssertFalse(reachable.contains(GridPoint(x: 2, y: 1)))
        XCTAssertTrue(reachable.contains(GridPoint(x: 0, y: 1)))
    }

    func testBattleResolverAwardsExperienceAndLevelUpOnDefeat() throws {
        let attacker = UnitData(
            id: "hero",
            displayName: "Hero",
            unitClass: "fighter",
            side: .player,
            level: 1,
            experience: 70,
            position: GridPoint(x: 1, y: 1),
            currentHP: 24,
            currentMP: 6,
            stats: UnitStats(maxHP: 24, maxMP: 6, attack: 10, defense: 5, magic: 2, resistance: 2, move: 4),
            skills: [],
            items: [],
            equipment: [EquipmentDefinition(id: "blade", name: "Practice Blade", attackBonus: 2)]
        )
        let enemy = UnitData(
            id: "enemy",
            displayName: "Enemy",
            unitClass: "raider",
            side: .enemy,
            level: 1,
            experience: 0,
            position: GridPoint(x: 2, y: 1),
            currentHP: 8,
            currentMP: 0,
            stats: UnitStats(maxHP: 8, maxMP: 0, attack: 4, defense: 1, magic: 0, resistance: 0, move: 3),
            skills: [],
            items: [],
            equipment: []
        )
        let state = BattleState(
            id: "battle-test",
            title: "Battle Test",
            map: MapData(id: "flat", name: "Flat", width: 4, height: 4, defaultTerrain: .plains, tiles: []),
            units: [attacker, enemy],
            objectives: [BattleObjective(type: .defeatAllEnemies)],
            turnNumber: 1,
            activeSide: .player
        )

        let resolved = try BattleResolver().resolve(.attack(attackerID: "hero", targetID: "enemy"), in: state)
        let updatedHero = try XCTUnwrap(resolved.unit(id: "hero"))
        let updatedEnemy = try XCTUnwrap(resolved.unit(id: "enemy"))

        XCTAssertEqual(updatedHero.level, 2)
        XCTAssertEqual(updatedHero.experience, 10)
        XCTAssertEqual(updatedEnemy.currentHP, 0)
        XCTAssertEqual(resolved.phase, .victory)
    }

    func testSaveMigrationAndLocalRepositoryRoundTrip() throws {
        let scenario = try loadScenario()
        let state = scenario.makeInitialState()
        let legacy = LegacySaveDocumentV0(slotID: "legacy-slot", updatedAt: Date(timeIntervalSince1970: 1_700_000_000), battleState: state)
        let legacyData = try SRPGJSON.makeEncoder().encode(legacy)
        let migrated = try SaveMigrator.migrate(data: legacyData)

        XCTAssertEqual(migrated.schemaVersion, currentSaveSchemaVersion)
        XCTAssertEqual(migrated.metadata.slotID, "legacy-slot")

        let tempDirectory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let repository = LocalSaveRepository(rootDirectory: tempDirectory)
        let saved = SaveGameDocument(
            schemaVersion: currentSaveSchemaVersion,
            metadata: SaveSlotMetadata(
                slotID: "slot-001",
                kind: .manual,
                displayName: "Manual 1",
                updatedAt: Date(timeIntervalSince1970: 1_700_000_123),
                turnNumber: state.turnNumber,
                playtimeSeconds: 600,
                schemaVersion: currentSaveSchemaVersion,
                deviceID: "mac-test"
            ),
            campaignID: "sample-campaign",
            battleState: state
        )

        try repository.save(saved)
        let loaded = try repository.load(slotID: "slot-001")
        XCTAssertEqual(loaded, saved)
    }

    func testSyncCoordinatorRequiresExplicitConflictChoice() throws {
        let scenario = try loadScenario()
        let state = scenario.makeInitialState()
        let local = SaveGameDocument(
            schemaVersion: currentSaveSchemaVersion,
            metadata: SaveSlotMetadata(
                slotID: "shared-slot",
                kind: .manual,
                displayName: "Local",
                updatedAt: Date(timeIntervalSince1970: 1_700_000_001),
                turnNumber: 2,
                playtimeSeconds: 200,
                schemaVersion: currentSaveSchemaVersion,
                deviceID: "mac"
            ),
            campaignID: "sample-campaign",
            battleState: state
        )
        var cloudState = state
        cloudState.turnNumber = 3
        let cloud = SaveGameDocument(
            schemaVersion: currentSaveSchemaVersion,
            metadata: SaveSlotMetadata(
                slotID: "shared-slot",
                kind: .manual,
                displayName: "Cloud",
                updatedAt: Date(timeIntervalSince1970: 1_700_000_010),
                turnNumber: 3,
                playtimeSeconds: 260,
                schemaVersion: currentSaveSchemaVersion,
                deviceID: "iphone"
            ),
            campaignID: "sample-campaign",
            battleState: cloudState
        )

        let coordinator = SyncCoordinator()
        let decision = coordinator.compare(local: local, cloud: cloud)

        guard case .conflict(let conflict) = decision else {
            return XCTFail("Expected conflict, got \(decision)")
        }

        XCTAssertEqual(conflict.localMetadata.slotID, "shared-slot")
        let resolved = coordinator.resolve(local: local, cloud: cloud, choice: .keepCloud)
        XCTAssertEqual(resolved.document.metadata.deviceID, "iphone")
    }

    func testScenarioLoadSaveAndResumeIsDeterministic() throws {
        let scenario = try loadScenario()
        let validator = ContentValidator()
        XCTAssertFalse(validator.validate(scenario: scenario).hasErrors)

        let resolver = BattleResolver()
        var state = scenario.makeInitialState()
        state = try resolver.resolve(.move(unitID: "ember_mage", destination: GridPoint(x: 2, y: 6)), in: state)
        state = try resolver.resolve(.castSkill(casterID: "ember_mage", skillID: "ember-lance", targetID: "enemy_scout_a"), in: state)
        state = try resolver.resolve(.endTurn(side: .player), in: state)

        let tempDirectory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let repository = LocalSaveRepository(rootDirectory: tempDirectory)
        let document = SaveGameDocument(
            schemaVersion: currentSaveSchemaVersion,
            metadata: SaveSlotMetadata(
                slotID: "resume-slot",
                kind: .manual,
                displayName: "Resume",
                updatedAt: Date(timeIntervalSince1970: 1_700_000_030),
                turnNumber: state.turnNumber,
                playtimeSeconds: 420,
                schemaVersion: currentSaveSchemaVersion,
                deviceID: "mac"
            ),
            campaignID: "sample-campaign",
            battleState: state
        )

        try repository.save(document)
        let reloaded = try XCTUnwrap(repository.load(slotID: "resume-slot"))
        XCTAssertEqual(reloaded.battleState, state)
        XCTAssertEqual(reloaded.battleState.phase, .enemyTurn)
    }

    private func loadScenario() throws -> BattleScenarioDocument {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let url = root.appendingPathComponent("content/test_scenarios/vertical_slice_battle.json")
        let data = try Data(contentsOf: url)
        return try SRPGJSON.makeDecoder().decode(BattleScenarioDocument.self, from: data)
    }
}
