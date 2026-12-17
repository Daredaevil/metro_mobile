import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'fonts.dart';

/// A single-line text box with a flat rectangular outline.
///
/// The border is gray, and turns [metroAccent] while the field is focused.
class MetroTextBox extends StatefulWidget {
  /// A field with optional [placeholder] text. [controller] and [focusNode]
  /// are kept for the life of the field.
  const MetroTextBox({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.obscure = false,
  });

  /// Owns the text. Created internally when null.
  final TextEditingController? controller;

  /// Owns focus. Created internally when null.
  final FocusNode? focusNode;

  /// Gray text shown while the field is empty.
  final String? placeholder;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Hides the characters.
  final bool obscure;

  @override
  State<MetroTextBox> createState() => _MetroTextBoxState();
}

class _MetroTextBoxState extends State<MetroTextBox> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  late final bool _ownsController;
  late final bool _ownsFocus;
  String _text = '';

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _ownsFocus = widget.focusNode == null;
    _focus = widget.focusNode ?? FocusNode();
    _text = _controller.text;
    _controller.addListener(_onController);
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _focus.removeListener(_onFocus);
    if (_ownsController) _controller.dispose();
    if (_ownsFocus) _focus.dispose();
    super.dispose();
  }

  void _onController() {
    final text = _controller.text;
    if (text != _text) {
      _text = text;
      widget.onChanged?.call(text);
    }
    setState(() {});
  }

  void _onFocus() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final placeholder = widget.placeholder;
    final border = _focus.hasFocus ? metroAccent : const Color(0xFF808080);
    return Semantics(
      textField: true,
      label: placeholder,
      value: _controller.text,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: border, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                if (placeholder != null && _controller.text.isEmpty)
                  IgnorePointer(
                    child: Text(
                      placeholder,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: metroText(
                        size: 20,
                        weight: FontWeight.w300,
                        color: const Color(0xFF808080),
                        height: 1.2,
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: EditableText(
                    controller: _controller,
                    focusNode: _focus,
                    style: metroText(
                      size: 20,
                      weight: FontWeight.w300,
                      color: const Color(0xFFFFFFFF),
                      height: 1.2,
                    ),
                    cursorColor: metroAccent,
                    backgroundCursorColor: const Color(0xFF808080),
                    cursorWidth: 2,
                    selectionColor: const Color(0x590050EF),
                    obscureText: widget.obscure,
                    maxLines: 1,
                    keyboardType: TextInputType.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
