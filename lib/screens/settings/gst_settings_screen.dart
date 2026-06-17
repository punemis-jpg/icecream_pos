import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pos_provider.dart';

class GstSettingsScreen extends StatelessWidget {
  const GstSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pos = Provider.of<PosProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('GST Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(
                  Icons.percent,
                  size: 60,
                ),

                const SizedBox(height: 20),

                Text(
                  'Current GST: ${pos.gstPercent.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                DropdownButton<double>(
                  value: pos.gstPercent,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('0%')),
                    DropdownMenuItem(value: 5, child: Text('5%')),
                    DropdownMenuItem(value: 12, child: Text('12%')),
                    DropdownMenuItem(value: 18, child: Text('18%')),
                    DropdownMenuItem(value: 28, child: Text('28%')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      pos.setGstPercent(value);
                    }
                  },
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'GST changed to ${pos.gstPercent.toStringAsFixed(0)}%',
                        ),
                      ),
                    );
                  },
                  child: const Text('Save GST'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}