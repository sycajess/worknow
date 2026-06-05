import {
  BarChart2,
  Bell,
  Briefcase,
  CreditCard,
  Filter,
  Flag,
  Heart,
  LayoutDashboard,
  LogOut,
  MapPin,
  MessageCircle,
  Search,
  Settings,
  ShieldAlert,
  Star,
  ToggleRight,
  User,
  UserPlus,
  Users,
  Video,
  Zap,
} from 'lucide-react';

const ICONS = {
  'bar-chart-2': BarChart2,
  bell: Bell,
  briefcase: Briefcase,
  'credit-card': CreditCard,
  filter: Filter,
  flag: Flag,
  heart: Heart,
  'layout-dashboard': LayoutDashboard,
  'log-out': LogOut,
  'map-pin': MapPin,
  'message-circle': MessageCircle,
  search: Search,
  settings: Settings,
  'shield-alert': ShieldAlert,
  star: Star,
  'toggle-right': ToggleRight,
  user: User,
  'user-plus': UserPlus,
  users: Users,
  video: Video,
  zap: Zap,
};

export default function Icon({ i, size = 16, className = '' }) {
  const LucideIcon = ICONS[i] ?? Zap;
  return <LucideIcon size={size} className={className} aria-hidden />;
}
