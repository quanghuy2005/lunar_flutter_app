class AppConstants {
  AppConstants._();

  static const String appName = 'Lunar Pro Manager';
  static const String appVersion = '1.0.0';
  static const String dbName = 'lunar_pro.db';
  static const int dbVersion = 2;

  static const List<String> categories = [
    'Công việc',
    'Gia đình',
    'Sức khỏe',
    'Tâm linh',
    'Khác',
  ];

  static const List<String> categoriesEn = [
    'Work',
    'Family',
    'Health',
    'Spiritual',
    'Other',
  ];

  static const List<int> reminderOptions = [0, 15, 30, 60, 1440];

  static const List<String> reminderLabels = [
    'Không',
    '15 phút',
    '30 phút',
    '1 giờ',
    '1 ngày',
  ];

  static const List<String> reminderLabelsEn = [
    'None',
    '15 minutes',
    '30 minutes',
    '1 hour',
    '1 day',
  ];

  static const List<String> priorities = ['Thấp', 'Trung bình', 'Cao'];
  static const List<String> prioritiesEn = ['Low', 'Medium', 'High'];
}
