import { Image, type ImageProps, StyleSheet, View } from 'react-native';

type Props = ImageProps & {
  uri: string;
  fallbackColor?: string;
};

export function BananiImage({ uri, style, fallbackColor = '#1a2035', ...rest }: Props) {
  return (
    <View style={[styles.wrap, style]}>
      <Image source={{ uri }} style={StyleSheet.absoluteFill} resizeMode="cover" {...rest} />
      <View style={[StyleSheet.absoluteFill, { backgroundColor: fallbackColor, opacity: 0.25 }]} />
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { overflow: 'hidden', backgroundColor: '#1a2035' },
});
