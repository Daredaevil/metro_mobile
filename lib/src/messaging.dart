import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// An inbox row with a right-aligned time, unread accent and optional draft.
class MetroThreadRow extends StatelessWidget {
  const MetroThreadRow({
    super.key,
    required this.name,
    required this.preview,
    required this.time,
    required this.onPressed,
    this.unread = false,
    this.draft = false,
    this.accent = MetroColors.accent,
  });
  final String name, preview, time;
  final VoidCallback onPressed;
  final bool unread, draft;
  final Color accent;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 8, 13, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MetroTypography.title.style(
                      unread
                          ? accent.resolveMetro(context)
                          : MetroTheme.of(context).foreground,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  time,
                  style: MetroTypography.caption.style(
                    unread
                        ? accent.resolveMetro(context)
                        : MetroTheme.of(context).muted,
                  ),
                ),
              ],
            ),
            Text.rich(
              TextSpan(
                children: [
                  if (draft)
                    TextSpan(
                      text: 'draft: ',
                      style: MetroTypography.secondary.style(
                        accent.resolveMetro(context),
                      ),
                    ),
                  TextSpan(text: preview),
                ],
              ),
              style: MetroTypography.secondary.style(
                unread
                    ? MetroTheme.of(context).foreground
                    : MetroTheme.of(context).secondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ),
  );
}

/// A rectangular message with an upper-left incoming or lower-right outgoing tail.
class MetroMessageBubble extends StatelessWidget {
  const MetroMessageBubble({
    super.key,
    required this.text,
    required this.time,
    required this.outgoing,
    this.accent = MetroColors.accent,
  });
  final String text, time;
  final bool outgoing;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final color = outgoing
        ? accent.resolveMetro(context)
        : Color.alphaBlend(
            const Color(0x68000000),
            accent.resolveMetro(context),
          );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        outgoing ? 50 : 12,
        outgoing ? 3 : 12,
        outgoing ? 12 : 50,
        outgoing ? 12 : 3,
      ),
      child: Align(
        alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
        child: CustomPaint(
          painter: _Tail(outgoing, color),
          child: ColoredBox(
            color: color,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: MetroTypography.body.style(
                      MetroThemeData.inkFor(color),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: MetroTypography.caption
                        .style(MetroThemeData.inkFor(color))
                        .copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tail extends CustomPainter {
  const _Tail(this.outgoing, this.color);
  final bool outgoing;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    if (outgoing) {
      canvas.translate(size.width, size.height);
      canvas.scale(-1, -1);
    }
    canvas.drawPath(
      Path()
        ..moveTo(12, 1)
        ..lineTo(12, -10)
        ..lineTo(23, 1)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Tail old) =>
      outgoing != old.outgoing || color != old.color;
}

/// A growing, multiline editor. The host owns the controller and decides when
/// to clear it, so a draft can survive navigation and failed sends.
class MetroMessageComposer extends StatefulWidget {
  const MetroMessageComposer({
    super.key,
    required this.controller,
    required this.onSend,
    this.placeholder = 'type a text message',
    this.sendLabel = 'send',
    this.maxLines = 4,
    this.accent = MetroColors.accent,
  }) : assert(maxLines > 0);
  final int maxLines;
  final TextEditingController controller;
  final ValueChanged<String>? onSend;
  final String placeholder, sendLabel;
  final Color accent;
  @override
  State<MetroMessageComposer> createState() => _ComposerState();
}

class _ComposerState extends State<MetroMessageComposer> {
  final _focus = FocusNode();
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_focus, widget.controller]),
    builder: (context, _) {
      final text = widget.controller.text.trim();
      final enabled = text.isNotEmpty && widget.onSend != null;
      final ink = enabled
          ? MetroTheme.of(context).foreground
          : const Color(0xff777777);
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 5, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _focus.requestFocus,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 2,
                      color: _focus.hasFocus
                          ? widget.accent.resolveMetro(context)
                          : const Color(0xff999999),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      if (widget.controller.text.isEmpty)
                        IgnorePointer(
                          child: Text(
                            widget.placeholder,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: MetroTypography.secondary.style(
                              MetroTheme.of(context).secondary,
                            ),
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: EditableText(
                          controller: widget.controller,
                          focusNode: _focus,
                          style: MetroTypography.body.style(
                            MetroTheme.of(context).foreground,
                          ),
                          cursorColor: widget.accent.resolveMetro(context),
                          backgroundCursorColor: const Color(0xff888888),
                          selectionColor: widget.accent
                              .resolveMetro(context)
                              .withAlpha(102),
                          keyboardType: TextInputType.multiline,
                          minLines: 1,
                          maxLines: widget.maxLines,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Semantics(
              container: true,
              button: true,
              enabled: enabled,
              label: widget.sendLabel,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: enabled ? () => widget.onSend!(text) : null,
                child: SizedBox.square(
                  dimension: 50,
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: ink, width: 2),
                      ),
                      child: CustomPaint(
                        size: const Size.square(22),
                        painter: _SendMark(ink),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _SendMark extends CustomPainter {
  const _SendMark(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(2, 3)
        ..lineTo(21, 11)
        ..lineTo(2, 19)
        ..lineTo(4, 12)
        ..lineTo(15, 11)
        ..lineTo(4, 10)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_SendMark old) => color != old.color;
}
