import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/item_model.dart';
import '../models/user_model.dart';

class ItemProvider with ChangeNotifier {
  final List<ItemModel> _items = [];
  UserModel? _currentUser;

  ItemProvider() {
    fetchItems();
  }

  List<ItemModel> get items => _items;
  UserModel? get currentUser => _currentUser;

  // Filtered lists
  List<ItemModel> get approvedItems => _items.where((item) => item.status == ItemStatus.approved).toList();
  List<ItemModel> get pendingItems => _items.where((item) => item.status == ItemStatus.pending).toList();
  List<ItemModel> get myRequests => _items.where((item) => item.ownerId == _currentUser?.id).toList();

  // Dynamic Base URL detection for Android Emulator vs. other platforms
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://localhost:5000/api';
  }

  // Parse server status string to enum
  ItemStatus _parseStatus(String? status) {
    if (status == 'approved') return ItemStatus.approved;
    if (status == 'rejected') return ItemStatus.rejected;
    return ItemStatus.pending;
  }

  // Convert status enum to server string
  String _statusToString(ItemStatus status) {
    switch (status) {
      case ItemStatus.approved:
        return 'approved';
      case ItemStatus.rejected:
        return 'rejected';
      case ItemStatus.pending:
        return 'pending';
    }
  }

  // Fetch all items from the database
  Future<void> fetchItems() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/items'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _items.clear();
        for (var itemJson in data) {
          _items.add(ItemModel(
            id: itemJson['id'].toString(),
            name: itemJson['name'],
            itemIdentity: itemJson['itemIdentity'],
            description: itemJson['description'] ?? '',
            location: itemJson['location'] ?? '',
            date: itemJson['date'] ?? '',
            category: itemJson['category'],
            imageUrl: itemJson['imageUrl'] ?? 'https://via.placeholder.com/150',
            serialNumber: itemJson['serialNumber'] ?? 'N/A',
            color: itemJson['color'] ?? 'Unknown',
            status: _parseStatus(itemJson['status']),
            ownerId: itemJson['ownerId'].toString(),
          ));
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching items: $e");
    }
  }

  // Authenticate user via REST API
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userData = data['user'];
        _currentUser = UserModel(
          id: userData['id'].toString(),
          name: userData['name'],
          email: userData['email'],
          regId: userData['regId'] ?? 'REG-USER',
          isAdmin: userData['isAdmin'] == true,
        );
        notifyListeners();
        
        // Fetch fresh list from server
        await fetchItems();
        return true;
      }
    } catch (e) {
      debugPrint("Login error: $e");
    }
    return false;
  }

  // Register user via REST API
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
    required String regId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/signup'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'regId': regId,
          'isAdmin': false,
        }),
      );

      if (response.statusCode == 201) {
        // Automatically login the user after successful signup
        return await login(email, password);
      }
    } catch (e) {
      debugPrint("Signup error: $e");
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // Create reported item in database — returns true on success, false on failure
  Future<bool> addItem(ItemModel item) async {
    try {
      // Optimistic update — add to list immediately so UI feels fast
      _items.insert(0, item);
      notifyListeners();

      final response = await http.post(
        Uri.parse('$baseUrl/items'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id': item.id,
          'name': item.name,
          'itemIdentity': item.itemIdentity,
          'description': item.description,
          'location': item.location,
          'date': item.date,
          'category': item.category,
          'imageUrl': item.imageUrl,
          'serialNumber': item.serialNumber,
          'color': item.color,
          'status': _statusToString(item.status),
          'ownerId': item.ownerId,
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        // Revert optimistic update on server failure
        _items.removeWhere((i) => i.id == item.id);
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint("Add item error: $e");
      _items.removeWhere((i) => i.id == item.id);
      notifyListeners();
      return false;
    }
  }

  // Approve item status
  Future<void> approveItem(String id) async {
    try {
      final index = _items.indexWhere((item) => item.id == id);
      if (index != -1) {
        final original = _items[index];
        _items[index] = original.copyWith(status: ItemStatus.approved);
        notifyListeners();

        final response = await http.put(
          Uri.parse('$baseUrl/items/$id'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'status': 'approved'}),
        );

        if (response.statusCode != 200) {
          _items[index] = original;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("Approve item error: $e");
    }
  }

  // Reject and delete item
  Future<void> rejectItem(String id) async {
    try {
      final index = _items.indexWhere((item) => item.id == id);
      if (index != -1) {
        final original = _items[index];
        _items.removeAt(index);
        notifyListeners();

        final response = await http.delete(Uri.parse('$baseUrl/items/$id'));

        if (response.statusCode != 200) {
          _items.insert(index, original);
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("Reject item error: $e");
    }
  }

  // Update item details
  Future<bool> updateItem(String id, Map<String, dynamic> updatedData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/items/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updatedData),
      );

      if (response.statusCode == 200) {
        final index = _items.indexWhere((item) => item.id == id);
        if (index != -1) {
          final original = _items[index];
          _items[index] = ItemModel(
            id: original.id,
            name: updatedData['name'] ?? original.name,
            itemIdentity: updatedData['itemIdentity'] ?? original.itemIdentity,
            description: updatedData['description'] ?? original.description,
            location: updatedData['location'] ?? original.location,
            date: original.date,
            category: original.category,
            imageUrl: updatedData['imageUrl'] ?? original.imageUrl,
            serialNumber: updatedData['serialNumber'] ?? original.serialNumber,
            color: updatedData['color'] ?? original.color,
            status: original.status,
            ownerId: original.ownerId,
          );
          notifyListeners();
        }
        return true;
      }
    } catch (e) {
      debugPrint("Update item error: $e");
    }
    return false;
  }

  // Delete item by owner
  Future<bool> deleteItem(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/items/$id'));
      if (response.statusCode == 200) {
        _items.removeWhere((item) => item.id == id);
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Delete item error: $e");
    }
    return false;
  }

  // Update User Profile
  Future<bool> updateProfile(String id, String name, String regId, String password) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'regId': regId,
          'password': password,
        }),
      );

      if (response.statusCode == 200 && _currentUser != null) {
        _currentUser = UserModel(
          id: _currentUser!.id,
          name: name,
          email: _currentUser!.email,
          regId: regId,
          isAdmin: _currentUser!.isAdmin,
        );
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Update profile error: $e");
    }
    return false;
  }

  // Delete User Profile
  Future<bool> deleteProfile(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/users/$id'));
      if (response.statusCode == 200) {
        _currentUser = null;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Delete profile error: $e");
    }
    return false;
  }
}
