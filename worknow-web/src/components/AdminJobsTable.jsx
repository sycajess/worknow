export const displayName = 'Admin Jobs Table';
export const shortDescription = 'Job listings table for admin dashboard';

import Icon from '@/global/Icon';

const jobs = [
  { title: 'Barista', employer: 'Brew & Co.', location: 'Melbourne CBD', pay: '$28/hr', sector: 'Hospitality', status: 'Active', applicants: 14, posted: '12 Jun 2025' },
  { title: 'Care Assistant', employer: 'SunBridge Care', location: 'Sydney North', pay: '$32/hr', sector: 'Care', status: 'Active', applicants: 8, posted: '11 Jun 2025' },
  { title: 'Retail Sales Associate', employer: 'UrbanThread', location: 'Brisbane CBD', pay: '$24/hr', sector: 'Retail', status: 'Active', applicants: 22, posted: '10 Jun 2025' },
  { title: 'Kitchen Hand', employer: 'Mango Hospitality', location: 'Perth CBD', pay: '$26/hr', sector: 'Hospitality', status: 'Paused', applicants: 3, posted: '9 Jun 2025' },
  { title: 'Event Staff', employer: 'Nightflow Events', location: 'Melbourne South', pay: '$29/hr', sector: 'Events', status: 'Flagged', applicants: 0, posted: '7 Jun 2025' },
];

const statusColor = {
  Active: 'bg-accent text-accent-foreground',
  Paused: 'bg-muted text-muted-foreground',
  Flagged: 'bg-primary text-primary-foreground',
};

import { t } from '@/global/t';
export default function AdminJobsTable() {
  return (
    <div className="flex flex-col gap-4 p-5 rounded-lg bg-card border border-border">
      <div className="flex items-center justify-between">
        <span className="text-sm font-headings font-bold text-foreground">{t('Job Listings')}</span>
        <div className="flex items-center gap-2">
          <div className="flex items-center gap-2 px-3 py-1.5 rounded-md bg-input border border-border text-sm text-muted-foreground font-body">
            <Icon i="search" size={13} />
            <span>{t('Search jobs...')}</span>
          </div>
          <button className="flex items-center gap-1 px-3 py-1.5 rounded-md border border-border text-xs text-muted-foreground font-body">
            <Icon i="filter" size={12} />{t('Filter')}
          </button>
        </div>
      </div>
      <div className="flex flex-col">
        <div className="grid grid-cols-8 gap-3 px-3 py-2 text-xs text-muted-foreground font-body border-b border-border">
          <span className="col-span-2">{t('Job Title')}</span>
          <span>{t('Employer')}</span>
          <span>{t('Location')}</span>
          <span>{t('Pay')}</span>
          <span>{t('Sector')}</span>
          <span>{t('Status')}</span>
          <span>{t('Applicants')}</span>
        </div>
        {jobs.map((j, i) => (
          <div key={i} className="grid grid-cols-8 gap-3 px-3 py-3 border-b border-border last:border-0 items-center">
            <span className="col-span-2 text-sm text-foreground font-body font-medium">{j.title}</span>
            <span className="text-xs text-muted-foreground font-body">{j.employer}</span>
            <span className="text-xs text-muted-foreground font-body">{j.location}</span>
            <span className="text-xs text-accent font-body font-medium">{j.pay}</span>
            <span className="text-xs text-muted-foreground font-body">{j.sector}</span>
            <span className={`text-xs font-body px-2 py-0.5 rounded-md w-fit ${statusColor[j.status]}`}>{j.status}</span>
            <span className="text-sm text-foreground font-body font-medium">{j.applicants}</span>
          </div>
        ))}
      </div>
    </div>
  );
}
