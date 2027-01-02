import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Marks a field for [FqFormErrors.revealFirst]. The fields of this package
/// always wrap themselves, so the tree, and the cursor, stay put when the error
/// comes and goes.
class FqErrorAnchor extends StatelessWidget {
  /// Marks [child].
  const FqErrorAnchor({required this.hasError, required this.child, super.key});

  /// Whether the field shows an error now.
  final bool hasError;

  /// The field.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// After a refused save: scrolls to the first field with an error, in the order
/// the form shows them, and puts the cursor in it.
abstract final class FqFormErrors {
  /// Waits for the frame that draws the errors, then reveals the first
  /// one under [context]. Does nothing when no field has an error.
  static void revealFirst(BuildContext context) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!context.mounted) return;
        final anchor = _first(context);
        if (anchor == null) return;
        final still = MediaQuery.disableAnimationsOf(context);
        unawaited(
          Scrollable.ensureVisible(
            anchor,
            alignment: 0.2,
            duration: still ? Duration.zero : const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          ),
        );
        _editableIn(anchor)?.focusNode.requestFocus();
      })
      // A second save with the same errors draws nothing new by itself.
      ..ensureVisualUpdate();
  }

  /// The first [FqErrorAnchor] under [root], depth first.
  static Element? _first(BuildContext root) {
    Element? found;
    void visit(Element element) {
      if (found != null) return;
      final widget = element.widget;
      if (widget is FqErrorAnchor && widget.hasError) {
        found = element;
        return;
      }
      element.visitChildElements(visit);
    }

    root.visitChildElements(visit);
    return found;
  }

  static EditableText? _editableIn(Element root) {
    EditableText? found;
    void visit(Element element) {
      if (found != null) return;
      final widget = element.widget;
      if (widget is EditableText) {
        found = widget;
        return;
      }
      element.visitChildElements(visit);
    }

    visit(root);
    return found;
  }
}
