import 'package:material_ui/material_ui.dart';

/// Reusable 4-digit PIN entry: dots + numeric keypad. Owns only the
/// digits typed so far; what a completed PIN means is the caller's job.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onCompleted,
    this.message,
    this.isError = false,
    this.footer,
    this.length = 4,
  });

  final String title;
  final String? message;
  final bool isError;
  final Widget? footer;
  final int length;
  final Future<void> Function(String pin) onCompleted;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _digits = '';
  bool _busy = false;

  Future<void> _tap(String digit) async {
    if (_busy || _digits.length >= widget.length) return;
    setState(() => _digits += digit);
    if (_digits.length == widget.length) {
      _busy = true;
      final pin = _digits;
      try {
        await widget.onCompleted(pin);
      } finally {
        if (mounted) setState(() => _digits = '');
        _busy = false;
      }
    }
  }

  void _backspace() {
    if (_busy || _digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget key(String label) => Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox.square(
            dimension: 72,
            child: FilledButton.tonal(
              key: Key('pin_$label'),
              style: FilledButton.styleFrom(shape: const CircleBorder()),
              onPressed: () => _tap(label),
              child: Text(label, style: text.headlineSmall),
            ),
          ),
        );

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 40, color: scheme.primary),
              const SizedBox(height: 16),
              Text(widget.title,
                  style: text.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Semantics(
                label: '${_digits.length} / ${widget.length}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.length; i++)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _digits.length ? scheme.primary : null,
                          border: Border.all(color: scheme.primary, width: 2),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 48,
                child: Center(
                  child: widget.message == null
                      ? null
                      : Text(
                          widget.message!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: widget.isError ? scheme.error : null,
                          ),
                        ),
                ),
              ),
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ])
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [for (final d in row) key(d)],
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 88),
                  key('0'),
                  SizedBox(
                    width: 88,
                    child: IconButton(
                      tooltip:
                          MaterialLocalizations.of(context).deleteButtonTooltip,
                      onPressed: _backspace,
                      icon: const Icon(Icons.backspace_outlined),
                    ),
                  ),
                ],
              ),
              if (widget.footer != null) widget.footer!,
            ],
          ),
        ),
      ),
    );
  }
}
