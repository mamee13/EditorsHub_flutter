import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/job_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/job.dart';
import '../../config/routes.dart';

class JobListScreen extends StatefulWidget {
  const JobListScreen({super.key});

  @override
  State<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends State<JobListScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadJobs();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadJobs() async {
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    await jobProvider.loadJobs();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jobs'),
        bottom: user?.role == 'client'
            ? TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'My Jobs'),
                  Tab(text: 'Browse'),
                ],
              )
            : null,
      ),
      body: user?.role == 'client'
          ? TabBarView(
              controller: _tabController,
              children: [
                _buildClientJobs(),
                _buildAvailableJobs(),
              ],
            )
          : _buildAvailableJobs(),
    );
  }

  Widget _buildClientJobs() {
    return Consumer<JobProvider>(
      builder: (context, jobProvider, child) {
        if (jobProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final clientJobs = jobProvider.jobs;

        if (clientJobs.isEmpty) {
          return _buildEmptyState('No jobs posted yet', 'Create your first job to get started');
        }

        return Column(
          children: [
            // Status Filter
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildStatusChip('all', 'All'),
                    _buildStatusChip('open', 'Open'),
                    _buildStatusChip('assigned', 'Assigned'),
                    _buildStatusChip('in_progress', 'In Progress'),
                    _buildStatusChip('completed', 'Completed'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filterJobs(clientJobs).length,
                itemBuilder: (context, index) {
                  final job = _filterJobs(clientJobs)[index];
                  return _buildJobCard(job, isClientView: true);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAvailableJobs() {
    return Consumer<JobProvider>(
      builder: (context, jobProvider, child) {
        if (jobProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final availableJobs = jobProvider.jobs.where((job) => job.status == 'open').toList();

        if (availableJobs.isEmpty) {
          return _buildEmptyState('No jobs available', 'Check back later for new opportunities');
        }

        return RefreshIndicator(
          onRefresh: _loadJobs,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: availableJobs.length,
            itemBuilder: (context, index) {
              final job = availableJobs[index];
              return _buildJobCard(job, isClientView: false);
            },
          ),
        );
      },
    );
  }

  Widget _buildJobCard(Job job, {required bool isClientView}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {
          // Navigate to job detail
          print('Navigating to job detail for job: ${job.id}');
          try {
            Navigator.pushNamed(context, Routes.jobDetail, arguments: job);
          } catch (e) {
            print('Navigation error: $e');
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusBadge(job.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                job.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.attach_money, size: 16, color: Colors.green),
                  Text(
                    '\$${job.budget}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.schedule, size: 16, color: Colors.blue),
                  Text(
                    _formatDeliverySpeed(job.deliverySpeed),
                    style: const TextStyle(color: Colors.blue),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(job.deadline),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
              if (isClientView && job.editor != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Editor: ${job.editor!.profile.name}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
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

  Widget _buildStatusChip(String status, String label) {
    final isSelected = _selectedStatus == status;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedStatus = status;
          });
        },
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.work_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<Job> _filterJobs(List<Job> jobs) {
    if (_selectedStatus == 'all') return jobs;
    return jobs.where((job) => job.status == _selectedStatus).toList();
  }

  String _formatDeliverySpeed(String speed) {
    return speed.toUpperCase();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference < 0) {
      return 'Overdue';
    } else if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }
}