import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/settings/settings_cubit.dart';

class S {
  static String of(BuildContext context, String key) {
    final lang = context.read<SettingsCubit>().state.language;
    return _strings[key]?[lang] ?? _strings[key]?['vi'] ?? key;
  }

  static String get(String lang, String key) {
    return _strings[key]?[lang] ?? _strings[key]?['vi'] ?? key;
  }

  static const Map<String, Map<String, String>> _strings = {
    'appName': {'vi': 'Lunar Pro Manager', 'en': 'Lunar Pro Manager'},
    'home': {'vi': 'Trang chủ', 'en': 'Home'},
    'calendar': {'vi': 'Lịch', 'en': 'Calendar'},
    'profile': {'vi': 'Hồ sơ', 'en': 'Profile'},
    'settings': {'vi': 'Cài đặt', 'en': 'Settings'},
    'addEvent': {'vi': 'Thêm sự kiện', 'en': 'Add Event'},

    'login': {'vi': 'Đăng nhập', 'en': 'Sign In'},
    'register': {'vi': 'Đăng ký', 'en': 'Sign Up'},
    'logout': {'vi': 'Đăng xuất', 'en': 'Sign Out'},
    'logoutConfirm': {
      'vi': 'Bạn có chắc muốn đăng xuất khỏi tài khoản?',
      'en': 'Are you sure you want to sign out?',
    },
    'cancel': {'vi': 'Hủy', 'en': 'Cancel'},
    'welcomeBack': {'vi': 'Chào mừng bạn trở lại!', 'en': 'Welcome back!'},
    'appSlogan': {
      'vi': 'Quản lý thời gian theo lịch Âm - Dương',
      'en': 'Lunar-Solar calendar time management',
    },
    'noAccount': {'vi': 'Chưa có tài khoản? ', 'en': "Don't have an account? "},
    'registerNow': {'vi': 'Đăng ký ngay', 'en': 'Sign up now'},
    'hasAccount': {
      'vi': 'Đã có tài khoản? ',
      'en': 'Already have an account? ',
    },
    'createAccount': {'vi': 'Tạo tài khoản', 'en': 'Create Account'},
    'startWithLunar': {
      'vi': 'Bắt đầu quản lý thời gian cùng Lunar Pro',
      'en': 'Start managing your time with Lunar Pro',
    },
    'email': {'vi': 'Email', 'en': 'Email'},
    'password': {'vi': 'Mật khẩu', 'en': 'Password'},
    'confirmPassword': {'vi': 'Xác nhận mật khẩu', 'en': 'Confirm Password'},
    'fullName': {'vi': 'Họ và tên', 'en': 'Full Name'},
    'enterEmail': {
      'vi': 'Vui lòng nhập email',
      'en': 'Please enter your email',
    },
    'invalidEmail': {'vi': 'Email không hợp lệ', 'en': 'Invalid email'},
    'enterPassword': {
      'vi': 'Vui lòng nhập mật khẩu',
      'en': 'Please enter your password',
    },
    'passwordMin': {
      'vi': 'Mật khẩu phải có ít nhất 6 ký tự',
      'en': 'Password must be at least 6 characters',
    },
    'enterName': {'vi': 'Vui lòng nhập họ tên', 'en': 'Please enter your name'},
    'nameMin': {
      'vi': 'Tên phải có ít nhất 2 ký tự',
      'en': 'Name must be at least 2 characters',
    },
    'passwordMismatch': {
      'vi': 'Mật khẩu xác nhận không khớp',
      'en': 'Passwords do not match',
    },
    'user': {'vi': 'Người dùng', 'en': 'User'},

    'today': {'vi': 'Hôm nay', 'en': 'Today'},
    'upcomingEvents': {'vi': 'Sự kiện sắp tới', 'en': 'Upcoming Events'},
    'upcomingHolidays': {'vi': 'Ngày lễ sắp tới', 'en': 'Upcoming Holidays'},
    'noEvents': {'vi': 'Không có sự kiện', 'en': 'No events'},
    'noEventsForDay': {
      'vi': 'Không có sự kiện cho ngày này',
      'en': 'No events for this day',
    },
    'tapToAdd': {'vi': 'Nhấn + để thêm sự kiện', 'en': 'Tap + to add an event'},
    'eventCalendar': {'vi': 'Lịch sự kiện', 'en': 'Event Calendar'},
    'searchEvents': {'vi': 'Tìm kiếm sự kiện...', 'en': 'Search events...'},
    'noSearchResults': {
      'vi': 'Không tìm thấy sự kiện',
      'en': 'No events found',
    },
    'tryOther': {'vi': 'Thử từ khóa khác', 'en': 'Try another keyword'},
    'days': {'vi': 'ngày', 'en': 'days'},

    'eventDetail': {'vi': 'Chi tiết sự kiện', 'en': 'Event Detail'},
    'editEvent': {'vi': 'Sửa sự kiện', 'en': 'Edit Event'},
    'deleteEvent': {'vi': 'Xóa sự kiện', 'en': 'Delete Event'},
    'deleteConfirm': {
      'vi': 'Bạn có chắc muốn xóa sự kiện này?',
      'en': 'Are you sure you want to delete this event?',
    },
    'delete': {'vi': 'Xóa', 'en': 'Delete'},
    'eventTitle': {'vi': 'Tiêu đề', 'en': 'Title'},
    'eventDesc': {'vi': 'Mô tả', 'en': 'Description'},
    'solarDate': {'vi': 'Ngày Dương lịch', 'en': 'Solar Date'},
    'lunarDate': {'vi': 'Ngày Âm lịch', 'en': 'Lunar Date'},
    'category': {'vi': 'Danh mục', 'en': 'Category'},
    'priority': {'vi': 'Ưu tiên', 'en': 'Priority'},
    'reminder': {'vi': 'Nhắc nhở', 'en': 'Reminder'},
    'noReminder': {'vi': 'Không nhắc', 'en': 'No reminder'},
    'save': {'vi': 'Lưu', 'en': 'Save'},
    'location': {'vi': 'Địa điểm', 'en': 'Location'},
    'notes': {'vi': 'Ghi chú', 'en': 'Notes'},

    'low': {'vi': 'Thấp', 'en': 'Low'},
    'medium': {'vi': 'Trung bình', 'en': 'Medium'},
    'high': {'vi': 'Cao', 'en': 'High'},

    'work': {'vi': 'Công việc', 'en': 'Work'},
    'personal': {'vi': 'Cá nhân', 'en': 'Personal'},
    'family': {'vi': 'Gia đình', 'en': 'Family'},
    'health': {'vi': 'Sức khỏe', 'en': 'Health'},
    'study': {'vi': 'Học tập', 'en': 'Study'},
    'allCategories': {'vi': 'Tất cả', 'en': 'All'},

    'todayInfo': {'vi': 'Thông tin ngày hôm nay', 'en': "Today's Information"},
    'solarCal': {'vi': 'Dương lịch', 'en': 'Solar'},
    'lunarCal': {'vi': 'Âm lịch', 'en': 'Lunar'},
    'status': {'vi': 'Trạng thái', 'en': 'Status'},
    'hoangDao': {'vi': 'Hoàng Đạo', 'en': 'Auspicious'},
    'hacDao': {'vi': 'Hắc Đạo', 'en': 'Inauspicious'},
    'moonPhase': {'vi': 'Pha trăng', 'en': 'Moon Phase'},
    'shouldDo': {'vi': '✅ Nên làm', 'en': '✅ Should Do'},
    'shouldNotDo': {'vi': '❌ Không nên', 'en': '❌ Should Not'},
    'element': {'vi': 'Hành', 'en': 'Element'},
    'zodiac': {'vi': 'Tuổi', 'en': 'Zodiac'},
    'canChi': {'vi': 'Can Chi', 'en': 'Can Chi'},
    'truc': {'vi': 'Trực', 'en': 'Day Officer'},
    'yearOf': {'vi': 'Năm', 'en': 'Year of'},
    'zodiacAnimal': {'vi': 'Con giáp', 'en': 'Zodiac Animal'},

    'eventOverview': {'vi': 'Tổng quan sự kiện', 'en': 'Event Overview'},
    'total': {'vi': 'Tổng cộng', 'en': 'Total'},
    'thisMonth': {'vi': 'Tháng này', 'en': 'This Month'},
    'upcoming': {'vi': 'Sắp tới', 'en': 'Upcoming'},
    'highPriority': {'vi': 'Ưu tiên cao', 'en': 'High Priority'},
    'categoryBreakdown': {'vi': 'Phân bổ theo danh mục', 'en': 'By Category'},
    'addToSeeStats': {
      'vi': 'Thêm sự kiện để xem thống kê',
      'en': 'Add events to see stats',
    },
    'achievements': {'vi': 'Thành tựu', 'en': 'Achievements'},
    'recentActivity': {'vi': 'Hoạt động gần đây', 'en': 'Recent Activity'},
    'noActivity': {'vi': 'Chưa có hoạt động nào', 'en': 'No activity yet'},
    'achStart': {'vi': 'Khởi đầu', 'en': 'Starter'},
    'achStartDesc': {
      'vi': 'Tạo sự kiện đầu tiên',
      'en': 'Create your first event',
    },
    'achActive': {'vi': 'Năng động', 'en': 'Active'},
    'achActiveDesc': {'vi': 'Tạo 5 sự kiện', 'en': 'Create 5 events'},
    'achPro': {'vi': 'Chuyên nghiệp', 'en': 'Pro'},
    'achProDesc': {'vi': 'Tạo 20 sự kiện', 'en': 'Create 20 events'},
    'achMaster': {'vi': 'Bậc thầy', 'en': 'Master'},
    'achMasterDesc': {'vi': 'Tạo 50 sự kiện', 'en': 'Create 50 events'},

    'darkMode': {'vi': 'Giao diện tối', 'en': 'Dark Mode'},
    'darkModeOn': {'vi': 'Đang bật', 'en': 'On'},
    'darkModeOff': {'vi': 'Đang tắt', 'en': 'Off'},
    'language': {'vi': 'Ngôn ngữ', 'en': 'Language'},
    'vietnamese': {'vi': 'Tiếng Việt', 'en': 'Vietnamese'},
    'english': {'vi': 'Tiếng Anh', 'en': 'English'},
    'notifications': {'vi': 'Thông báo', 'en': 'Notifications'},
    'notifEnabled': {'vi': 'Đang bật', 'en': 'Enabled'},
    'notifDisabled': {'vi': 'Đang tắt', 'en': 'Disabled'},
    'defaultReminder': {'vi': 'Mặc định nhắc nhở', 'en': 'Default Reminder'},
    'display': {'vi': 'Hiển thị', 'en': 'Display'},
    'general': {'vi': 'Chung', 'en': 'General'},
    'about': {'vi': 'Giới thiệu', 'en': 'About'},
    'version': {'vi': 'Phiên bản', 'en': 'Version'},

    'publicHoliday': {'vi': 'Nghỉ lễ', 'en': 'Public Holiday'},
    'traditional': {'vi': 'Truyền thống', 'en': 'Traditional'},
    'international': {'vi': 'Quốc tế', 'en': 'International'},
    'cultural': {'vi': 'Văn hóa', 'en': 'Cultural'},
    'dayOff': {'vi': 'Nghỉ', 'en': 'Off'},

    'minutesAgo': {'vi': 'phút', 'en': 'min'},
    'hoursAgo': {'vi': 'giờ', 'en': 'hr'},
    'daysAgo': {'vi': 'ngày', 'en': 'day'},
    'before': {'vi': 'Còn', 'en': 'In'},

    'dateInfo': {'vi': 'Thông tin ngày', 'en': 'Date Info'},
    'lunarMeaning': {'vi': 'Ý nghĩa ngày', 'en': 'Day Meaning'},
    'eventStats': {'vi': 'Thống kê sự kiện', 'en': 'Event Stats'},

    'errorLoadEvents': {
      'vi': 'Không thể tải sự kiện',
      'en': 'Cannot load events',
    },
    'errorCreateEvent': {
      'vi': 'Không thể tạo sự kiện',
      'en': 'Cannot create event',
    },
    'errorUpdateEvent': {
      'vi': 'Không thể cập nhật sự kiện',
      'en': 'Cannot update event',
    },
    'errorDeleteEvent': {
      'vi': 'Không thể xóa sự kiện',
      'en': 'Cannot delete event',
    },
    'errorSearch': {'vi': 'Lỗi tìm kiếm', 'en': 'Search error'},
    'errorFilter': {'vi': 'Lỗi lọc sự kiện', 'en': 'Filter error'},
    'searchFilter': {'vi': 'Tìm kiếm & Lọc', 'en': 'Search & Filter'},
    'clearAll': {'vi': 'Xóa bộ lọc', 'en': 'Clear All'},
    'startSearching': {
      'vi': 'Nhập từ khóa hoặc chọn bộ lọc',
      'en': 'Type a keyword or select filters',
    },
    'dateRange': {'vi': 'Chọn khoảng thời gian', 'en': 'Select date range'},
    'recurrence': {'vi': 'Lặp lại', 'en': 'Repeat'},
    'recurrenceNone': {'vi': 'Không', 'en': 'None'},
    'recurrenceDaily': {'vi': 'Hàng ngày', 'en': 'Daily'},
    'recurrenceWeekly': {'vi': 'Hàng tuần', 'en': 'Weekly'},
    'recurrenceMonthly': {'vi': 'Hàng tháng', 'en': 'Monthly'},
    'recurrenceYearly': {'vi': 'Hàng năm', 'en': 'Yearly'},
    'recurrenceLunarYearly': {'vi': 'Âm lịch hàng năm', 'en': 'Lunar Yearly'},
    'endsOn': {'vi': 'Kết thúc', 'en': 'Ends on'},
    'noEndDate': {'vi': 'Không có ngày kết thúc', 'en': 'No end date'},
    'eventCreated': {'vi': 'Đã tạo sự kiện mới!', 'en': 'Event created!'},
    'eventUpdated': {'vi': 'Đã cập nhật sự kiện!', 'en': 'Event updated!'},
    'auspiciousDay': {'vi': 'Hoàng Đạo ☀️', 'en': 'Auspicious ☀️'},
    'inauspiciousDay': {'vi': 'Hắc Đạo 🌙', 'en': 'Inauspicious 🌙'},

    'registerSuccess': {
      'vi': 'Đăng ký thành công!',
      'en': 'Registration Successful!',
    },
    'registerSuccessMsg': {
      'vi':
          'Tài khoản của bạn đã được tạo thành công.\nVui lòng đăng nhập để tiếp tục.',
      'en':
          'Your account has been created successfully.\nPlease sign in to continue.',
    },
    'loginSuccess': {
      'vi': 'Đăng nhập thành công!',
      'en': 'Signed in successfully!',
    },
    'forgotPassword': {'vi': 'Quên mật khẩu?', 'en': 'Forgot password?'},
    'forgotPasswordTitle': {'vi': 'Quên mật khẩu', 'en': 'Forgot Password'},
    'forgotPasswordDesc': {
      'vi': 'Nhập email đã đăng ký để đặt lại mật khẩu',
      'en': 'Enter your registered email to reset password',
    },
    'sendReset': {'vi': 'Đặt lại mật khẩu', 'en': 'Reset Password'},
    'resetSuccess': {
      'vi': 'Đặt lại mật khẩu thành công!',
      'en': 'Password Reset Successful!',
    },
    'resetSuccessMsg': {
      'vi': 'Mật khẩu mới của bạn là: ',
      'en': 'Your new password is: ',
    },
    'backToLogin': {'vi': 'Quay lại đăng nhập', 'en': 'Back to Sign In'},
    'emailNotFound': {
      'vi': 'Email không tồn tại trong hệ thống',
      'en': 'Email not found',
    },
    'ok': {'vi': 'OK', 'en': 'OK'},
    'continueText': {'vi': 'Tiếp tục', 'en': 'Continue'},

    'last7Days': {'vi': '7 ngày qua', 'en': 'Last 7 days'},
    'eventsCount': {'vi': 'sự kiện', 'en': 'events'},
    'hoangDaoDay': {'vi': 'Ngày Hoàng Đạo ✨', 'en': 'Auspicious Day ✨'},
    'hacDaoDay': {'vi': 'Ngày Hắc Đạo 🌑', 'en': 'Inauspicious Day 🌑'},
    'trucLabel': {'vi': 'Trực', 'en': 'Trực'},
    'canChiLabel': {'vi': 'Can Chi:', 'en': 'Can Chi:'},
    'lunarCalPrefix': {'vi': 'Âm lịch:', 'en': 'Lunar:'},
    'profileTitle': {'vi': 'Hồ sơ', 'en': 'Profile'},
    'defaultUser': {'vi': 'Người dùng', 'en': 'User'},
    'tryOtherKeyword': {'vi': 'Thử từ khóa khác', 'en': 'Try another keyword'},
    'tapToAddEvent': {
      'vi': 'Nhấn + để thêm sự kiện',
      'en': 'Tap + to add an event',
    },
    'resetEmailSent': {
      'vi':
          'Mật khẩu mới đã được gửi qua email của bạn. Vui lòng kiểm tra hộp thư.',
      'en':
          'A new password has been sent to your email. Please check your inbox.',
    },
    'otpVerification': {'vi': 'Xác thực OTP', 'en': 'OTP Verification'},
    'otpSentTo': {
      'vi': 'Mã OTP đã được gửi đến',
      'en': 'OTP code has been sent to',
    },
    'enterOtp': {'vi': 'Nhập mã OTP', 'en': 'Enter OTP code'},
    'otpDesc': {
      'vi': 'Nhập email đã đăng ký. Chúng tôi sẽ gửi mã OTP xác thực.',
      'en': 'Enter your registered email. We will send a verification OTP.',
    },
    'sendOtpBtn': {'vi': 'Gửi mã OTP', 'en': 'Send OTP'},
    'verifyAndReset': {
      'vi': 'Xác thực & Đổi mật khẩu',
      'en': 'Verify & Reset Password',
    },
    'passwordChangedMsg': {
      'vi': 'Mật khẩu đã được đổi thành công!\nHãy đăng nhập với mật khẩu mới.',
      'en':
          'Password changed successfully!\nPlease login with your new password.',
    },
    'newPassword': {'vi': 'Mật khẩu mới', 'en': 'New Password'},
    'passwordTooShort': {
      'vi': 'Mật khẩu phải có ít nhất 6 ký tự',
      'en': 'Password must be at least 6 characters',
    },

    'todayInsight': {'vi': 'Thông tin ngày hôm nay', 'en': 'Today\'s Insight'},
    'statusLabel': {'vi': 'Trạng thái', 'en': 'Status'},
    'shouldNot': {'vi': '❌ Không nên', 'en': '❌ Should Not'},
    'noData': {'vi': 'Chưa có', 'en': 'No data'},
  };
}
