import { ScrollView, StyleSheet, Text, View } from 'react-native';

type Props = {
  headers: string[];
  rows: string[][];
};

export function AdminTable({ headers, rows }: Props) {
  return (
    <View style={styles.card}>
      <ScrollView horizontal showsHorizontalScrollIndicator>
        <View>
          <View style={styles.headerRow}>
            {headers.map((h) => (
              <Text key={h} style={styles.headerCell}>
                {h}
              </Text>
            ))}
          </View>
          {rows.map((row, i) => (
            <View key={`row-${i}`} style={styles.dataRow}>
              {row.map((cell, j) => (
                <Text key={`${i}-${j}`} style={styles.dataCell} selectable>
                  {cell}
                </Text>
              ))}
            </View>
          ))}
        </View>
      </ScrollView>
    </View>
  );
}

const COL_MIN = 120;

const styles = StyleSheet.create({
  card: {
    borderRadius: 12,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.15)',
    backgroundColor: 'rgba(255,255,255,0.04)',
    overflow: 'hidden',
  },
  headerRow: { flexDirection: 'row', backgroundColor: 'rgba(255,255,255,0.08)' },
  headerCell: {
    minWidth: COL_MIN,
    paddingHorizontal: 10,
    paddingVertical: 10,
    fontSize: 11,
    fontWeight: '800',
    color: 'rgba(255,255,255,0.7)',
  },
  dataRow: {
    flexDirection: 'row',
    borderTopWidth: 1,
    borderTopColor: 'rgba(255,255,255,0.08)',
  },
  dataCell: {
    minWidth: COL_MIN,
    paddingHorizontal: 10,
    paddingVertical: 8,
    fontSize: 11,
    color: '#f5f5f5',
  },
});
