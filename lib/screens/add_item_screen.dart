import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/item_provider.dart';
import '../models/item_model.dart';

class AddItemScreen extends StatefulWidget {
  final ItemModel? existingItem;
  // Called after a successful add/edit when embedded as a tab (not pushed as route)
  final VoidCallback? onDone;

  const AddItemScreen({super.key, this.existingItem, this.onDone});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _identityController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _locController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  String _category = 'Found';
  DateTime _selectedDate = DateTime.now();
  XFile? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingItem != null) {
      final item = widget.existingItem!;
      _nameController.text = item.name;
      _identityController.text = item.itemIdentity;
      _serialController.text = item.serialNumber == 'N/A' ? '' : item.serialNumber;
      _colorController.text = item.color == 'Unknown' ? '' : item.color;
      _descController.text = item.description;
      _locController.text = item.location;
      _category = item.category;
      try {
        _selectedDate = DateTime.parse(item.date);
      } catch (e) {
        _selectedDate = DateTime.now();
      }
      if (!item.imageUrl.startsWith('http')) {
        _image = XFile(item.imageUrl);
      }
    }
    _dateController.text = _selectedDate.toString().split(' ')[0];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _identityController.dispose();
    _serialController.dispose();
    _colorController.dispose();
    _descController.dispose();
    _locController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? selected = await _picker.pickImage(source: ImageSource.gallery);
      if (selected != null) {
        setState(() {
          _image = selected;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open gallery: $e')),
        );
      }
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2027),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF39FF14),
              onPrimary: Colors.black,
              surface: Color(0xFF1E1E1E),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _selectedDate.toString().split(' ')[0];
      });
    }
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty || _identityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Item Name and Identity')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final provider = Provider.of<ItemProvider>(context, listen: false);

    if (widget.existingItem != null) {
      // Edit mode — update existing item
      final updatedData = {
        'name': _nameController.text.trim(),
        'itemIdentity': _identityController.text.trim(),
        'description': _descController.text.trim(),
        'location': _locController.text.trim(),
        'serialNumber': _serialController.text.trim().isEmpty ? 'N/A' : _serialController.text.trim(),
        'color': _colorController.text.trim().isEmpty ? 'Unknown' : _colorController.text.trim(),
        'imageUrl': _image != null ? _image!.path : widget.existingItem!.imageUrl,
      };

      final success = await provider.updateItem(widget.existingItem!.id, updatedData);
      setState(() => _isLoading = false);

      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item updated successfully!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update item. Check server connection.')),
        );
      }
    } else {
      // Add new item
      final newItem = ItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        itemIdentity: _identityController.text.trim(),
        description: _descController.text.trim(),
        location: _locController.text.trim(),
        date: _dateController.text,
        category: _category,
        imageUrl: _image != null ? _image!.path : 'https://via.placeholder.com/150',
        serialNumber: _serialController.text.trim().isEmpty ? 'N/A' : _serialController.text.trim(),
        color: _colorController.text.trim().isEmpty ? 'Unknown' : _colorController.text.trim(),
        status: ItemStatus.pending,
        ownerId: provider.currentUser?.id ?? 'guest',
      );

      final success = await provider.addItem(newItem);
      setState(() => _isLoading = false);

      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reported! Waiting for Admin Approval.')),
        );
        // If embedded as a tab, use the onDone callback to go back to home tab.
        // If pushed as a route, pop normally.
        if (widget.onDone != null) {
          widget.onDone!();
        } else if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit report. Check server connection.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingItem != null ? 'Edit Item' : 'Report Item'),
        automaticallyImplyLeading: widget.existingItem != null,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF39FF14)),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Image Picker Section
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFF39FF14).withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: _image != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: (_image!.path.startsWith('http') || _image!.path.startsWith('blob:'))
                                  ? Image.network(_image!.path, fit: BoxFit.cover)
                                  : kIsWeb
                                      ? Image.network(_image!.path, fit: BoxFit.cover)
                                      : Image.file(File(_image!.path), fit: BoxFit.cover),
                            )
                          : (widget.existingItem != null && widget.existingItem!.imageUrl.isNotEmpty)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: (widget.existingItem!.imageUrl.startsWith('http') || widget.existingItem!.imageUrl.startsWith('blob:'))
                                      ? Image.network(widget.existingItem!.imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 50, color: Colors.white24))
                                      : kIsWeb
                                          ? const Icon(Icons.image, size: 50, color: Colors.white24)
                                          : Image.file(File(widget.existingItem!.imageUrl), fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 50, color: Colors.white24)),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 50,
                                      color: const Color(0xFF39FF14).withOpacity(0.5),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Tap to Upload Photo (Optional)',
                                      style: TextStyle(color: Colors.white54),
                                    ),
                                  ],
                                ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // FIX: Changed initialValue to value — was causing crash
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    dropdownColor: const Color(0xFF242424),
                    items: const [
                      DropdownMenuItem(value: 'Lost', child: Text('Lost')),
                      DropdownMenuItem(value: 'Found', child: Text('Found')),
                    ],
                    onChanged: (val) => setState(() => _category = val!),
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'General Name (e.g. Wallet)',
                      prefixIcon: Icon(Icons.label),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _identityController,
                    decoration: const InputDecoration(
                      labelText: 'Specific Identity (e.g. Black Leather)',
                      prefixIcon: Icon(Icons.phone_android),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _dateController,
                    readOnly: true,
                    onTap: () => _pickDate(context),
                    decoration: const InputDecoration(
                      labelText: 'Date',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _colorController,
                          decoration: const InputDecoration(
                            labelText: 'Color',
                            prefixIcon: Icon(Icons.color_lens),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _serialController,
                          decoration: const InputDecoration(
                            labelText: 'Serial (Optional)',
                            prefixIcon: Icon(Icons.pin),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      prefixIcon: Icon(Icons.description),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _locController,
                    decoration: const InputDecoration(
                      labelText: 'Location (e.g. Library, Block-A)',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),
                  const SizedBox(height: 35),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: Text(
                        widget.existingItem != null ? 'Update Item' : 'Submit Report',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
