import Foundation

public enum BattlePhase: String, Codable, Sendable {
    case playerTurn
    case enemyTurn
    case victory
    case defeat
}

public struct BattleEvent: Codable, Equatable, Sendable {
    public var message: String

    public init(message: String) {
        self.message = message
    }
}

public struct BattleState: Codable, Equatable, Sendable {
    public var schemaVersion: Int
    public var id: String
    public var title: String
    public var map: MapData
    public var units: [UnitData]
    public var objectives: [BattleObjective]
    public var turnNumber: Int
    public var activeSide: TeamSide
    public var phase: BattlePhase
    public var log: [BattleEvent]

    public init(
        schemaVersion: Int = currentContentSchemaVersion,
        id: String,
        title: String,
        map: MapData,
        units: [UnitData],
        objectives: [BattleObjective],
        turnNumber: Int,
        activeSide: TeamSide,
        log: [BattleEvent] = []
    ) {
        self.schemaVersion = schemaVersion
        self.id = id
        self.title = title
        self.map = map
        self.units = units
        self.objectives = objectives
        self.turnNumber = turnNumber
        self.activeSide = activeSide
        self.phase = activeSide == .player ? .playerTurn : .enemyTurn
        self.log = log
    }

    public func unit(id: String) -> UnitData? {
        units.first(where: { $0.id == id })
    }

    public func unit(at position: GridPoint) -> UnitData? {
        units.first(where: { $0.position == position && !$0.isDefeated })
    }

    public func livingUnits(on side: TeamSide) -> [UnitData] {
        units.filter { $0.side == side && !$0.isDefeated }
    }

    public func isOccupied(_ position: GridPoint, excluding unitID: String? = nil) -> Bool {
        units.contains { unit in
            unit.id != unitID && unit.position == position && !unit.isDefeated
        }
    }
}

public enum BattleCommand: Codable, Equatable, Sendable {
    case move(unitID: String, destination: GridPoint)
    case attack(attackerID: String, targetID: String)
    case castSkill(casterID: String, skillID: String, targetID: String)
    case useItem(userID: String, itemID: String, targetID: String?)
    case endTurn(side: TeamSide)
}

