import { RoutePanel } from "./components/RoutePanel";

const routes = [
  "Title",
  "Campaign",
  "Battle",
  "Dialogue",
  "Intermission",
  "Save/Load"
];

const assets = [
  "content/test_scenarios/vertical_slice_battle.json",
  "content/sample_maps/border_watch_map.json",
  "content/sample_campaign/interquel_stub.json"
];

export function App() {
  return (
    <main className="app-shell">
      <section className="hero">
        <p className="eyebrow">Cleanroom toolchain scaffold</p>
        <h1>SRPG content editor</h1>
        <p className="lede">
          This browser tool will grow into the primary authoring surface for maps,
          dialogue, battle metadata, and validation previews.
        </p>
      </section>

      <section className="grid">
        <RoutePanel title="Route targets" items={routes} />
        <RoutePanel title="Seed content files" items={assets} />
      </section>
    </main>
  );
}

