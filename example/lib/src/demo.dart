import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// One widget under its name.
class Demo extends StatelessWidget {
  const Demo(this.name, {required this.child, super.key});

  /// The name of the class, to look for in the code.
  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: FqSpacing.s8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          name,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.start,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: FqColors.of(context).muted),
        ),
        const SizedBox(height: FqSpacing.s2),
        child,
      ],
    ),
  );
}

/// Holds the [initial] value of one demo while it is played with. In an app the
/// value is in the app's own state.
class Live<T> extends StatefulWidget {
  const Live(this.initial, this.builder, {super.key});

  final T initial;
  final Widget Function(T value, ValueChanged<T> change) builder;

  @override
  State<Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<Live<T>> {
  late final ValueNotifier<T> _value = ValueNotifier<T>(widget.initial);

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<T>(
    valueListenable: _value,
    builder: (context, value, _) =>
        widget.builder(value, (changed) => _value.value = changed),
  );
}

/// Widgets one under the other.
class Spaced extends StatelessWidget {
  const Spaced({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: FqSpacing.s3,
    children: children,
  );
}
