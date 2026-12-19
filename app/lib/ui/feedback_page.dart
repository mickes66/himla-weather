import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/feedback.dart';
import 'look.dart';
import '../data/language.dart';
import 'insets.dart';

/// Sidan Feedback (menyn): en tom ruta att skriva i och Sänd, sedan ett tack.
class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key, required this.sky});

  /// Himlens palett just nu; sidan följer inställningen Tema.
  final Palette sky;

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _text = TextEditingController();
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final ok = await sendFeedback(_text.text.trim());
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = ok;
    });
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr.feedbackFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.sky.forAppearance(AppSettings.current.appearance);
    final background = p.dark
        ? const Color(0xFF12172C)
        : const Color(0xFFF2F5FA);
    final accent = p.dark ? const Color(0xFFFFC46B) : const Color(0xFF3D6A96);
    TextStyle style(double size, FontWeight w, {bool soft = false}) =>
        TextStyle(
          fontFamily: 'Nunito',
          fontSize: size,
          fontWeight: w,
          color: soft ? p.inkSoft : p.ink,
          height: 1.4,
        );
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        title: Text(tr.menuFeedback, style: style(20, FontWeight.w800)),
      ),
      body: _sent
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_rounded, color: accent, size: 56),
                    const SizedBox(height: 16),
                    Text(
                      tr.feedbackThanks,
                      style: style(22, FontWeight.w800),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, bottomRoom(context)),
              children: [
                TextField(
                  controller: _text,
                  autofocus: true,
                  minLines: 8,
                  maxLines: 16,
                  maxLength: 3000,
                  textCapitalization: TextCapitalization.sentences,
                  style: style(16, FontWeight.w600),
                  cursorColor: accent,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: p.dark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    counterStyle: style(12, FontWeight.w600, soft: true),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr.feedbackPrivacy,
                  style: style(13, FontWeight.w600, soft: true),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: p.dark
                          ? const Color(0xFF12172C)
                          : Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                    ),
                    onPressed: _sending || _text.text.trim().isEmpty
                        ? null
                        : _send,
                    icon: _sending
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(
                      tr.feedbackSend,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
