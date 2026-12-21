part of 'main.dart';

String _stamp(DateTime t) => '${t.hour}:${t.minute.toString().padLeft(2, '0')}';

typedef _Message = ({String text, DateTime time, bool outgoing});

class _Thread {
  _Thread(this.name, {this.unread = false});
  final String name;
  final messages = <_Message>[];
  String draft = '';
  bool unread;
}

class _Inbox extends ChangeNotifier {
  _Inbox() {
    final now = DateTime.now();
    void seed(String name, bool unread, List<(int, bool, String)> history) {
      final thread = _Thread(name, unread: unread);
      for (final (minutes, outgoing, text) in history) {
        thread.messages.add((
          text: text,
          time: now.subtract(Duration(minutes: minutes)),
          outgoing: outgoing,
        ));
      }
      threads.add(thread);
    }

    seed('Ada Lovelace', true, [
      (42, false, 'Coffee before the design review?'),
      (39, true, 'Yes! How about the place by the station?'),
      (31, false, 'Sounds good. I’ll grab a table.'),
      (12, true, 'I’ll bring the sketches.'),
      (2, false, 'Are you on your way?'),
    ]);
    seed('Grace Hopper', true, [
      (20, true, 'Still on for dinner?'),
      (6, false, 'See you at eight.'),
    ]);
    seed('Alan Kay', false, [
      (47, false, 'The prints are ready.'),
      (40, true, 'I’ll pick them up tomorrow.'),
    ]);
    seed('Margaret Hamilton', false, [(90, false, 'The review is at eleven.')]);
    seed('Barbara Liskov', false, [(143, false, 'Thank you for the notes!')]);
  }
  final threads = <_Thread>[];
  int get unread => threads.where((t) => t.unread).length;
  _Thread read(String name) {
    final thread =
        threads
            .where((t) => t.name.toLowerCase() == name.toLowerCase())
            .firstOrNull ??
        _Thread(name);
    thread.unread = false;
    notifyListeners();
    return thread;
  }

  void edit(_Thread thread, String draft) {
    thread.draft = draft;
    if (!threads.contains(thread) && draft.trim().isNotEmpty) {
      threads.insert(0, thread);
    }
    if (thread.messages.isEmpty && draft.trim().isEmpty) threads.remove(thread);
    notifyListeners();
  }

  void send(_Thread thread, String text) {
    thread.messages.add((text: text, time: DateTime.now(), outgoing: true));
    thread.draft = '';
    threads.remove(thread);
    threads.insert(0, thread);
    notifyListeners();
  }
}

class _MessagingIcon extends StatelessWidget {
  const _MessagingIcon();
  @override
  Widget build(BuildContext context) {
    final inbox = context.findAncestorStateOfType<_PhoneState>()!._inbox;
    return ListenableBuilder(
      listenable: inbox,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MetroIcon(MetroIconKind.message, size: 38),
          if (inbox.unread > 0)
            Text(' ${inbox.unread}', style: MetroTypography.title.style()),
        ],
      ),
    );
  }
}

Widget _messaging(BuildContext context) {
  final phone = context.findAncestorStateOfType<_PhoneState>()!;
  final inbox = phone._inbox;
  void open(String name) {
    final thread = inbox.read(name);
    phone._readMessages(thread.name);
    Navigator.of(context).push(
      MetroPageRoute<void>(
        builder: (_) => _Chat(inbox: inbox, thread: thread),
      ),
    );
  }

  Future<void> compose() async {
    final name = await Navigator.of(context)
        .push(MetroPageRoute<String>(builder: (_) => _Recipients(inbox)));
    if (context.mounted && name != null) open(name);
  }

  return MetroPage(
    actions: [
      MetroCommand(
        icon: const MetroIcon(MetroIconKind.back),
        label: 'back',
        onPressed: () {
          final nav = Navigator.of(context);
          if (nav.canPop()) {
            nav.pop();
          } else {
            phone._host.currentState!.start();
          }
        },
      ),
      MetroCommand(
        icon: const MetroIcon(MetroIconKind.add),
        label: 'new message',
        onPressed: compose,
      ),
    ],
    body: Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'MESSAGING',
              style: MetroTypography.appName.style(
                MetroTheme.of(context).foreground,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
            child: Text(
              'threads',
              style: MetroTypography.pivot.style(
                MetroTheme.of(context).foreground,
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: inbox,
              builder: (context, _) => ListView(
                children: [
                  for (final t in inbox.threads)
                    MetroThreadRow(
                      key: ValueKey(t.name),
                      accent: MetroTheme.of(context).accentText,
                      name: t.name,
                      unread: t.unread,
                      draft: t.draft.trim().isNotEmpty,
                      time: t.messages.isEmpty
                          ? ''
                          : _stamp(t.messages.last.time),
                      preview: t.draft.trim().isNotEmpty
                          ? t.draft
                          : t.messages.last.text,
                      onPressed: () => open(t.name),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Recipients extends StatefulWidget {
  const _Recipients(this.inbox);
  final _Inbox inbox;
  @override
  State<_Recipients> createState() => _RecipientsState();
}

class _RecipientsState extends State<_Recipients> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final names = {
      for (final row in [..._online, ..._offline]) row.$1,
      for (final t in widget.inbox.threads) t.name,
    }.toList()..sort();
    final query = _query.toLowerCase();
    return ColoredBox(
      color: MetroTheme.of(context).background,
      child: Padding(
        padding: EdgeInsets.only(
          top: 14,
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 10),
              child: Text(
                'new message',
                style: MetroTypography.page.style(
                  MetroTheme.of(context).foreground,
                ),
              ),
            ),
            MetroTextBox(
              placeholder: 'To: name or number',
              onChanged: (text) => setState(() => _query = text.trim()),
            ),
            Expanded(
              child: ListView(
                children: [
                  if (query.isNotEmpty &&
                      !names.any((n) => n.toLowerCase().startsWith(query)))
                    MetroListRow(
                      title: _query,
                      subtitle: 'new conversation',
                      onPressed: () => Navigator.of(context).pop(_query),
                    ),
                  for (final name in names.where(
                    (n) => n.toLowerCase().contains(query),
                  ))
                    MetroListRow(
                      title: name,
                      subtitle: 'mobile',
                      onPressed: () => Navigator.of(context).pop(name),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chat extends StatefulWidget {
  const _Chat({required this.inbox, required this.thread});
  final _Inbox inbox;
  final _Thread thread;
  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  late final _text = TextEditingController(text: widget.thread.draft)
    ..addListener(_edit);
  final _scroll = ScrollController();
  void _edit() {
    if (widget.thread.draft != _text.text) {
      widget.inbox.edit(widget.thread, _text.text);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    setState(() => widget.inbox.send(widget.thread, text));
    _text.clear();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.thread.messages;
    return ColoredBox(
      color: MetroTheme.of(context).background,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: LayoutBuilder(
          builder: (context, box) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (box.maxHeight > 240)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
                  child: Text(
                    'MESSAGING',
                    style: MetroTypography.appName.style(
                      MetroTheme.of(context).foreground,
                    ),
                  ),
                ),
              if (box.maxHeight > 170)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 2, 10, 9),
                  child: Text(
                    widget.thread.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (box.maxHeight > 240
                                ? MetroTypography.hub
                                : MetroTypography.title)
                            .style(MetroTheme.of(context).foreground),
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[messages.length - 1 - index];
                    return MetroMessageBubble(
                      text: message.text,
                      outgoing: message.outgoing,
                      time: _stamp(message.time),
                    );
                  },
                ),
              ),
              MetroMessageComposer(
                controller: _text,
                onSend: _send,
                maxLines: box.maxHeight < 240 ? 1 : 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
