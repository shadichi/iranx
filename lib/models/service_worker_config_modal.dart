import 'package:flutter/material.dart';

class ServiceWorkerConfigModal extends StatelessWidget {
  const ServiceWorkerConfigModal({
    super.key,
    required this.onReload,
  });

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: .min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const Icon(
            Icons.system_update_rounded,
            size: 56,
            color: Colors.blue,
          ),

          const SizedBox(height: 16),

          const Text(
            'نسخه جدید در دسترس است',
            textAlign: .center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: .bold,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'نسخه جدیدی از برنامه منتشر شده است. '
            'برای دریافت آخرین نسخه، برنامه را Reload کنید.',
            textAlign: .center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: .infinity,
            child: ElevatedButton(
              onPressed: onReload,
              child: const Text('Reload'),
            ),
          ),
        ],
      ),
    );
  }
}