import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/item_provider.dart';
import 'product_detail_screen.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  _SearchFilterScreenState createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allItems = Provider.of<ItemProvider>(context).approvedItems;
    final query = _searchController.text.toLowerCase();
    final filteredItems = query.isEmpty
        ? allItems
        : allItems.where((item) =>
            item.name.toLowerCase().contains(query) ||
            item.location.toLowerCase().contains(query)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search & Filter')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (val) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Search by name or location...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: filteredItems.length,
                itemBuilder: (context, index) {
                  final item = filteredItems[index];
                  bool isLost = item.category == 'Lost';
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    margin: const EdgeInsets.symmetric(vertical: 7),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: CircleAvatar(
                        backgroundColor: isLost ? Colors.redAccent.withOpacity(0.15) : const Color(0xFF39FF14).withOpacity(0.15),
                        child: Icon(
                          isLost ? Icons.warning_amber : Icons.check_circle,
                          color: isLost ? Colors.redAccent : const Color(0xFF39FF14),
                        ),
                      ),
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      subtitle: Text('${item.category} • ${item.location}', style: const TextStyle(color: Colors.white70)),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF39FF14)),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ProductDetailScreen(item: item)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}