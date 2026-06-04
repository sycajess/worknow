enum ChatMessageType {
  text,
  image,
  document;

  static ChatMessageType fromValue(String value) {
    switch (value) {
      case "text":
        return ChatMessageType.text;
      case "image":
        return ChatMessageType.image;
      case "document":
        return ChatMessageType.document;
      default:
        throw ArgumentError("Unsupported chat message type: $value");
    }
  }

  String get value => name;
}

