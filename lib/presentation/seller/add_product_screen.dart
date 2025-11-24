import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/di/injection_container.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/entities/product_entity.dart';

class AddProductScreen extends StatefulWidget {
  final VoidCallback onProductAdded;

  const AddProductScreen({super.key, required this.onProductAdded});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _synopsisController = TextEditingController();
  final _originController = TextEditingController();
  final _priceController = TextEditingController();
  
  String _selectedCategory = AppConstants.categoryIllustrated;
  File? _coverImage;
  File? _bookFile;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _synopsisController.dispose();
    _originController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null) {
      setState(() {
        _coverImage = File(result.files.single.path!);
      });
    }
  }

  Future<void> _pickBookFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'epub'],
    );

    if (result != null) {
      setState(() {
        _bookFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_coverImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a cover image')),
      );
      return;
    }

    if (_bookFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a book file')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw Exception('User not authenticated');

      final userResult = await sl<UserRepository>().getUserById(uid);
      final user = userResult.fold(
        (failure) => throw Exception(failure.message),
        (user) => user,
      );

      final product = ProductEntity(
        id: '',
        title: _titleController.text.trim(),
        synopsis: _synopsisController.text.trim(),
        category: _selectedCategory,
        origin: _originController.text.trim(),
        price: double.parse(_priceController.text),
        coverImage: '',
        fileUrl: '',
        sellerId: uid,
        sellerName: user.name,
        rating: 0,
        totalRatings: 0,
        status: AppConstants.productStatusPending,
        createdAt: DateTime.now(),
      );

      final result = await sl<ProductRepository>().createProduct(
        product,
        _coverImage!,
        _bookFile!,
      );

      if (mounted) {
        result.fold(
          (failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message)),
            );
          },
          (productId) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Product submitted for review successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            _clearForm();
            widget.onProductAdded();
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _clearForm() {
    _titleController.clear();
    _synopsisController.clear();
    _originController.clear();
    _priceController.clear();
    setState(() {
      _coverImage = null;
      _bookFile = null;
      _selectedCategory = AppConstants.categoryIllustrated;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Book Title',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) => Validators.validateRequired(value, 'Title'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _synopsisController,
              decoration: const InputDecoration(
                labelText: 'Synopsis',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 4,
              validator: (value) => Validators.validateRequired(value, 'Synopsis'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category),
              ),
              items: const [
                DropdownMenuItem(
                  value: AppConstants.categoryIllustrated,
                  child: Text('Illustrated'),
                ),
                DropdownMenuItem(
                  value: AppConstants.categoryTextOnly,
                  child: Text('Text Only'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _originController,
              decoration: const InputDecoration(
                labelText: 'Origin/Region',
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: (value) => Validators.validateRequired(value, 'Origin'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Price (Rp)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
              validator: Validators.validatePrice,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _pickCoverImage,
              icon: const Icon(Icons.image),
              label: Text(_coverImage == null
                  ? 'Select Cover Image'
                  : 'Cover Image Selected'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickBookFile,
              icon: const Icon(Icons.file_present),
              label: Text(_bookFile == null
                  ? 'Select Book File (PDF/EPUB)'
                  : 'Book File Selected'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitProduct,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit for Review'),
            ),
          ],
        ),
      ),
    );
  }
}
