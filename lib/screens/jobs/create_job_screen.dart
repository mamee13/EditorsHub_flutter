import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../providers/job_provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/routes.dart';

class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();
  final _categoryController = TextEditingController();

  DateTime? _selectedDeadline;
  String _selectedDeliverySpeed = 'standard';
  List<File> _selectedFiles = [];
  bool _isLoading = false;

  final List<String> _deliverySpeeds = ['standard', 'express', 'rush'];
  final List<String> _categories = [
    'Video Editing',
    'Photo Editing',
    'Document Editing',
    'Audio Editing',
    'Web Content',
    'Social Media',
    'Other'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();

    if (pickedFiles.isNotEmpty) {
      setState(() {
        _selectedFiles.addAll(pickedFiles.map((file) => File(file.path)));
      });
    }
  }

  Future<void> _selectDeadline() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDeadline = pickedDate;
      });
    }
  }

  Future<void> _createJob() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a deadline')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final jobProvider = Provider.of<JobProvider>(context, listen: false);

      print("🔑 Token before createJob: ${authProvider.token != null ? 'present' : 'null'}");
      print("👤 User role: ${authProvider.user?.role}");

      // For now, we'll create the job without file uploads
      // File upload implementation would require backend integration
      await jobProvider.createJob({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'budget': double.parse(_budgetController.text),
        'deadline': _selectedDeadline!.toIso8601String(),
        'deliverySpeed': _selectedDeliverySpeed,
        'category': _categoryController.text,
        'initialFiles': [], // Empty for now, would be populated with uploaded file URLs
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacementNamed(context, Routes.dashboard);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    // Only allow clients to create jobs
    if (user?.role != 'client') {
      return Scaffold(
        appBar: AppBar(title: const Text('Create Job')),
        body: const Center(
          child: Text('Only clients can create jobs'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Job'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _createJob,
            child: Text(
              'POST',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Job Title
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Job Title',
                        hintText: 'e.g., Edit wedding video',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a job title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Category
                    DropdownButtonFormField<String>(
                      value: _categoryController.text.isEmpty ? null : _categoryController.text,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: _categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _categoryController.text = value!;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a category';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Job Description',
                        hintText: 'Describe what you need edited...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 5,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a job description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Budget and Delivery Speed
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _budgetController,
                            decoration: const InputDecoration(
                              labelText: 'Budget (\$)',
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a budget';
                              }
                              final budget = double.tryParse(value);
                              if (budget == null || budget <= 0) {
                                return 'Please enter a valid budget';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedDeliverySpeed,
                            decoration: const InputDecoration(
                              labelText: 'Delivery Speed',
                              prefixIcon: Icon(Icons.schedule),
                            ),
                            items: _deliverySpeeds.map((speed) {
                              return DropdownMenuItem(
                                value: speed,
                                child: Text(speed.toUpperCase()),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedDeliverySpeed = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Deadline
                    InkWell(
                      onTap: _selectDeadline,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Deadline',
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _selectedDeadline != null
                              ? '${_selectedDeadline!.month}/${_selectedDeadline!.day}/${_selectedDeadline!.year}'
                              : 'Select deadline',
                          style: TextStyle(
                            color: _selectedDeadline != null
                                ? Theme.of(context).textTheme.bodyLarge?.color
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // File Upload Section
                    Text(
                      'Files to Edit',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            if (_selectedFiles.isEmpty)
                              const Text(
                                'No files selected',
                                style: TextStyle(color: Colors.grey),
                              )
                            else
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _selectedFiles.map((file) {
                                  return Chip(
                                    label: Text(file.path.split('/').last),
                                    onDeleted: () {
                                      setState(() {
                                        _selectedFiles.remove(file);
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _pickFiles,
                              icon: const Icon(Icons.add_photo_alternate),
                              label: const Text('Add Files'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey[100],
                                foregroundColor: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Create Job Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _createJob,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Create Job'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}