export default function AdminEmptyState({ message, error }) {
  if (error) {
    return (
      <div className="p-4 rounded-lg bg-card border border-primary text-sm text-muted-foreground">
        {error}
      </div>
    );
  }
  return (
    <div className="p-4 rounded-lg bg-card border border-border text-sm text-muted-foreground">
      {message}
    </div>
  );
}
