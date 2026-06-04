export type SwipeDiscoveryFilters = {
  maxDistanceKm: number;
  minPay: number;
  maxPay: number;
  roleCategory: string | null;
  skills: Set<string>;
  availabilityWindows: Set<string>;
  visaStatus: string | null;
  sectorCategory: string | null;
};

export function defaultSwipeFilters(): SwipeDiscoveryFilters {
  return {
    maxDistanceKm: 50,
    minPay: 0,
    maxPay: 300,
    roleCategory: null,
    skills: new Set(),
    availabilityWindows: new Set(),
    visaStatus: null,
    sectorCategory: null,
  };
}

export function hasActiveWorkerDistanceFilter(filters: SwipeDiscoveryFilters): boolean {
  return filters.maxDistanceKm < defaultSwipeFilters().maxDistanceKm;
}

export function hasActiveEmployerDiscoveryFilters(filters: SwipeDiscoveryFilters): boolean {
  const d = defaultSwipeFilters();
  return (
    filters.maxDistanceKm !== d.maxDistanceKm ||
    Boolean(filters.roleCategory?.trim()) ||
    filters.skills.size > 0 ||
    filters.availabilityWindows.size > 0 ||
    Boolean(filters.visaStatus?.trim()) ||
    Boolean(filters.sectorCategory?.trim())
  );
}
