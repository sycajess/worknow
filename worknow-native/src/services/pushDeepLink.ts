import { conversationIdFromMatchId } from '../data/matchIdUtils';
import type { InAppNotification } from '../domain/types';

export type PushPayload = Record<string, string | undefined>;

/** Resolves expo-router path from FCM / in-app notification data (Cloud Functions shape). */
export function resolveNotificationRoute(data: PushPayload): string {
  const routePath = (data.deepLinkRoutePath ?? data.routePath ?? '').trim();

  const fallback = (
    data.deepLinkFallbackRoutePath ??
    data.fallbackRoutePath ??
    '/notifications'
  ).trim();

  const conversationId = (data.conversationId ?? '').trim();
  const matchId = (data.matchId ?? '').trim();
  const eventType = (data.eventType ?? '').trim().toLowerCase();

  if (routePath.startsWith('/chat/') && routePath.length > 6) {
    return routePath;
  }

  if (conversationId) {
    return `/chat/${conversationId}`;
  }

  if (matchId && (eventType.includes('match') || eventType.includes('chat'))) {
    return `/chat/${conversationIdFromMatchId(matchId)}`;
  }

  if (routePath.startsWith('/')) {
    return routePath;
  }

  return fallback.startsWith('/') ? fallback : '/notifications';
}

export function routeFromInAppNotification(item: InAppNotification): string {
  const dl = item.deepLink;
  return resolveNotificationRoute({
    deepLinkRoutePath: dl?.routePath ?? '',
    deepLinkFallbackRoutePath: dl?.fallbackRoutePath ?? '/notifications',
    conversationId: item.conversationId ?? undefined,
    matchId: item.matchId ?? undefined,
    eventType: item.eventType,
  });
}

export function payloadFromUnknown(raw: Record<string, unknown> | undefined): PushPayload {
  if (!raw) return {};
  const out: PushPayload = {};
  for (const [k, v] of Object.entries(raw)) {
    if (v === undefined || v === null) continue;
    out[k] = typeof v === 'string' ? v : String(v);
  }
  return out;
}
