import Foundation

public enum TeamSide: String, Codable, CaseIterable, Sendable {
    case player
    case enemy
    case neutral
}

public struct GridPoint: Codable, Hashable, Sendable {
    public var x: Int
    public var y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }

    public func distance(to other: GridPoint) -> Int {
        abs(x - other.x) + abs(y - other.y)
    }

    public var neighbors: [GridPoint] {
        [
            GridPoint(x: x + 1, y: y),
            GridPoint(x: x - 1, y: y),
            GridPoint(x: x, y: y + 1),
            GridPoint(x: x, y: y - 1)
        ]
    }
}

public struct UnitStats: Codable, Equatable, Sendable {
    public var maxHP: Int
    public var maxMP: Int
    public var attack: Int
    public var defense: Int
    public var magic: Int
    public var resistance: Int
    public var move: Int

    public init(
        maxHP: Int,
        maxMP: Int,
        attack: Int,
        defense: Int,
        magic: Int,
        resistance: Int,
        move: Int
    ) {
        self.maxHP = maxHP
        self.maxMP = maxMP
        self.attack = attack
        self.defense = defense
        self.magic = magic
        self.resistance = resistance
        self.move = move
    }

    public mutating func applyLevelUp() {
        maxHP += 2
        maxMP += 1
        attack += 1
        defense += 1
        magic += 1
        resistance += 1
    }
}

public enum TerrainType: String, Codable, Sendable {
    case plains
    case forest
    case fort
    case road
    case water
    case wall
}

public struct TerrainRules: Equatable, Sendable {
    public var movementCost: Int
    public var defenseBonus: Int
    public var blocksGround: Bool

    public init(movementCost: Int, defenseBonus: Int, blocksGround: Bool) {
        self.movementCost = movementCost
        self.defenseBonus = defenseBonus
        self.blocksGround = blocksGround
    }
}

public extension TerrainType {
    var rules: TerrainRules {
        switch self {
        case .plains:
            return TerrainRules(movementCost: 1, defenseBonus: 0, blocksGround: false)
        case .road:
            return TerrainRules(movementCost: 1, defenseBonus: 0, blocksGround: false)
        case .forest:
            return TerrainRules(movementCost: 2, defenseBonus: 1, blocksGround: false)
        case .fort:
            return TerrainRules(movementCost: 1, defenseBonus: 2, blocksGround: false)
        case .water:
            return TerrainRules(movementCost: 99, defenseBonus: 0, blocksGround: true)
        case .wall:
            return TerrainRules(movementCost: 99, defenseBonus: 2, blocksGround: true)
        }
    }
}

public struct TileData: Codable, Equatable, Sendable {
    public var position: GridPoint
    public var terrain: TerrainType

    public init(position: GridPoint, terrain: TerrainType) {
        self.position = position
        self.terrain = terrain
    }
}

public struct MapData: Codable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var width: Int
    public var height: Int
    public var defaultTerrain: TerrainType
    public var tiles: [TileData]

    public init(
        id: String,
        name: String,
        width: Int,
        height: Int,
        defaultTerrain: TerrainType,
        tiles: [TileData]
    ) {
        self.id = id
        self.name = name
        self.width = width
        self.height = height
        self.defaultTerrain = defaultTerrain
        self.tiles = tiles
    }

    public func contains(_ point: GridPoint) -> Bool {
        point.x >= 0 && point.x < width && point.y >= 0 && point.y < height
    }

    public func tile(at point: GridPoint) -> TileData? {
        guard contains(point) else {
            return nil
        }

        if let override = tiles.first(where: { $0.position == point }) {
            return override
        }

        return TileData(position: point, terrain: defaultTerrain)
    }
}

public enum StatusEffectType: String, Codable, Sendable {
    case poison
    case guardBreak
    case haste
    case stun
}

public struct StatusEffect: Codable, Equatable, Sendable {
    public var type: StatusEffectType
    public var remainingTurns: Int
    public var potency: Int

    public init(type: StatusEffectType, remainingTurns: Int, potency: Int) {
        self.type = type
        self.remainingTurns = remainingTurns
        self.potency = potency
    }
}

public enum SkillKind: String, Codable, Sendable {
    case attack
    case magic
    case support
}

public struct SkillDefinition: Codable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var kind: SkillKind
    public var power: Int
    public var range: Int
    public var mpCost: Int
    public var inflicts: StatusEffect?

    public init(
        id: String,
        name: String,
        kind: SkillKind,
        power: Int,
        range: Int,
        mpCost: Int,
        inflicts: StatusEffect? = nil
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.power = power
        self.range = range
        self.mpCost = mpCost
        self.inflicts = inflicts
    }
}

public struct ItemDefinition: Codable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var healingHP: Int
    public var restoresMP: Int
    public var cures: [StatusEffectType]

    public init(
        id: String,
        name: String,
        healingHP: Int = 0,
        restoresMP: Int = 0,
        cures: [StatusEffectType] = []
    ) {
        self.id = id
        self.name = name
        self.healingHP = healingHP
        self.restoresMP = restoresMP
        self.cures = cures
    }
}

public struct EquipmentDefinition: Codable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var attackBonus: Int
    public var defenseBonus: Int
    public var magicBonus: Int
    public var resistanceBonus: Int

    public init(
        id: String,
        name: String,
        attackBonus: Int = 0,
        defenseBonus: Int = 0,
        magicBonus: Int = 0,
        resistanceBonus: Int = 0
    ) {
        self.id = id
        self.name = name
        self.attackBonus = attackBonus
        self.defenseBonus = defenseBonus
        self.magicBonus = magicBonus
        self.resistanceBonus = resistanceBonus
    }
}

public enum ObjectiveType: String, Codable, Sendable {
    case defeatAllEnemies
    case defeatCommander
    case protectUnit
    case surviveTurns
}

public struct BattleObjective: Codable, Equatable, Sendable {
    public var type: ObjectiveType
    public var targetUnitID: String?
    public var turnLimit: Int?

    public init(type: ObjectiveType, targetUnitID: String? = nil, turnLimit: Int? = nil) {
        self.type = type
        self.targetUnitID = targetUnitID
        self.turnLimit = turnLimit
    }
}

public struct DialogueLine: Codable, Equatable, Sendable {
    public var speaker: String
    public var text: String

    public init(speaker: String, text: String) {
        self.speaker = speaker
        self.text = text
    }
}

public struct UnitData: Codable, Equatable, Sendable {
    public var id: String
    public var displayName: String
    public var unitClass: String
    public var side: TeamSide
    public var level: Int
    public var experience: Int
    public var position: GridPoint
    public var currentHP: Int
    public var currentMP: Int
    public var stats: UnitStats
    public var skills: [SkillDefinition]
    public var items: [ItemDefinition]
    public var equipment: [EquipmentDefinition]
    public var statusEffects: [StatusEffect]
    public var hasMoved: Bool
    public var hasActed: Bool

    public init(
        id: String,
        displayName: String,
        unitClass: String,
        side: TeamSide,
        level: Int,
        experience: Int,
        position: GridPoint,
        currentHP: Int,
        currentMP: Int,
        stats: UnitStats,
        skills: [SkillDefinition],
        items: [ItemDefinition],
        equipment: [EquipmentDefinition],
        statusEffects: [StatusEffect] = [],
        hasMoved: Bool = false,
        hasActed: Bool = false
    ) {
        self.id = id
        self.displayName = displayName
        self.unitClass = unitClass
        self.side = side
        self.level = level
        self.experience = experience
        self.position = position
        self.currentHP = currentHP
        self.currentMP = currentMP
        self.stats = stats
        self.skills = skills
        self.items = items
        self.equipment = equipment
        self.statusEffects = statusEffects
        self.hasMoved = hasMoved
        self.hasActed = hasActed
    }

    public var isDefeated: Bool {
        currentHP <= 0
    }

    public var attackPower: Int {
        stats.attack + equipment.reduce(0) { $0 + $1.attackBonus }
    }

    public var defensePower: Int {
        stats.defense + equipment.reduce(0) { $0 + $1.defenseBonus }
    }

    public var magicPower: Int {
        stats.magic + equipment.reduce(0) { $0 + $1.magicBonus }
    }

    public var resistancePower: Int {
        stats.resistance + equipment.reduce(0) { $0 + $1.resistanceBonus }
    }
}

public struct BattleScenarioDocument: Codable, Equatable, Sendable {
    public var schemaVersion: Int
    public var id: String
    public var title: String
    public var map: MapData
    public var units: [UnitData]
    public var objectives: [BattleObjective]
    public var preBattleDialogue: [DialogueLine]
    public var postBattleDialogue: [DialogueLine]

    public init(
        schemaVersion: Int,
        id: String,
        title: String,
        map: MapData,
        units: [UnitData],
        objectives: [BattleObjective],
        preBattleDialogue: [DialogueLine],
        postBattleDialogue: [DialogueLine]
    ) {
        self.schemaVersion = schemaVersion
        self.id = id
        self.title = title
        self.map = map
        self.units = units
        self.objectives = objectives
        self.preBattleDialogue = preBattleDialogue
        self.postBattleDialogue = postBattleDialogue
    }

    public func makeInitialState() -> BattleState {
        BattleState(
            schemaVersion: schemaVersion,
            id: id,
            title: title,
            map: map,
            units: units,
            objectives: objectives,
            turnNumber: 1,
            activeSide: .player,
            log: [BattleEvent(message: "Scenario \(title) loaded")]
        )
    }
}

