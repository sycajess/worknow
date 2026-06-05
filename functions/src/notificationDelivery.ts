import type {Firestore} from "firebase-admin/firestore";
import {FieldValue} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import * as logger from "firebase-functions/logger";

export type NotificationEventPayload = {
  eventType?: string;
  source?: string;
  actorUid?: string;
  targetUid?: string;
  targetUids?: unknown;
  conversationId?: string;
  matchId?: string;
  entity?: Record<string, unknown>;
  payload?: Record<string, unknown>;
  idempotencyKey?: string;
  delivery?: Record<string, unknown>;
  deepLink?: Record<string, unknown>;
};

type ChannelPreference = {
  enabled?: boolean;
  mutedUntil?: unknown;
};

type NotificationPreferenceModel = {
  channels?: {
    push?: ChannelPreference;
    inApp?: ChannelPreference;
  };
  categories?: Record<string, {
    push?: ChannelPreference;
    inApp?: ChannelPreference;
  }>;
};

function trimmed(value: string | undefined): string {
  return (value ?? "").trim();
}

function asStringArray(value: unknown): string[] {
  if (!Array.isArray(value)) return [];
  return value.filter((v): v is string => typeof v === "string").map((s) => trimmed(s)).filter(Boolean);
}

/** Resolve notification recipients for delivery (push + in-app). */
export async function resolveRecipientUids(
  db: Firestore,
  data: NotificationEventPayload,
): Promise<string[]> {
  const direct = trimmed(data.targetUid);
  if (direct) {
    return [direct];
  }
  const list = asStringArray(data.targetUids);
  if (list.length > 0) {
    return list;
  }
  const conversationId = trimmed(data.conversationId);
  const actorUid = trimmed(data.actorUid);
  if (!conversationId || !actorUid) {
    return [];
  }
  const snap = await db.collection("conversations").doc(conversationId).get();
  const participants = asStringArray(snap.data()?.participantUids);
  return participants.filter((uid) => uid !== actorUid);
}

async function loadFcmTokens(
  db: Firestore,
  uid: string,
): Promise<string[]> {
  const snap = await db.collection("users").doc(uid).get();
  const raw = snap.data()?.fcmTokens;
  return asStringArray(raw);
}

async function loadNotificationPreferences(
  db: Firestore,
  uid: string,
): Promise<NotificationPreferenceModel> {
  const snap = await db.collection("users").doc(uid).get();
  return (snap.data()?.notificationPreferences as NotificationPreferenceModel | undefined) ?? {};
}

function mapEventTypeToCategory(eventType: string): string {
  if (eventType.startsWith("chat_")) return "messages";
  if (eventType.startsWith("schedule_")) return "scheduling";
  if (eventType.startsWith("match_") || eventType === "worker_incoming_like") {
    return "matches";
  }
  if (eventType.startsWith("shift_")) return "scheduling";
  return "general";
}

function parseTimestamp(value: unknown): Date | null {
  if (!value) return null;
  if (value instanceof Date) return value;
  if (typeof value === "number") return new Date(value);
  if (typeof value === "string") {
    const t = Date.parse(value);
    return Number.isNaN(t) ? null : new Date(t);
  }
  if (typeof value === "object" && value !== null && "toDate" in value) {
    const maybe = value as {toDate?: () => Date};
    if (typeof maybe.toDate === "function") return maybe.toDate();
  }
  return null;
}

function isChannelEnabled(
  channel: "push" | "inApp",
  category: string,
  prefs: NotificationPreferenceModel,
): boolean {
  const categoryPref = prefs.categories?.[category]?.[channel];
  const globalPref = prefs.channels?.[channel];
  const selected = categoryPref ?? globalPref;
  const enabled = selected?.enabled ?? true;
  if (!enabled) return false;
  const mutedUntil = parseTimestamp(selected?.mutedUntil);
  if (mutedUntil && mutedUntil.getTime() > Date.now()) {
    return false;
  }
  return true;
}

function truncateLabel(value: string, max = 40): string {
  const v = trimmed(value);
  if (v.length <= max) return v;
  return `${v.slice(0, max - 1)}…`;
}

async function resolveProfileLabel(db: Firestore, uid: string): Promise<string> {
  const id = trimmed(uid);
  if (!id) return "Someone";

  const workerSnap = await db.collection("worker_profiles").doc(id).get();
  if (workerSnap.exists) {
    const data = workerSnap.data() ?? {};
    const legacyName = trimmed(data.displayName as string | undefined) ||
      trimmed(data.name as string | undefined);
    if (legacyName) return legacyName;
    const first = trimmed(data.firstName as string | undefined);
    const middle = trimmed(data.middleName as string | undefined);
    const last = trimmed(data.lastName as string | undefined);
    const combined = [first, middle, last].filter(Boolean).join(" ").trim();
    if (combined) return combined;
  }

  const employerSnap = await db.collection("employer_profiles").doc(id).get();
  if (employerSnap.exists) {
    const company = trimmed(employerSnap.data()?.companyName as string | undefined);
    if (company) return company;
  }

  return "Someone";
}

async function resolveJobTitle(db: Firestore, jobId: string): Promise<string> {
  const id = trimmed(jobId);
  if (!id) return "";
  const snap = await db.collection("job_postings").doc(id).get();
  if (!snap.exists) return "";
  return trimmed(snap.data()?.title as string | undefined);
}

/** Static copy for event types that do not need profile lookups. */
function buildHumanCopyFallback(data: NotificationEventPayload): {title: string; body: string} {
  const eventType = trimmed(data.eventType).toLowerCase();
  switch (eventType) {
  case "shift_sent":
    return {
      title: "New shift",
      body: "You have a new shift assignment — open Work to view details.",
    };
  case "job_posted_nearby":
    return {title: "New job nearby", body: "A new job was posted near your area."};
  case "job_preference_match":
    return {title: "Job matches your preferences", body: "A newly posted job matches your filters and skills."};
  case "high_paying_job_alert":
    return {title: "High-paying job alert", body: "A high-paying opportunity just became available."};
  case "candidate_match_alert":
    return {title: "New matching candidate", body: "A worker matches your hiring filters."};
  case "high_demand_worker_alert":
    return {title: "High-demand worker nearby", body: "A highly relevant worker is available now."};
  case "schedule_interview_reminder":
    return {title: "Interview reminder", body: "Reminder: you have an upcoming interview or shift."};
  case "profile_incomplete_reminder":
    return {title: "Complete your profile", body: "Finish your profile to get better matches."};
  case "add_skills_reminder":
    return {title: "Add skills for better matches", body: "Add your top skills to improve job relevance."};
  case "upload_resume_reminder":
    return {title: "Upload resume (optional)", body: "Upload your resume to help employers review faster."};
  case "ready_now_boost_active":
    return {title: "Ready to Work Now active", body: "Your boosted visibility is currently active."};
  case "ready_now_boost_expiring":
    return {title: "Ready to Work boost expiring", body: "Your boost expires in under 24 hours."};
  case "schedule_proposal_created":
    return {title: "Interview proposed", body: "Someone proposed a time for your interview or trial shift."};
  case "schedule_proposal_updated":
    return {title: "Proposal updated", body: "A schedule proposal time was updated."};
  case "schedule_proposal_accepted":
    return {title: "Interview confirmed", body: "A proposed interview time was accepted."};
  case "schedule_proposal_declined":
    return {title: "Proposal declined", body: "A schedule proposal was declined."};
  case "schedule_proposal_countered":
    return {title: "Counter proposal", body: "A new time was proposed for your interview."};
  case "schedule_appointment_rescheduled":
    return {title: "Interview rescheduled", body: "Your interview or shift time was updated."};
  case "schedule_appointment_canceled":
    return {title: "Interview canceled", body: "An interview or shift was canceled."};
  case "video_call_incoming":
    return {title: "Incoming video call", body: "You have an incoming interview call."};
  case "video_call_missed":
    return {title: "Missed video call", body: "You missed an interview call. Reopen chat to reconnect."};
  case "video_call_started":
    return {title: "Video call started", body: "Interview call is now active."};
  case "video_call_ended":
    return {title: "Video call ended", body: "Interview call has ended."};
  case "contract_available":
    return {title: "New contract available", body: "You received a new contract to review."};
  case "contract_accepted":
    return {title: "Contract accepted", body: "Worker accepted the contract. Assignment is now active."};
  case "contract_rejected":
    return {title: "Contract rejected", body: "Worker rejected the contract and may need updates."};
  case "contract_needs_revision":
    return {title: "Contract needs revision", body: "Worker requested clarification or revisions in chat."};
  case "shift_completed":
    return {
      title: "Shift complete",
      body: "Your scheduled shift has ended. Open Work to review pay and rate your experience.",
    };
  case "rating_upcoming_reminder":
    return {
      title: "Rating opens after your shift",
      body: "When your shift ends, you can leave a quick rating from the Work tab.",
    };
  case "rating_review_reminder":
    return {
      title: "Rate your shift",
      body: "How did this shift go? Leave a 1–5 star rating when you have a moment.",
    };
  case "payment_received":
    return {title: "Payment received", body: "Funds for a completed shift have been marked as paid."};
  default:
    return {title: "WorkNow update", body: "You have a new notification."};
  }
}

export type HumanCopyResult = {
  title: string;
  body: string;
  displayPayload: Record<string, unknown>;
};

export async function buildHumanCopy(
  db: Firestore,
  data: NotificationEventPayload,
): Promise<HumanCopyResult> {
  const eventType = trimmed(data.eventType).toLowerCase();
  const payload = {...(data.payload ?? {})};
  const actorUid = trimmed(data.actorUid);

  switch (eventType) {
  case "match_created": {
    const otherName = truncateLabel(await resolveProfileLabel(db, actorUid));
    return {
      title: `Match with ${otherName}`,
      body: `You and ${otherName} matched — open chat to say hello.`,
      displayPayload: {...payload, actorDisplayName: otherName},
    };
  }
  case "worker_incoming_like": {
    const employerName = truncateLabel(await resolveProfileLabel(db, actorUid));
    const jobId = trimmed(String(payload.jobId ?? ""));
    const jobTitle = jobId ? truncateLabel(await resolveJobTitle(db, jobId), 48) : "";
    return {
      title: "New like",
      body: jobTitle.length > 0 ?
        `${employerName} liked you for ${jobTitle}` :
        `${employerName} liked your profile`,
      displayPayload: {
        ...payload,
        actorDisplayName: employerName,
        ...(jobTitle ? {jobTitle} : {}),
      },
    };
  }
  case "chat_message_created": {
    const senderName = truncateLabel(await resolveProfileLabel(db, actorUid));
    const preview = trimmed(String(payload.preview ?? ""));
    return {
      title: senderName,
      body: preview.length > 0 ? preview.slice(0, 140) : `${senderName} sent you a message`,
      displayPayload: {...payload, actorDisplayName: senderName},
    };
  }
  case "chat_attachment_shared": {
    const senderName = truncateLabel(await resolveProfileLabel(db, actorUid));
    return {
      title: senderName,
      body: `${senderName} shared a file in chat`,
      displayPayload: {...payload, actorDisplayName: senderName},
    };
  }
  case "shift_completed":
    return {
      title: "Shift complete",
      body: "Your scheduled shift has ended. Open Work to review pay and rate your experience.",
      displayPayload: payload,
    };
  case "rating_upcoming_reminder":
    return {
      title: "Rating opens after your shift",
      body: "When your shift ends, you can leave a quick rating from the Work tab.",
      displayPayload: payload,
    };
  case "rating_review_reminder":
    return {
      title: "Rate your shift",
      body: "How did this shift go? Leave a 1–5 star rating when you have a moment.",
      displayPayload: payload,
    };
  case "payment_received":
    return {
      title: "Payment received",
      body: "Funds for a completed shift have been marked as paid.",
      displayPayload: payload,
    };
  default: {
    const fallback = buildHumanCopyFallback(data);
    return {
      title: fallback.title,
      body: fallback.body,
      displayPayload: payload,
    };
  }
  }
}

function stringifyData(data: Record<string, unknown>): Record<string, string> {
  const out: Record<string, string> = {};
  for (const [k, v] of Object.entries(data)) {
    if (v === undefined || v === null) continue;
    out[k] = typeof v === "string" ? v : JSON.stringify(v);
  }
  return out;
}

function toDeepLink(data: NotificationEventPayload): Record<string, unknown> {
  const deepLink = (data.deepLink ?? {}) as Record<string, unknown>;
  const routePath = trimmed(String(deepLink.routePath ?? ""));
  const fallbackRoutePath = trimmed(String(deepLink.fallbackRoutePath ?? "/notifications"));
  const context = (deepLink.context ?? {}) as Record<string, unknown>;
  return {
    "routePath": routePath.length === 0 ? "/notifications" : routePath,
    "fallbackRoutePath": fallbackRoutePath.length === 0 ? "/notifications" : fallbackRoutePath,
    "context": context,
  };
}

export type DeliveryResult = {
  deliveryField: Record<string, unknown>;
};

/**
 * Writes in-app notification rows and attempts FCM; returns Firestore `delivery` map
 * with per-channel and per-target status for observability.
 */
export async function executeNotificationDelivery(
  db: Firestore,
  eventId: string,
  data: NotificationEventPayload,
): Promise<DeliveryResult> {
  const alreadyDone =
    (data.delivery as {channels?: {inApp?: {status?: string}}} | undefined)?.channels?.inApp?.status === "sent";
  if (alreadyDone) {
    return {deliveryField: data.delivery as Record<string, unknown>};
  }

  const recipientUids = await resolveRecipientUids(db, data);
  if (recipientUids.length === 0) {
    logger.warn("No recipients for notification event", {eventId});
    return {
      deliveryField: {
        channels: {
          inApp: {status: "failed", error: "no_recipients"},
          push: {status: "failed", error: "no_recipients"},
        },
        updatedAt: FieldValue.serverTimestamp(),
      },
    };
  }

  const {title, body, displayPayload} = await buildHumanCopy(db, data);
  const mergedPayload = {...(data.payload ?? {}), ...displayPayload};
  const messaging = getMessaging();
  const eventType = trimmed(data.eventType).toLowerCase();
  const category = mapEventTypeToCategory(eventType);
  const deepLink = toDeepLink(data);

  const pushTargets: Record<string, {status: string; error?: string; attempts?: number}> = {};
  const inAppTargets: Record<string, {status: string; reason?: string}> = {};

  for (const uid of recipientUids) {
    const preferences = await loadNotificationPreferences(db, uid);

    if (isChannelEnabled("inApp", category, preferences)) {
      const inAppDocId = recipientUids.length === 1 ? eventId : `${eventId}__${uid}`;
      const inAppRef = db
        .collection("users")
        .doc(uid)
        .collection("in_app_notifications")
        .doc(inAppDocId);

      await inAppRef.set(
        {
          notificationEventId: eventId,
          eventType: trimmed(data.eventType),
          title,
          body,
          read: false,
          actorUid: trimmed(data.actorUid) || null,
          entity: data.entity ?? null,
          payload: mergedPayload,
          deepLink,
          matchId: trimmed(data.matchId) || null,
          conversationId: trimmed(data.conversationId) || null,
          createdAt: FieldValue.serverTimestamp(),
        },
        {merge: true},
      );
      inAppTargets[uid] = {status: "sent"};
    } else {
      inAppTargets[uid] = {status: "skipped", reason: "preference_disabled_or_muted"};
    }

    if (!isChannelEnabled("push", category, preferences)) {
      pushTargets[uid] = {status: "skipped", error: "preference_disabled_or_muted", attempts: 0};
      continue;
    }

    const tokens = await loadFcmTokens(db, uid);
    if (tokens.length === 0) {
      pushTargets[uid] = {status: "skipped", error: "no_fcm_tokens", attempts: 0};
      continue;
    }

    try {
      const resp = await messaging.sendEachForMulticast({
        tokens,
        notification: {title, body},
        data: stringifyData({
          eventType: trimmed(data.eventType),
          notificationEventId: eventId,
          matchId: trimmed(data.matchId),
          conversationId: trimmed(data.conversationId),
          deepLinkRoutePath: String(deepLink.routePath ?? ""),
          deepLinkFallbackRoutePath: String(deepLink.fallbackRoutePath ?? "/notifications"),
          ...flattenPayload(data.payload),
        }),
      });
      const failed = resp.responses.filter((r) => !r.success);
      if (failed.length === 0) {
        pushTargets[uid] = {status: "sent", attempts: 1};
      } else {
        const firstErr = failed[0]?.error?.message ?? "unknown";
        pushTargets[uid] = {status: "failed", error: firstErr, attempts: 1};
      }
    } catch (err) {
      const msg = err instanceof Error ? err.message : String(err);
      pushTargets[uid] = {status: "failed", error: msg, attempts: 1};
      logger.error("FCM multicast failed", {eventId, uid, error: msg});
    }
  }

  const statuses = Object.values(pushTargets).map((t) => t.status);
  let pushAggregate: "sent" | "failed" | "partial" | "skipped" = "skipped";
  if (statuses.length > 0) {
    const allSent = statuses.every((s) => s === "sent");
    const allNoToken = statuses.every((s) => s === "skipped");
    const allFailed = statuses.every((s) => s === "failed");
    if (allSent) pushAggregate = "sent";
    else if (allNoToken) pushAggregate = "skipped";
    else if (allFailed) pushAggregate = "failed";
    else pushAggregate = "partial";
  }

  const inAppStatuses = Object.values(inAppTargets).map((t) => t.status);
  let inAppAggregate: "sent" | "failed" | "partial" | "skipped" = "skipped";
  if (inAppStatuses.length > 0) {
    const allSent = inAppStatuses.every((s) => s === "sent");
    const allSkipped = inAppStatuses.every((s) => s === "skipped");
    if (allSent) inAppAggregate = "sent";
    else if (allSkipped) inAppAggregate = "skipped";
    else inAppAggregate = "partial";
  }

  const retrySafe = {
    maxRetries: 5,
    retryCount: 0,
    nextAttemptAt: null,
  };

  const deliveryField: Record<string, unknown> = {
    channels: {
      inApp: {
        status: inAppAggregate,
        recipientCount: recipientUids.length,
        targets: inAppTargets,
        updatedAt: FieldValue.serverTimestamp(),
      },
      push: {
        status: pushAggregate,
        targets: pushTargets,
        updatedAt: FieldValue.serverTimestamp(),
        ...retrySafe,
      },
    },
    updatedAt: FieldValue.serverTimestamp(),
  };

  return {deliveryField};
}

function flattenPayload(payload: Record<string, unknown> | undefined): Record<string, unknown> {
  if (!payload) return {};
  const flat: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(payload)) {
    if (v === null || v === undefined) continue;
    flat[`payload_${k}`] = v;
  }
  return flat;
}
