import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Replaces Flutter's red error box when a widget fails to build.
/// Release builds show a friendly message; debug builds add the details.
class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({super.key, required this.errorDetails});

  final FlutterErrorDetails errorDetails;

  @override
  Widget build(BuildContext context) {
    // May render outside MaterialApp, so it must not depend on Theme.
    return Material(
      color: const Color(0xFFFFF4F4),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.broken_image_outlined,
                color: Color(0xFFC62828),
                size: 40,
              ),
              const SizedBox(height: 8),
              const Text(
                'This part of the screen could not be displayed.',
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: Color(0xFF5F2120),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 8),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      errorDetails.exceptionAsString(),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Color(0xFF5F2120),
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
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
