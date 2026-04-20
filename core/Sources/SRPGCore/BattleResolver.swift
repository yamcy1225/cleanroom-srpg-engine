import Foundation

public enum BattleResolutionError: Error, LocalizedError, Sendable {
    case invalidCommand(String)
    case unknownUnit(String)
    case notActiveSide(String)
    case alreadyMoved(String)
    case alreadyActed(String)
    case outOfRange(String)
    case insufficientMP(String)
    case missingSkill(String)
    case missingItem(String)

    public var errorDescription: String? {
        switch self {
        case .invalidCommand(let message),
             .unknownUnit(let message),
             .notActiveSide(let message),
             .alreadyMoved(let message),
             .alreadyActed(let message),
             .outOfRange(let message),
             .insufficientMP(let message),
             .missingSkill(let message),
             .missingItem(let message):
            return message
        }
    }
}

public struct BattleResolver: Sendable {
    public var pathfinder: Pathfinder

    public init(pathfinder: Pathfinder = Pathfinder()) {
        self.pathfinder = pathfinder
    }

    public func resolve(_ command: BattleCommand, in state: BattleState) throws -> BattleState {
        var next = state

        switch command {
        case .move(let unitID, let destination):
            let index = try requireUnitIndex(unitID, in: next)
            try ensureActiveControl(of: next.units[index], in: next)
            guard !next.units[index].hasMoved else {
                throw BattleResolutionError.alreadyMoved("Unit \(unitID) has already moved this turn.")
            }

            let reachable = pathfinder.reachablePositions(for: next.units[index], in: next)
            guard reachable.contains(destination) else {
                throw BattleResolutionError.invalidCommand("Destination \(destination.x),\(destination.y) is not reachable for \(unitID).")
            }

            next.units[index].position = destination
            next.units[index].hasMoved = true
            next.log.append(BattleEvent(message: "\(next.units[index].displayName) moved to (\(destination.x), \(destination.y))."))

        case .attack(let attackerID, let targetID):
            let attackerIndex = try requireUnitIndex(attackerID, in: next)
            let targetIndex = try requireUnitIndex(targetID, in: next)
            try ensureActiveControl(of: next.units[attackerIndex], in: next)
            guard !next.units[attackerIndex].hasActed else {
                throw BattleResolutionError.alreadyActed("Unit \(attackerID) has already acted this turn.")
            }
            guard next.units[attackerIndex].position.distance(to: next.units[targetIndex].position) == 1 else {
                throw BattleResolutionError.outOfRange("Basic attacks require adjacent range.")
            }

            let terrainBonus = next.map.tile(at: next.units[targetIndex].position)?.terrain.rules.defenseBonus ?? 0
            let rawDamage = next.units[attackerIndex].attackPower - (next.units[targetIndex].defensePower + terrainBonus)
            let damage = max(1, rawDamage)

            next.units[targetIndex].currentHP = max(0, next.units[targetIndex].currentHP - damage)
            next.units[attackerIndex].hasActed = true
            awardExperience(to: &next.units[attackerIndex], defeatedTarget: next.units[targetIndex].isDefeated, amountOnHit: 12, amountOnDefeat: 40)
            next.log.append(BattleEvent(message: "\(next.units[attackerIndex].displayName) attacked \(next.units[targetIndex].displayName) for \(damage) damage."))

        case .castSkill(let casterID, let skillID, let targetID):
            let casterIndex = try requireUnitIndex(casterID, in: next)
            let targetIndex = try requireUnitIndex(targetID, in: next)
            try ensureActiveControl(of: next.units[casterIndex], in: next)
            guard !next.units[casterIndex].hasActed else {
                throw BattleResolutionError.alreadyActed("Unit \(casterID) has already acted this turn.")
            }
            guard let skill = next.units[casterIndex].skills.first(where: { $0.id == skillID }) else {
                throw BattleResolutionError.missingSkill("Unit \(casterID) does not know skill \(skillID).")
            }
            guard next.units[casterIndex].position.distance(to: next.units[targetIndex].position) <= skill.range else {
                throw BattleResolutionError.outOfRange("Skill \(skillID) is out of range.")
            }
            guard next.units[casterIndex].currentMP >= skill.mpCost else {
                throw BattleResolutionError.insufficientMP("Unit \(casterID) lacks MP for \(skillID).")
            }

            next.units[casterIndex].currentMP -= skill.mpCost
            next.units[casterIndex].hasActed = true
            let casterName = next.units[casterIndex].displayName
            let targetName = next.units[targetIndex].displayName

            switch skill.kind {
            case .support:
                let healing = max(1, skill.power + (next.units[casterIndex].magicPower / 2))
                next.units[targetIndex].currentHP = min(next.units[targetIndex].stats.maxHP, next.units[targetIndex].currentHP + healing)
                next.log.append(BattleEvent(message: "\(casterName) used \(skill.name) on \(targetName), restoring \(healing) HP."))

            case .attack, .magic:
                let terrainBonus = next.map.tile(at: next.units[targetIndex].position)?.terrain.rules.defenseBonus ?? 0
                let offense = skill.kind == .magic ? next.units[casterIndex].magicPower : next.units[casterIndex].attackPower
                let defense = skill.kind == .magic ? next.units[targetIndex].resistancePower : next.units[targetIndex].defensePower
                let damage = max(1, offense + skill.power - (defense + terrainBonus))
                next.units[targetIndex].currentHP = max(0, next.units[targetIndex].currentHP - damage)
                awardExperience(to: &next.units[casterIndex], defeatedTarget: next.units[targetIndex].isDefeated, amountOnHit: 18, amountOnDefeat: 45)
                next.log.append(BattleEvent(message: "\(casterName) used \(skill.name) on \(targetName) for \(damage) damage."))
            }

            if let inflicts = skill.inflicts, !next.units[targetIndex].isDefeated {
                next.units[targetIndex].statusEffects.removeAll(where: { $0.type == inflicts.type })
                next.units[targetIndex].statusEffects.append(inflicts)
                next.log.append(BattleEvent(message: "\(targetName) is now affected by \(inflicts.type.rawValue)."))
            }

        case .useItem(let userID, let itemID, let targetID):
            let userIndex = try requireUnitIndex(userID, in: next)
            try ensureActiveControl(of: next.units[userIndex], in: next)
            guard !next.units[userIndex].hasActed else {
                throw BattleResolutionError.alreadyActed("Unit \(userID) has already acted this turn.")
            }
            guard let itemIndex = next.units[userIndex].items.firstIndex(where: { $0.id == itemID }) else {
                throw BattleResolutionError.missingItem("Unit \(userID) does not carry item \(itemID).")
            }

            let item = next.units[userIndex].items.remove(at: itemIndex)
            let targetIndex = try requireUnitIndex(targetID ?? userID, in: next)
            next.units[targetIndex].currentHP = min(next.units[targetIndex].stats.maxHP, next.units[targetIndex].currentHP + item.healingHP)
            next.units[targetIndex].currentMP = min(next.units[targetIndex].stats.maxMP, next.units[targetIndex].currentMP + item.restoresMP)
            next.units[targetIndex].statusEffects.removeAll(where: { item.cures.contains($0.type) })
            next.units[userIndex].hasActed = true
            next.log.append(BattleEvent(message: "\(next.units[userIndex].displayName) used \(item.name) on \(next.units[targetIndex].displayName)."))

        case .endTurn(let side):
            guard side == next.activeSide else {
                throw BattleResolutionError.notActiveSide("Cannot end turn for \(side.rawValue) while \(next.activeSide.rawValue) is active.")
            }
            next = advanceTurn(from: next)
        }

        next.phase = evaluatePhase(in: next)
        return next
    }

    private func requireUnitIndex(_ unitID: String, in state: BattleState) throws -> Int {
        guard let index = state.units.firstIndex(where: { $0.id == unitID }) else {
            throw BattleResolutionError.unknownUnit("Unknown unit \(unitID).")
        }
        return index
    }

    private func ensureActiveControl(of unit: UnitData, in state: BattleState) throws {
        guard !unit.isDefeated else {
            throw BattleResolutionError.invalidCommand("Unit \(unit.id) is defeated.")
        }
        guard unit.side == state.activeSide else {
            throw BattleResolutionError.notActiveSide("Unit \(unit.id) does not belong to the active side.")
        }
    }

    private func awardExperience(to unit: inout UnitData, defeatedTarget: Bool, amountOnHit: Int, amountOnDefeat: Int) {
        unit.experience += defeatedTarget ? amountOnDefeat : amountOnHit
        while unit.experience >= 100 {
            unit.experience -= 100
            unit.level += 1
            unit.stats.applyLevelUp()
            unit.currentHP = unit.stats.maxHP
            unit.currentMP = unit.stats.maxMP
        }
    }

    private func advanceTurn(from state: BattleState) -> BattleState {
        var next = state
        let newSide: TeamSide = state.activeSide == .player ? .enemy : .player
        next.activeSide = newSide
        if newSide == .player {
            next.turnNumber += 1
        }

        for index in next.units.indices where next.units[index].side == newSide && !next.units[index].isDefeated {
            next.units[index].hasMoved = false
            next.units[index].hasActed = false
            applyTurnStartEffects(to: &next.units[index], log: &next.log)
        }

        next.log.append(BattleEvent(message: "Turn \(next.turnNumber) began for \(newSide.rawValue)."))
        return next
    }

    private func applyTurnStartEffects(to unit: inout UnitData, log: inout [BattleEvent]) {
        var updatedEffects: [StatusEffect] = []

        for var effect in unit.statusEffects {
            switch effect.type {
            case .poison:
                unit.currentHP = max(0, unit.currentHP - max(1, effect.potency))
                log.append(BattleEvent(message: "\(unit.displayName) suffered poison damage."))
            case .stun:
                unit.hasActed = true
                log.append(BattleEvent(message: "\(unit.displayName) is stunned and cannot act freely."))
            case .guardBreak, .haste:
                break
            }

            effect.remainingTurns -= 1
            if effect.remainingTurns > 0 && !unit.isDefeated {
                updatedEffects.append(effect)
            }
        }

        unit.statusEffects = updatedEffects
    }

    private func evaluatePhase(in state: BattleState) -> BattlePhase {
        if state.livingUnits(on: .player).isEmpty {
            return .defeat
        }

        for objective in state.objectives {
            if objective.type == .protectUnit,
               let targetID = objective.targetUnitID,
               let unit = state.unit(id: targetID),
               unit.isDefeated {
                return .defeat
            }
        }

        let victorySatisfied = state.objectives
            .filter { $0.type != .protectUnit }
            .allSatisfy { objective in
                switch objective.type {
                case .defeatAllEnemies:
                    return state.livingUnits(on: .enemy).isEmpty
                case .defeatCommander:
                    guard let targetID = objective.targetUnitID, let unit = state.unit(id: targetID) else {
                        return false
                    }
                    return unit.isDefeated
                case .surviveTurns:
                    guard let turnLimit = objective.turnLimit else {
                        return false
                    }
                    return state.turnNumber >= turnLimit
                case .protectUnit:
                    return true
                }
            }

        if victorySatisfied && !state.objectives.isEmpty {
            return .victory
        }

        return state.activeSide == .player ? .playerTurn : .enemyTurn
    }
}

