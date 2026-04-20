import Foundation

public enum ValidationSeverity: String, Codable, Sendable {
    case error
    case warning
}

public struct ValidationIssue: Codable, Equatable, Sendable {
    public var severity: ValidationSeverity
    public var message: String

    public init(severity: ValidationSeverity, message: String) {
        self.severity = severity
        self.message = message
    }
}

public struct ValidationReport: Codable, Equatable, Sendable {
    public var issues: [ValidationIssue]

    public init(issues: [ValidationIssue]) {
        self.issues = issues
    }

    public var hasErrors: Bool {
        issues.contains(where: { $0.severity == .error })
    }
}

public struct ContentValidator: Sendable {
    public init() {}

    public func loadScenario(from url: URL) throws -> BattleScenarioDocument {
        let data = try Data(contentsOf: url)
        return try SRPGJSON.makeDecoder().decode(BattleScenarioDocument.self, from: data)
    }

    public func validate(scenario: BattleScenarioDocument) -> ValidationReport {
        var issues: [ValidationIssue] = []

        if scenario.schemaVersion != currentContentSchemaVersion {
            issues.append(ValidationIssue(severity: .error, message: "Scenario schemaVersion \(scenario.schemaVersion) does not match supported version \(currentContentSchemaVersion)."))
        }

        issues.append(contentsOf: validate(map: scenario.map).issues)

        let unitIDs = scenario.units.map(\.id)
        if Set(unitIDs).count != unitIDs.count {
            issues.append(ValidationIssue(severity: .error, message: "Unit IDs must be unique within a scenario."))
        }

        let positions = scenario.units.filter { !$0.isDefeated }.map(\.position)
        if Set(positions).count != positions.count {
            issues.append(ValidationIssue(severity: .error, message: "Living units cannot start on duplicate tiles."))
        }

        for unit in scenario.units {
            issues.append(contentsOf: validate(unit: unit, on: scenario.map))
        }

        for objective in scenario.objectives {
            switch objective.type {
            case .defeatCommander, .protectUnit:
                guard let target = objective.targetUnitID, unitIDs.contains(target) else {
                    issues.append(ValidationIssue(severity: .error, message: "Objective \(objective.type.rawValue) references a missing target unit."))
                    continue
                }
            case .surviveTurns:
                if objective.turnLimit == nil {
                    issues.append(ValidationIssue(severity: .error, message: "surviveTurns objective requires a turnLimit."))
                }
            case .defeatAllEnemies:
                break
            }
        }

        if scenario.preBattleDialogue.isEmpty {
            issues.append(ValidationIssue(severity: .warning, message: "Scenario has no pre-battle dialogue."))
        }

        if scenario.postBattleDialogue.isEmpty {
            issues.append(ValidationIssue(severity: .warning, message: "Scenario has no post-battle dialogue."))
        }

        return ValidationReport(issues: issues)
    }

    public func validate(map: MapData) -> ValidationReport {
        var issues: [ValidationIssue] = []

        if map.width <= 0 || map.height <= 0 {
            issues.append(ValidationIssue(severity: .error, message: "Map dimensions must be positive."))
        }

        let positions = map.tiles.map(\.position)
        if Set(positions).count != positions.count {
            issues.append(ValidationIssue(severity: .error, message: "Map tile override positions must be unique."))
        }

        for tile in map.tiles where !map.contains(tile.position) {
            issues.append(ValidationIssue(severity: .error, message: "Tile override at (\(tile.position.x), \(tile.position.y)) is outside the map bounds."))
        }

        return ValidationReport(issues: issues)
    }

    public func validate(unit: UnitData, on map: MapData) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []

        if !map.contains(unit.position) {
            issues.append(ValidationIssue(severity: .error, message: "Unit \(unit.id) starts outside the map bounds."))
        }

        if unit.currentHP < 0 || unit.currentMP < 0 {
            issues.append(ValidationIssue(severity: .error, message: "Unit \(unit.id) has negative current HP or MP."))
        }

        if unit.stats.move <= 0 {
            issues.append(ValidationIssue(severity: .error, message: "Unit \(unit.id) must have positive move."))
        }

        let skillIDs = unit.skills.map(\.id)
        if Set(skillIDs).count != skillIDs.count {
            issues.append(ValidationIssue(severity: .error, message: "Unit \(unit.id) has duplicate skill IDs."))
        }

        return issues
    }
}

