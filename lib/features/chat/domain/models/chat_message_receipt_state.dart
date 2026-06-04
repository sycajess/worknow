/// WhatsApp-style delivery state for outbound chat messages.
enum ChatMessageReceiptState {
  /// Still sending (optimistic) — single grey tick.
  sending,

  /// Saved; recipient appears offline — single grey tick.
  sent,

  /// Recipient online but has not read this message — double grey ticks.
  delivered,

  /// Recipient opened the chat and read through this message — double blue ticks.
  read,
}
