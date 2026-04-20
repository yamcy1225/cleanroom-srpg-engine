import Foundation

public struct Pathfinder: Sendable {
    public init() {}

    public func reachablePositions(for unit: UnitData, in state: BattleState) -> Set<GridPoint> {
        guard !unit.isDefeated else {
            return []
        }

        var frontier = [unit.position]
        var costSoFar: [GridPoint: Int] = [unit.position: 0]
        var cursor = 0

        while cursor < frontier.count {
            let current = frontier[cursor]
            cursor += 1

            for neighbor in current.neighbors {
                guard let tile = state.map.tile(at: neighbor) else {
                    continue
                }

                if tile.terrain.rules.blocksGround {
                    continue
                }

                if state.isOccupied(neighbor, excluding: unit.id) {
                    continue
                }

                let newCost = (costSoFar[current] ?? 0) + tile.terrain.rules.movementCost
                if newCost > unit.stats.move {
                    continue
                }

                if let oldCost = costSoFar[neighbor], oldCost <= newCost {
                    continue
                }

                costSoFar[neighbor] = newCost
                frontier.append(neighbor)
            }
        }

        return Set(costSoFar.keys)
    }

    public func path(from start: GridPoint, to goal: GridPoint, unit: UnitData, in state: BattleState) -> [GridPoint] {
        guard start != goal else {
            return [start]
        }

        var frontier = [start]
        var cameFrom: [GridPoint: GridPoint] = [:]
        var costSoFar: [GridPoint: Int] = [start: 0]
        var cursor = 0

        while cursor < frontier.count {
            let current = frontier[cursor]
            cursor += 1

            if current == goal {
                break
            }

            for neighbor in current.neighbors {
                guard let tile = state.map.tile(at: neighbor) else {
                    continue
                }

                if tile.terrain.rules.blocksGround {
                    continue
                }

                if state.isOccupied(neighbor, excluding: unit.id), neighbor != goal {
                    continue
                }

                let newCost = (costSoFar[current] ?? 0) + tile.terrain.rules.movementCost
                if newCost > unit.stats.move {
                    continue
                }

                if let oldCost = costSoFar[neighbor], oldCost <= newCost {
                    continue
                }

                costSoFar[neighbor] = newCost
                cameFrom[neighbor] = current
                frontier.append(neighbor)
            }
        }

        guard cameFrom[goal] != nil else {
            return []
        }

        var path = [goal]
        var current = goal
        while current != start, let previous = cameFrom[current] {
            path.append(previous)
            current = previous
        }

        return path.reversed()
    }
}

