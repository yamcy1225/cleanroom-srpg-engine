# Apple Shell Scaffolding

- `SRPGGameShell`: shared SwiftUI route model and placeholder shell views
- `SRPGMacApp`: macOS app entry point
- `iOSAppScaffold/`: iPhone app shell source stub for future Xcode target wiring

The runtime plan is:

1. Keep battle rules in `SRPGCore`.
2. Keep route/view composition in `SRPGGameShell`.
3. Wire platform-native app targets in Xcode as the shell grows.
4. Keep save sync interfaces platform-agnostic until Apple cloud research is finalized.

