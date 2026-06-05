import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/item_provider.dart';
import '../models/item_model.dart';
import 'product_detail_screen.dart';

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key});

  @override
  _ProductListingScreenState createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  @override
  Widget build(BuildContext context) {
    final itemProvider = Provider.of<ItemProvider>(context);
    final approvedItems = itemProvider.approvedItems;

    List<ItemModel> lostItems = approvedItems.where((i) => i.category == 'Lost').toList();
    List<ItemModel> foundItems = approvedItems.where((i) => i.category == 'Found').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('All Items'),
          bottom: const TabBar(
            indicatorColor: Color(0xFF39FF14),
            labelColor: Color(0xFF39FF14),
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: 'Lost Items'),
              Tab(text: 'Found Items'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(lostItems),
            _buildList(foundItems),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<ItemModel> items) {
    if (items.isEmpty) {
      return const Center(child: Text('No items reported yet.', style: TextStyle(color: Colors.white54)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        bool isLost = item.category == 'Lost';
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.symmetric(vertical: 7),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.inventory_2, color: isLost ? Colors.redAccent : const Color(0xFF39FF14)),
            ),
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: isLost ? Colors.redAccent : const Color(0xFF39FF14)),
                  const SizedBox(width: 4),
                  Text(item.location, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(width: 8),
                  Text('• ${item.date}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF39FF14)),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ProductDetailScreen(item: item)),
            ),
          ),
        );
      },
    );
  }
}