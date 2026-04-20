import Darwin
import Foundation
import SRPGCore

@main
enum ContentValidatorCLI {
    static func main() {
        do {
            try run()
        } catch {
            fputs("error: \(error.localizedDescription)\n", stderr)
            exit(1)
        }
    }

    private static func run() throws {
        let arguments = Array(CommandLine.arguments.dropFirst())
        guard !arguments.isEmpty else {
            printUsage()
            return
        }

        let command = arguments[0]
        switch command {
        case "validate":
            let path = arguments.count > 1 ? arguments[1] : "content/test_scenarios/vertical_slice_battle.json"
            try validate(path: path)
        default:
            printUsage()
            throw NSError(domain: "ContentValidatorCLI", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unknown command \(command)."])
        }
    }

    private static func validate(path: String) throws {
        let url = URL(fileURLWithPath: path)
        let validator = ContentValidator()
        let scenario = try validator.loadScenario(from: url)
        let report = validator.validate(scenario: scenario)

        print("Validated: \(url.path)")
        if report.issues.isEmpty {
            print("No issues found.")
            return
        }

        for issue in report.issues {
            print("[\(issue.severity.rawValue.uppercased())] \(issue.message)")
        }

        if report.hasErrors {
            exit(1)
        }
    }

    private static func printUsage() {
        print("Usage:")
        print("  swift run ContentValidatorCLI validate content/test_scenarios/vertical_slice_battle.json")
    }
}

