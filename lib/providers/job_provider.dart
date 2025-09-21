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
    } catch (e) {
      // Handle error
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
}