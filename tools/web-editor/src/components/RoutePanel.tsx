type RoutePanelProps = {
  title: string;
  items: string[];
};

export function RoutePanel({ title, items }: RoutePanelProps) {
  return (
    <section className="panel">
      <h2>{title}</h2>
      <ul>
        {items.map((item) => (
          <li key={item}>{item}</li>
        ))}
      </ul>
    </section>
  );
}

