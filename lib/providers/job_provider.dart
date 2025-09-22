import 'package:flutter/material.dart';
import '../models/job.dart';
import '../services/api_service.dart';

class JobProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Job> _jobs = [];
  bool _isLoading = false;

  List<Job> get jobs => _jobs;
  bool get isLoading => _isLoading;

  Future<void> loadJobs({String? status}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final jobsData = await _apiService.getJobs(status: status);
      _jobs = jobsData.map((job) => Job.fromJson(job)).toList();
      print("📋 Loaded ${_jobs.length} jobs");
      for (var job in _jobs) {
        print("Job: ${job.id} - ${job.title} - ${job.status}");
      }
    } catch (e) {
      print("❌ Error loading jobs: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createJob(Map<String, dynamic> jobData) async {
    try {
      final newJob = await _apiService.createJob(jobData);
      _jobs.insert(0, Job.fromJson(newJob));
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> applyForJob(String jobId, String message) async {
    try {
      await _apiService.applyForJob(jobId, message);
    } catch (e) {
      rethrow;
    }
  }
}