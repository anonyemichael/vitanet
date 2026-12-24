import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchActionProvider = StateProvider<String?>((ref) => null);

/// Keep navigation stable while the user scrolls. Explicit UI actions may still
/// control visibility (for example, when entering a focused workflow).
final navBarVisibleProvider = StateProvider<bool>((ref) => true);

/// Scrolling must not change navigation visibility: doing so during a drag
/// causes the interface to move under the user's finger. Allow notifications
/// to bubble to any other listeners without mutating application state.
bool handleScrollNotification(ScrollNotification notification, WidgetRef ref) {
  return false;
}



