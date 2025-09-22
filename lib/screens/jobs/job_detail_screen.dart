import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../models/job.dart';
import '../../services/api_service.dart';

class JobDetailScreen extends StatefulWidget {
  const JobDetailScreen({super.key});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  Job? _job;
  bool _isApplying = false;
  List<JobApplication> _applications = [];
  bool _isLoadingApplications = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final job = ModalRoute.of(context)?.settings.arguments as Job?;
    if (job != null && _job == null) {
      setState(() {
        _job = job;
      });
      _loadApplicationsIfNeeded();
    }
  }

  Future<void> _loadApplicationsIfNeeded() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (user?.role == 'client' && _job != null && user!.id == _job!.clientId) {
      await _loadApplications();
    }
  }

  Future<void> _loadApplications() async {
    if (_job == null) return;

    setState(() => _isLoadingApplications = true);

    try {
      final apiService = ApiService();
      final applicationsData = await apiService.getJobApplications(_job!.id);
      setState(() {
        _applications = applicationsData.map((app) => JobApplication.fromJson(app)).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading applications: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingApplications = false);
      }
    }
  }

  Future<void> _applyForJob() async {
    if (_job == null) return;

    setState(() => _isApplying = true);

    try {
      final jobProvider = Provider.of<JobProvider>(context, listen: false);
      await jobProvider.applyForJob(_job!.id, "I'm interested in this job");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Application submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isApplying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (_job == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Job Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isClient = user?.role == 'client';
    final isEditor = user?.role == 'editor';
    final isJobOwner = isClient && _job!.clientId == user!.id;
    final canApply = isEditor && _job!.status == 'open';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
        actions: [
          if (isJobOwner) ...[
            PopupMenuButton<String>(
              onSelected: (value) {
                // Handle job actions
                switch (value) {
                  case 'edit':
                    // Navigate to edit screen
                    break;
                  case 'cancel':
                    // Show cancel confirmation
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit Job'),
                ),
                const PopupMenuItem(
                  value: 'cancel',
                  child: Text('Cancel Job'),
                ),
              ],
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Job Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    _job!.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildStatusBadge(_job!.status),
              ],
            ),
            const SizedBox(height: 8),

            // Category and Budget
            Row(
              children: [
                Chip(
                  label: Text(_job!.category),
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                ),
                const SizedBox(width: 12),
                Text(
                  '\$${_job!.budget}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              'Description',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _job!.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),

            // Job Details
            _buildDetailSection('Delivery Speed', _job!.deliverySpeed.toUpperCase()),
            _buildDetailSection('Deadline', _formatDate(_job!.deadline)),
            _buildDetailSection('Posted', _formatDate(_job!.createdAt ?? DateTime.now())),

            // Client Info (for editors)
            if (isEditor && _job!.client != null) ...[
              const SizedBox(height: 24),
              Text(
                'Client Information',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: _job!.client!.profile.avatar != null
                            ? NetworkImage(_job!.client!.profile.avatar!)
                            : null,
                        child: _job!.client!.profile.avatar == null
                            ? Text(_job!.client!.profile.name?[0] ?? 'C')
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _job!.client!.profile.name ?? 'Client',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (_job!.client!.profile.bio != null)
                              Text(
                                _job!.client!.profile.bio!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Editor Info (if assigned)
            if (_job!.editor != null) ...[
              const SizedBox(height: 24),
              Text(
                'Assigned Editor',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: _job!.editor!.profile.avatar != null
                            ? NetworkImage(_job!.editor!.profile.avatar!)
                            : null,
                        child: _job!.editor!.profile.avatar == null
                            ? Text(_job!.editor!.profile.name?[0] ?? 'E')
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _job!.editor!.profile.name ?? 'Editor',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (_job!.editor!.profile.bio != null)
                              Text(
                                _job!.editor!.profile.bio!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Files
            if (_job!.initialFiles.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Files to Edit',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ..._job!.initialFiles.map((file) => Card(
                child: ListTile(
                  leading: const Icon(Icons.attach_file),
                  title: Text(file.split('/').last),
                  trailing: IconButton(
                    icon: const Icon(Icons.download),
                    onPressed: () {
                      // Handle file download
                    },
                  ),
                ),
              )),
            ],

            // Applications section (for job owners)
            if (isJobOwner) ...[
              const SizedBox(height: 24),
              Text(
                'Applications',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              if (_isLoadingApplications)
                const Center(child: CircularProgressIndicator())
              else if (_applications.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No applications yet'),
                  ),
                )
              else
                ..._applications.map((application) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundImage: application.editor?.profile.avatar != null
                                  ? NetworkImage(application.editor!.profile.avatar!)
                                  : null,
                              child: application.editor?.profile.avatar == null
                                  ? Text(application.editor?.profile.name?[0] ?? 'E')
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    application.editor?.profile.name ?? 'Editor',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Applied ${application.createdAt != null ? _formatDate(application.createdAt!) : ""}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildApplicationStatusBadge(application.status),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          application.message,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        if (application.status == 'pending')
                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: () => _acceptApplication(application),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Accept'),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () => _rejectApplication(application),
                                child: const Text('Reject'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                )),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: canApply
          ? Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: _isApplying ? null : _applyForJob,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isApplying
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Apply for Job'),
              ),
            )
          : null,
    );
  }

  Widget _buildDetailSection(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'open':
        color = Colors.green;
        text = 'Open';
        break;
      case 'assigned':
        color = Colors.blue;
        text = 'Assigned';
        break;
      case 'in_progress':
        color = Colors.orange;
        text = 'In Progress';
        break;
      case 'completed':
        color = Colors.purple;
        text = 'Completed';
        break;
      case 'delivered':
        color = Colors.teal;
        text = 'Delivered';
        break;
      default:
        color = Colors.grey;
        text = status.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  Widget _buildApplicationStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'pending':
        color = Colors.orange;
        text = 'Pending';
        break;
      case 'accepted':
        color = Colors.green;
        text = 'Accepted';
        break;
      case 'rejected':
        color = Colors.red;
        text = 'Rejected';
        break;
      default:
        color = Colors.grey;
        text = status.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Future<void> _acceptApplication(JobApplication application) async {
    try {
      final apiService = ApiService();
      await apiService.assignEditor(_job!.id, application.editorId);
      // Refresh applications
      await _loadApplications();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application accepted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error accepting application: $e')),
        );
      }
    }
  }

  Future<void> _rejectApplication(JobApplication application) async {
    // For now, just show a message - backend might need a reject endpoint
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reject functionality not implemented yet')),
      );
    }
  }
}