import 'package:flutter/material.dart';
import 'package:nsg_controls/dropdown/nsg_dropdown_menu_item.dart';
import 'package:nsg_data/nsg_data.dart';
import 'nsg_dropdown_menu_overlay.dart';

class NsgDropdownMenu {
  final BuildContext context;
  List<NsgDropdownMenuItem> Function() widgetList;
  final NsgBaseController? listController;

  NsgDropdownMenu({
    required this.context,
    required this.widgetList,
    this.listController,
  });
  OverlayEntry? entry;

  static final _shown = <(NsgDropdownMenu, OverlayEntry)>[];

  /// Closes the topmost open menu; false when none is open.
  ///
  /// The menu is an overlay entry, not a route, so the system Back button
  /// cannot see it: the host app asks here before popping a page.
  static bool closeTop() {
    if (_shown.isEmpty) return false;
    final (menu, target) = _shown.last;
    menu._close(target);
    return true;
  }

  /// A tap outside removes the entry without telling this object, but every
  /// way of closing ends in unmounting it.
  void _track(OverlayEntry target) {
    _shown.add((this, target));
    void onMountChange() {
      if (target.mounted) return;
      target.removeListener(onMountChange);
      _forget(target);
    }

    target.addListener(onMountChange);
  }

  static void _forget(OverlayEntry? target) =>
      _shown.removeWhere((shown) => identical(shown.$2, target));

  void hideOverlay() {
    final target = entry;
    if (target != null) _close(target);
  }

  void _close(OverlayEntry target) {
    final index = _shown.indexWhere((shown) => identical(shown.$2, target));
    if (index < 0) return;
    _shown.removeAt(index);
    if (identical(entry, target)) entry = null;
    target.remove();
  }

  void _dismissAfterBuild(OverlayEntry target) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The invalid entry may have been replaced before this frame ended.
      if (identical(entry, target)) {
        hideOverlay();
      }
    });
  }

  void showOverlay({
    required Function(int index, NsgDropdownMenuItem element) onSelect,
    BuildContext? parentContext,
    Offset? offset,
    Widget? child,
  }) async {
    if (!context.mounted || (parentContext != null && !parentContext.mounted)) {
      return;
    }
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) {
      return;
    }
    late final OverlayEntry currentEntry;
    currentEntry = OverlayEntry(
      builder: (overlayContext) {
        if (!context.mounted ||
            (parentContext != null && !parentContext.mounted)) {
          _dismissAfterBuild(currentEntry);
          return const SizedBox.shrink();
        }
        Offset curOffset = const Offset(0, 0);
        if (offset == null && parentContext != null) {
          final renderObject = parentContext.findRenderObject();
          if (renderObject is! RenderBox ||
              !renderObject.attached ||
              !renderObject.hasSize) {
            _dismissAfterBuild(currentEntry);
            return const SizedBox.shrink();
          }
          curOffset = renderObject.localToGlobal(Offset.zero);
          if (!curOffset.dx.isFinite || !curOffset.dy.isFinite) {
            _dismissAfterBuild(currentEntry);
            return const SizedBox.shrink();
          }
        }
        if (offset != null) {
          curOffset = offset;
        }
        return NsgDropdownMenuOverlay(
          onSelect: (index, element) {
            onSelect(index, element);
            _close(currentEntry);
          },
          listController: listController,
          offset: curOffset,
          widgetList: widgetList,
          entry: currentEntry,
          onDismiss: () => _close(currentEntry),
          child: child,
        );
      },
    );
    entry = currentEntry;
    _track(currentEntry);
    overlay.insert(currentEntry);
  }
}
