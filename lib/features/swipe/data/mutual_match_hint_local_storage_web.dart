// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html show window;

String _key(String uid) => 'worknow_mutual_match_hint_$uid';

bool readMutualMatchHintLocal(String uid) {
  try {
    return html.window.localStorage[_key(uid)] == '1';
  } catch (_) {
    return false;
  }
}

void writeMutualMatchHintLocal(String uid) {
  try {
    html.window.localStorage[_key(uid)] = '1';
  } catch (_) {}
}

void clearMutualMatchHintLocal(String uid) {
  try {
    html.window.localStorage.remove(_key(uid));
  } catch (_) {}
}
