import AdminChartBar from '@/components/AdminChartBar';
import { t } from '@/global/t';

export default function AdminLiveChart({
  data = [],
  label,
  caption,
  loading = false,
  total,
}) {
  const chartData = loading
    ? ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) => ({ day, value: 0 }))
    : data;

  return (
    <div className="flex flex-col gap-3">
      <div className="relative">
        <AdminChartBar data={chartData} label={label} />
        <span className="absolute top-5 right-5 text-[10px] uppercase tracking-wider text-accent px-2 py-1 rounded-md bg-muted border border-border">
          {loading ? t('Syncing…') : t('Live')}
        </span>
      </div>
      <p className="text-xs text-muted-foreground leading-relaxed">
        {caption}
        {!loading && typeof total === 'number' ? ` (${total} recent docs in snapshot)` : ''}
      </p>
    </div>
  );
}
