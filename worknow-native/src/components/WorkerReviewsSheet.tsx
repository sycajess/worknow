import { Star, X } from 'lucide-react-native';
import { useEffect, useState } from 'react';
import { ActivityIndicator, Modal, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { fetchReviewsForUser, fetchRatingSummary } from '../data/ratings';
import type { RatingReview } from '../domain/types';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  visible: boolean;
  workerUid: string;
  workerName: string;
  onClose: () => void;
};

export function WorkerReviewsSheet({ visible, workerUid, workerName, onClose }: Props) {
  const [loading, setLoading] = useState(true);
  const [reviews, setReviews] = useState<RatingReview[]>([]);
  const [summary, setSummary] = useState({ average: 0, count: 0 });

  useEffect(() => {
    if (!visible || !workerUid) return;
    setLoading(true);
    void Promise.all([fetchRatingSummary(workerUid), fetchReviewsForUser(workerUid)]).then(
      ([s, r]) => {
        setSummary(s);
        setReviews(r);
        setLoading(false);
      },
    );
  }, [visible, workerUid]);

  if (!visible) return null;

  return (
    <Modal transparent animationType="slide" visible={visible} onRequestClose={onClose}>
      <Pressable style={styles.backdrop} onPress={onClose} />
      <View style={styles.sheet}>
        <View style={styles.head}>
          <View style={{ flex: 1 }}>
            <Text style={styles.title}>Reviews of {workerName}</Text>
            <Text style={styles.sub}>
              {summary.count > 0
                ? `${summary.average.toFixed(1)} ★ · ${summary.count} review${summary.count === 1 ? '' : 's'} from past employers`
                : 'No reviews yet'}
            </Text>
          </View>
          <Pressable onPress={onClose}>
            <X size={18} color={BananiSwipeHire.mutedForeground} />
          </Pressable>
        </View>
        {loading ? (
          <ActivityIndicator color={BananiSwipeHire.green} style={{ marginVertical: 24 }} />
        ) : (
          <ScrollView style={{ maxHeight: 360 }}>
            {reviews.map((r) => (
              <View key={r.id} style={styles.card}>
                <View style={styles.stars}>
                  {Array.from({ length: 5 }).map((_, i) => (
                    <Star
                      key={i}
                      size={12}
                      color={i < r.score ? BananiSwipeHire.gold : BananiSwipeHire.muted}
                      fill={i < r.score ? BananiSwipeHire.gold : 'transparent'}
                    />
                  ))}
                </View>
                {r.reviewText ? <Text style={styles.body}>{r.reviewText}</Text> : null}
              </View>
            ))}
            {!reviews.length ? (
              <Text style={styles.empty}>No written reviews yet — ratings may still appear after completed shifts.</Text>
            ) : null}
          </ScrollView>
        )}
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: { flex: 1, backgroundColor: 'rgba(0,0,0,0.55)' },
  sheet: {
    backgroundColor: BananiSwipeHire.card,
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    padding: 20,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
  },
  head: { flexDirection: 'row', alignItems: 'flex-start', gap: 12, marginBottom: 12 },
  title: { fontSize: 18, fontWeight: '800', color: BananiSwipeHire.foreground },
  sub: { fontSize: 12, color: BananiSwipeHire.mutedForeground, marginTop: 4 },
  card: {
    padding: 12,
    borderRadius: 10,
    backgroundColor: BananiSwipeHire.cardDark,
    marginBottom: 8,
    gap: 6,
  },
  stars: { flexDirection: 'row', gap: 2 },
  body: { fontSize: 13, color: BananiSwipeHire.foreground, lineHeight: 18 },
  empty: { fontSize: 13, color: BananiSwipeHire.mutedForeground, textAlign: 'center', padding: 16 },
});
