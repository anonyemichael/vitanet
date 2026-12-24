import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchActionProvider = StateProvider<String?>((ref) => null);

/// Controls the patient shell's bottom navigation visibility.
final navBarVisibleProvider = StateProvider<bool>((ref) => true);

/// Accumulates small scroll updates so the navbar responds to intentional
/// movement rather than finger jitter.
final navScrollDeltaProvider = StateProvider<double>((ref) => 0);

/// YouTube-style auto-hide without changing the scrollable viewport:
/// scrolling down hides the bar, scrolling up reveals it. The shell overlays
/// the bar on top of the page, so this state change never resizes page content.
bool handleScrollNotification(
  ScrollNotification notification,
  WidgetRef ref,
) {
  if (notification.depth != 0 ||
      notification.metrics.axis != Axis.vertical) {
    return false;
  }

  final pixels = notification.metrics.pixels;
  final maxExtent = notification.metrics.maxScrollExtent;

  // Always make navigation available at either end of a page.
  if (pixels <= 4 || (maxExtent > 0 && pixels >= maxExtent - 4)) {
    if (!ref.read(navBarVisibleProvider)) {
      ref.read(navBarVisibleProvider.notifier).state = true;
    }
    ref.read(navScrollDeltaProvider.notifier).state = 0;
    return false;
  }

  if (notification is ScrollUpdateNotification) {
    final delta = notification.scrollDelta;
    if (delta == null || delta.abs() < 0.5) return false;

    final previous = ref.read(navScrollDeltaProvider);
    // Reset accumulation when the user changes direction.
    final accumulated = previous == 0 || previous.sign == delta.sign
        ? previous + delta
        : delta;
    ref.read(navScrollDeltaProvider.notifier).state = accumulated;

    // A 22px intent threshold filters tiny touch fluctuations.
    if (accumulated >= 22) {
      if (ref.read(navBarVisibleProvider)) {
        ref.read(navBarVisibleProvider.notifier).state = false;
      }
      ref.read(navScrollDeltaProvider.notifier).state = 0;
    } else if (accumulated <= -22) {
      if (!ref.read(navBarVisibleProvider)) {
        ref.read(navBarVisibleProvider.notifier).state = true;
      }
      ref.read(navScrollDeltaProvider.notifier).state = 0;
    }
  }

  return false;
}
