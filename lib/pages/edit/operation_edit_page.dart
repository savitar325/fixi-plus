import 'dart:io';
import 'package:fixi/models/operation.dart';
import 'package:fixi/providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../home/operations_page.dart';
import '../../utils/image_picker_utils.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class OperationEditPage extends StatefulWidget {
  final Operation operation;
  final String vehicleId;

  const OperationEditPage({
    super.key,
    required this.operation,
    required this.vehicleId,
  });

  @override
  State<OperationEditPage> createState() => _OperationEditPageState();
}

class _OperationEditPageState extends State<OperationEditPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _dateController;
  late TextEditingController _mileageController;
  late TextEditingController _garageController;
  late TextEditingController _descriptionController;
  late TextEditingController _costController;

  String? _selectedCategory;
  DateTime? _selectedDate;
  File? _imageFile;
  String? _initialImageUrl;
  bool _isLoading = false;

  final List<String> _categories = [
    'Mécanique',
    'Lavage',
    'Carrosserie',
    'Pneumatique',
    'Autre'
  ];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('fr_FR', null);

    _selectedCategory = widget.operation.category;
    _nameController = TextEditingController(text: widget.operation.name ?? "");
    _selectedDate = widget.operation.date;
    _dateController = TextEditingController(
        text: _selectedDate != null ? _formatDate(_selectedDate!) : '');
    _mileageController =
        TextEditingController(text: widget.operation.mileage?.toString() ?? '');
    _garageController =
        TextEditingController(text: widget.operation.garage ?? "");
    _descriptionController =
        TextEditingController(text: widget.operation.description ?? "");
    _costController =
        TextEditingController(text: widget.operation.cost?.toString() ?? '');
    _initialImageUrl = widget.operation.imageUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _mileageController.dispose();
    _garageController.dispose();
    _descriptionController.dispose();
    _costController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }

  Future<void> _pickImage(ImageSource source) async {
    final File? imageFile = await ImagePickerUtils.pickImage(context);
    if (imageFile != null) {
      setState(() {
        _imageFile = imageFile;
        _initialImageUrl = null;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimaryColor,
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        String? finalImageUrl = _imageFile?.path ?? _initialImageUrl;

        final updatedOperation = Operation(
          id: widget.operation.id,
          vehicleId: widget.vehicleId,
          category: _selectedCategory!,
          name: _nameController.text.trim().isNotEmpty
              ? _nameController.text.trim()
              : null,
          date: _selectedDate!,
          mileage: int.tryParse(_mileageController.text.trim()),
          garage: _garageController.text.trim().isNotEmpty
              ? _garageController.text.trim()
              : null,
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          cost: double.tryParse(_costController.text.trim()),
          imageUrl: finalImageUrl,
        );

        Provider.of<AppState>(context, listen: false)
            .updateOperation(updatedOperation);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opération mise à jour avec succès!'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );

          // Navigate directly to the operations page
          await Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const OperationsPage(),
            ),
            (route) => false,
          );
        }
      } catch (e) {
        print("Error updating operation: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Erreur lors de la mise à jour: $e"),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez corriger les erreurs dans le formulaire.'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildImagePreview() {
    Widget imageWidget;
    BoxFit fit = BoxFit.cover;

    if (_imageFile != null) {
      imageWidget = Image.file(_imageFile!, fit: fit);
    } else if (_initialImageUrl != null && _initialImageUrl!.isNotEmpty) {
      if (_initialImageUrl!.startsWith('http')) {
        imageWidget = Image.network(
          _initialImageUrl!,
          fit: fit,
          errorBuilder: (context, error, stackTrace) =>
              _buildImageErrorWidget(),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(child: CircularProgressIndicator());
          },
        );
      } else {
        final localFile = File(_initialImageUrl!);
        if (localFile.existsSync()) {
          imageWidget = Image.file(
            localFile,
            fit: fit,
            errorBuilder: (context, error, stackTrace) =>
                _buildImageErrorWidget(),
          );
        } else {
          imageWidget = _buildImagePlaceholder();
        }
      }
    } else {
      imageWidget = _buildImagePlaceholder();
    }

    // Wrap the Container in a Stack to overlay the delete button
    return Stack(
      alignment: Alignment.topRight, // Align stack children to top right
      children: [
        // Main image container
        InkWell(
          onTap: () => _pickImage(ImageSource.gallery),
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade100,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imageWidget,
            ),
          ),
        ),
        // Overlay delete button (if image exists)
        if (_imageFile != null ||
            (_initialImageUrl != null && _initialImageUrl!.isNotEmpty))
          Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.white, size: 20),
              onPressed: () {
                setState(() {
                  _imageFile = null;
                  _initialImageUrl = null;
                });
              },
              tooltip: 'Supprimer l\'image',
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(6),
            ),
          ),
      ],
    );
  }

  Widget _buildImagePlaceholder() {
    return Center(
      child: Icon(
        Icons.image_search,
        color: Colors.grey.shade400,
        size: 60,
      ),
    );
  }

  Widget _buildImageErrorWidget() {
    return Center(
      child: Icon(
        Icons.broken_image_outlined,
        color: Colors.grey.shade400,
        size: 60,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label,
      {String? hint, IconData? prefixIcon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(prefixIcon, color: AppTheme.primaryColor),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isSmallScreen ? 16.0 : 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header without back button
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                child: const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Modifier l\'opération',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Form
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Image justificative (Facture, etc.)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildImagePreview(),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      items: _categories.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedCategory = newValue;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Catégorie *',
                        hintText: 'Sélectionnez une catégorie',
                        prefixIcon: const Icon(Icons.category_outlined,
                            color: AppTheme.primaryColor),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Catégorie requise'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      decoration: _buildInputDecoration('Nom de l\'opération',
                          hint: 'Ex: Vidange moteur, Remplacement pneus AV',
                          prefixIcon: Icons.label_outline),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: () => _selectDate(context),
                      decoration: _buildInputDecoration('Date *',
                          hint: _formatDate(_selectedDate ?? DateTime.now()),
                          prefixIcon: Icons.calendar_today_outlined),
                      validator: (value) =>
                          _selectedDate == null ? 'Date requise' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _mileageController,
                      decoration: _buildInputDecoration('Kilométrage',
                          hint:
                              'Kilométrage au moment de l\'opération (Ex: 120500)',
                          prefixIcon: Icons.speed_outlined),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value != null && value.trim().isNotEmpty) {
                          final number = int.tryParse(value.trim());
                          if (number == null || number < 0) {
                            return 'Nombre positif requis';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _garageController,
                      decoration: _buildInputDecoration('Garage',
                          hint: 'Nom du garage ou fournisseur',
                          prefixIcon: Icons.store_outlined),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _costController,
                      decoration: _buildInputDecoration('Coût (DH)',
                          hint: 'Coût total de l\'opération (Ex: 350.50)',
                          prefixIcon: Icons.payments_outlined),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value != null && value.trim().isNotEmpty) {
                          final number = double.tryParse(value.trim());
                          if (number == null || number < 0) {
                            return 'Montant positif requis';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: _buildInputDecoration('Description / Notes',
                          hint: 'Ajouter des détails ou notes ici...',
                          prefixIcon: Icons.description_outlined),
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 32),
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton.icon(
                            onPressed: _submitForm,
                            icon: const Icon(Icons.save_alt_outlined),
                            label: const Text('AJOUTER'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              textStyle: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 2,
                            ),
                          ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
