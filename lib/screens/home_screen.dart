import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/item_provider.dart';
import '../models/item_model.dart';
import 'product_detail_screen.dart';
import 'search_filter_screen.dart'; // added
import 'add_item_screen.dart'; // added
import 'profile_screen.dart'; // added

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; 

  // Function to return the correct page based on index
  Widget _getPage(int index, bool isAdmin) {
    switch (index) {
      case 0:
        return iAmDashboard(isAdmin);
      case 1:
        return const SearchFilterScreen();
      case 2:
        // Pass onDone callback: after report is submitted, go back to home tab
        return AddItemScreen(
          onDone: () => setState(() => _currentIndex = 0),
        );
      case 3:
        return const ProfileScreen();
      default:
        return iAmDashboard(isAdmin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemProvider = Provider.of<ItemProvider>(context);
    final user = itemProvider.currentUser;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      appBar: _currentIndex == 0 ? AppBar(
        title: const Text('Smart Lost & Found'),
      ) : null, // AppBar only on dashboard for cleaner look
      
      drawer: Drawer(
        backgroundColor: const Color(0xFF101010),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1A1A1A)),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Color(0xFF39FF14),
                child: Icon(Icons.person, color: Colors.black),
              ),
              accountName: Text(user?.name ?? 'Student'),
              accountEmail: Text(user?.email ?? 'student@uni.edu'),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Color(0xFF39FF14)),
              title: const Text('Home'),
              onTap: () {
                setState(() => _currentIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person, color: Color(0xFF39FF14)),
              title: const Text('My Profile'),
              onTap: () {
                setState(() => _currentIndex = 3);
                Navigator.pop(context);
              },
            ),
            const Divider(color: Colors.white24),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Sign Out'),
              onTap: () {
                itemProvider.logout();
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              },
            ),
          ],
        ),
      ),
      
      // Dynamic Body Content
      body: _getPage(_currentIndex, isAdmin),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: const Color(0xFF1A1A1A),
        selectedItemColor: const Color(0xFF39FF14),
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Report'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // Moved Dashboard UI to a separate method/widget for index 0
  Widget iAmDashboard(bool isAdmin) {
    final itemProvider = Provider.of<ItemProvider>(context);
    final user = itemProvider.currentUser;
    final displayItems = isAdmin ? itemProvider.pendingItems : itemProvider.approvedItems;
    
    int lostCount = displayItems.where((i) => i.category == 'Lost').length;
    int foundCount = displayItems.where((i) => i.category == 'Found').length;
    List<ItemModel> recentItems = displayItems.take(isAdmin ? 10 : 3).toList(); 

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Welcome Back!', style: TextStyle(fontSize: 15, color: Colors.white60)),
          const SizedBox(height: 2),
          Text(
            isAdmin ? 'Administrator 🛡️' : '${user?.name ?? 'Student'} 👋',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF39FF14)),
          ),
          const SizedBox(height: 25),

          // Stats Section
          Row(
            children: [
              _statBox('$lostCount', 'Lost Items', Colors.redAccent),
              const SizedBox(width: 14),
              _statBox('$foundCount', 'Found Items', const Color(0xFF39FF14)),
            ],
          ),
          const SizedBox(height: 25),

          // Action cards
          Row(
            children: [
              Expanded(child: _buildCard(title: 'Report\nLost', icon: Icons.search_off, color1: Colors.redAccent, color2: Colors.deepOrange, indexToGo: 2)),
              const SizedBox(width: 14),
              Expanded(child: _buildCard(title: 'Report\nFound', icon: Icons.check_circle_outline, color1: const Color(0xFF39FF14), color2: Colors.teal, indexToGo: 2)),
            ],
          ),
          const SizedBox(height: 25),

          // Quick Links
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.manage_search),
              label: const Text('Browse All Items'),
              onPressed: () => setState(() => _currentIndex = 1),
            ),
          ),
          const SizedBox(height: 30),

          // Listing Section
          Text(
            isAdmin ? 'Approvals Needed' : 'Recently Found Items',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF39FF14)),
          ),
          const SizedBox(height: 12),
          ...recentItems.map((item) {
            bool isLost = item.category == 'Lost';
            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isLost ? Colors.redAccent.withOpacity(0.15) : const Color(0xFF39FF14).withOpacity(0.15),
                  child: Icon(isLost ? Icons.warning_amber : Icons.check_circle, color: isLost ? Colors.redAccent : const Color(0xFF39FF14)),
                ),
                title: Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                subtitle: Text(item.location, style: const TextStyle(color: Colors.white54)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF39FF14)),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetailScreen(item: item))),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _statBox(String count, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Column(
          children: [
            Text(count, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white54)),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required IconData icon, required Color color1, required Color color2, required int indexToGo}) {
    return InkWell(
      onTap: () => setState(() => _currentIndex = indexToGo),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(colors: [color1, color2], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 38, color: Colors.black87),
            Text(title, style: const TextStyle(color: Colors.black87, fontSize: 17, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}