import 'package:material_ui/material_ui.dart';

class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.isSending,
    required this.onSend,
  });

  final bool isSending;
  final ValueChanged<String> onSend;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  static const Color _surface = Color(0xFF24191E);
  static const Color _inputSurface = Color(0xFF2D2026);
  static const Color _primaryRed = Color(0xFFC94F46);
  static const Color _highlightRed = Color(0xFFE0786D);
  static const Color _primaryText = Color(0xFFF1E9E6);
  static const Color _secondaryText = Color(0xFFBDAEAD);
  static const Color _border = Color(0xFF493139);

  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    setState(() {});
  }

  void _submit() {
    if (widget.isSending) return;

    final message = _textController.text.trim();
    if (message.isEmpty) return;

    widget.onSend(message);
    _textController.clear();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _inputSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _focusNode.hasFocus ? _primaryRed : _border,
                  width: _focusNode.hasFocus ? 1.2 : 1,
                ),
              ),
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                minLines: 1,
                maxLines: 5,
                enabled: !widget.isSending,
                cursorColor: _highlightRed,
                style: const TextStyle(
                  color: _primaryText,
                  fontSize: 14,
                  height: 1.45,
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  hintText: 'Message Nez...',
                  hintStyle: TextStyle(color: _secondaryText, fontSize: 13),
                  filled: false,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            tooltip: 'Send message',
            onPressed: widget.isSending ? null : _submit,
            style: IconButton.styleFrom(
              backgroundColor: _primaryRed,
              foregroundColor: Colors.white,
              disabledBackgroundColor: _inputSurface,
              disabledForegroundColor: _secondaryText,
              hoverColor: _highlightRed.withValues(alpha: 0.2),
              highlightColor: _highlightRed.withValues(alpha: 0.28),
              splashFactory: InkRipple.splashFactory,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              minimumSize: const Size(44, 44),
              maximumSize: const Size(44, 44),
            ),
            icon: widget.isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _highlightRed,
                    ),
                  )
                : const Icon(Icons.arrow_upward_rounded, size: 21),
          ),
        ],
      ),
    );
  }
}
