import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/verify_email_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/jobs/job_list_screen.dart';
import '../screens/jobs/job_detail_screen.dart';
import '../screens/jobs/create_job_screen.dart';
import '../screens/messages/message_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/notifications/notification_screen.dart';
import '../screens/splash_screen.dart';

class Routes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String verifyEmail = '/verify-email';
  static const String dashboard = '/dashboard';
  static const String jobList = '/jobs';
  static const String jobDetail = '/job-detail';
  static const String createJob = '/create-job';
  static const String messages = '/messages';
  static const String profile = '/profile';
  static const String notifications = '/notifications';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      verifyEmail: (context) => const VerifyEmailScreen(),
      dashboard: (context) => const DashboardScreen(),
      jobList: (context) => const JobListScreen(),
      jobDetail: (context) => const JobDetailScreen(),
      createJob: (context) => const CreateJobScreen(),
      messages: (context) => const MessageScreen(),
      profile: (context) => const ProfileScreen(),
      notifications: (context) => const NotificationScreen(),
    };
  }
}