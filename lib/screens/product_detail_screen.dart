import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/item_provider.dart';
import '../models/item_model.dart';

class ProductDetailScreen extends StatelessWidget {
  final ItemModel item;
  const ProductDetailScreen({super.key, required this.item});

  void _showClaimDialog(BuildContext context) {
    final TextEditingController serialController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Verify Ownership', style: TextStyle(color: Color(0xFF39FF14))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('To prevent fake claims, please enter the Serial Number or a unique detail of this item.', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 15),
            TextField(
              controller: serialController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Serial Number / Detail'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (item.verifyClaim(serialController.text)) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Verification Successful! Contacting owner...'), backgroundColor: Color(0xFF39FF14)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Verification Failed! Incorrect Serial Number.'), backgroundColor: Colors.redAccent),
                );
              }
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print("Item Image URL: ${item.imageUrl}"); // debug print
    final itemProvider = Provider.of<ItemProvider>(context, listen: false);
    final user = itemProvider.currentUser;
    final isAdmin = user?.isAdmin ?? false;
    final isPending = item.status == ItemStatus.pending;
    bool isLost = item.category == 'Lost';

    return Scaffold(
      appBar: AppBar(title: const Text('Item Details')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Updated Image Section to handle local and network images
            Container(
              height: 250,
              width: double.infinity,
              color: const Color(0xFF1E1E1E),
              child: (item.imageUrl.startsWith('http') || item.imageUrl.startsWith('blob:'))
                  ? Image.network(item.imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.image, size: 80, color: Colors.white24))
                  : kIsWeb
                      ? const Icon(Icons.broken_image, size: 80, color: Colors.white24)
                      : Image.file(File(item.imageUrl), fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 80, color: Colors.white24)),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isLost ? Colors.redAccent.withOpacity(0.15) : const Color(0xFF39FF14).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isLost ? Colors.redAccent : const Color(0xFF39FF14)),
                        ),
                        child: Text(
                          item.category,
                          style: TextStyle(
                            color: isLost ? Colors.redAccent : const Color(0xFF39FF14),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(item.date, style: const TextStyle(color: Colors.white54)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(item.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text(item.itemIdentity, style: const TextStyle(fontSize: 18, color: Colors.white54)),
                  const SizedBox(height: 25),
                  
                  Row(
                    children: [
                      _detailChip(Icons.color_lens, "Color: ${item.color}"),
                      if (item.serialNumber != 'N/A' && item.serialNumber.isNotEmpty) ...[
                        const SizedBox(width: 10),
                        _detailChip(Icons.pin, "Serial: ${isAdmin ? item.serialNumber : '****'}"),
                      ],
                    ],
                  ),
                  const SizedBox(height: 25),
                  
                  const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF39FF14))),
                  const SizedBox(height: 8),
                  Text(item.description, style: const TextStyle(fontSize: 15, color: Colors.white70, height: 1.5)),
                  const SizedBox(height: 25),
                  const Text('Location', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF39FF14))),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.redAccent, size: 22),
                      const SizedBox(width: 8),
                      Text(item.location, style: const TextStyle(fontSize: 16, color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 40),

                  if (isAdmin && isPending) ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              itemProvider.rejectItem(item.id);
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent)),
                            child: const Text('Reject'),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              itemProvider.approveItem(item.id);
                              Navigator.pop(context);
                            },
                            child: const Text('Approve'),
                          ),
                        ),
                      ],
                    ),
                  ] else if (!isAdmin) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: Icon(isLost ? Icons.info_outline : Icons.front_hand_outlined, size: 20),
                        label: Text(isLost ? 'I Found This Item' : 'This is Mine (Claim)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        onPressed: () => _showClaimDialog(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: const Color(0xFF242424), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF39FF14)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }
}