import 'package:material_ui/material_ui.dart';

import '../controllers/chat_controller.dart';

class ConnectionStatus extends StatelessWidget {
  const ConnectionStatus({
    super.key,
    required this.status,
    required this.onRetry,
    this.compact = false,
  });

  final BackendStatus status;
  final VoidCallback onRetry;
  final bool compact;

  static const Color _connectedColor = Color(0xFFD18A80);
  static const Color _checkingColor = Color(0xFFD6A66A);
  static const Color _offlineColor = Color(0xFFE0786D);

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;
    final IconData icon;

    switch (status) {
      case BackendStatus.checking:
        color = _checkingColor;
        label = 'Checking backend';
        icon = Icons.sync;
      case BackendStatus.connected:
        color = _connectedColor;
        label = 'Backend connected';
        icon = Icons.check_circle_outline;
      case BackendStatus.offline:
        color = _offlineColor;
        label = 'Backend offline';
        icon = Icons.cloud_off_outlined;
    }

    return Tooltip(
      message: status == BackendStatus.offline
          ? 'Backend offline. Click to retry.'
          : label,
      child: InkWell(
        onTap: status == BackendStatus.offline ? onRetry : null,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              if (!compact) ...[
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
