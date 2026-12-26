import 'package:flutter/material.dart';
import 'package:isked/screens/import/scan_screen.dart';

/// Scan tab uses the same direct source picker as standalone scan entry points.
class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key});
  @override
  Widget build(BuildContext context) => const ScanScreen(embedded: true);
}
