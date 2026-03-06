import '../../utils/lunar_converter.dart';

enum HolidayType { publicHoliday, traditionalLunar, internationalDay, cultural }

class Holiday {
  final String name;
  final String description;
  final int month;
  final int day;
  final bool isLunar;
  final HolidayType type;
  final bool isDayOff;

  const Holiday({
    required this.name,
    required this.description,
    required this.month,
    required this.day,
    this.isLunar = false,
    required this.type,
    this.isDayOff = false,
  });
}

class VietnameseHolidays {
  static const List<Holiday> solarHolidays = [
    Holiday(
      name: 'Tết Dương lịch',
      description: 'Ngày đầu năm mới Dương lịch',
      month: 1,
      day: 1,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Ngày Thầy thuốc Việt Nam',
      description: 'Tôn vinh đội ngũ y bác sĩ, nhân viên y tế',
      month: 2,
      day: 27,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Quốc tế Phụ nữ',
      description: 'Ngày Quốc tế Phụ nữ - tôn vinh phụ nữ trên toàn thế giới',
      month: 3,
      day: 8,
      type: HolidayType.internationalDay,
    ),
    Holiday(
      name: 'Ngày Giải phóng miền Nam',
      description: 'Kỷ niệm ngày thống nhất đất nước 30/4/1975',
      month: 4,
      day: 30,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Quốc tế Lao động',
      description: 'Ngày Quốc tế Lao động - tôn vinh người lao động',
      month: 5,
      day: 1,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Ngày sinh Chủ tịch Hồ Chí Minh',
      description: 'Kỷ niệm ngày sinh Chủ tịch Hồ Chí Minh (1890)',
      month: 5,
      day: 19,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Quốc tế Thiếu nhi',
      description: 'Ngày Quốc tế Thiếu nhi - dành cho trẻ em',
      month: 6,
      day: 1,
      type: HolidayType.internationalDay,
    ),
    Holiday(
      name: 'Ngày Gia đình Việt Nam',
      description: 'Tôn vinh giá trị gia đình Việt Nam',
      month: 6,
      day: 28,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Ngày Thương binh Liệt sĩ',
      description: 'Tưởng nhớ các anh hùng liệt sĩ, thương binh',
      month: 7,
      day: 27,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Quốc khánh',
      description: 'Ngày Quốc khánh nước CHXHCN Việt Nam (1945)',
      month: 9,
      day: 2,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Phụ nữ Việt Nam',
      description: 'Ngày Phụ nữ Việt Nam - thành lập Hội LHPN (1930)',
      month: 10,
      day: 20,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Ngày Nhà giáo Việt Nam',
      description: 'Tôn vinh nghề giáo và các thầy cô giáo',
      month: 11,
      day: 20,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Ngày thành lập QĐND Việt Nam',
      description: 'Kỷ niệm ngày thành lập Quân đội Nhân dân Việt Nam (1944)',
      month: 12,
      day: 22,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Giáng sinh',
      description: 'Lễ Giáng sinh - kỷ niệm Chúa Giê-su ra đời',
      month: 12,
      day: 25,
      type: HolidayType.internationalDay,
    ),
    Holiday(
      name: 'Valentine',
      description: 'Ngày lễ Tình nhân',
      month: 2,
      day: 14,
      type: HolidayType.internationalDay,
    ),
    Holiday(
      name: 'Cá tháng Tư',
      description: 'Ngày nói dối - ngày vui đùa quốc tế',
      month: 4,
      day: 1,
      type: HolidayType.internationalDay,
    ),
    Holiday(
      name: 'Halloween',
      description: 'Lễ hội hóa trang, ma quỷ',
      month: 10,
      day: 31,
      type: HolidayType.internationalDay,
    ),
    Holiday(
      name: 'Ngày Doanh nhân Việt Nam',
      description: 'Tôn vinh giới doanh nhân Việt Nam',
      month: 10,
      day: 13,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Ngày Báo chí Việt Nam',
      description: 'Kỷ niệm ngày Báo chí Cách mạng Việt Nam (1925)',
      month: 6,
      day: 21,
      type: HolidayType.cultural,
    ),
    Holiday(
      name: 'Ngày Quốc tế Hạnh phúc',
      description: 'Liên Hợp Quốc công nhận hạnh phúc là mục tiêu con người',
      month: 3,
      day: 20,
      type: HolidayType.internationalDay,
    ),
  ];

  static const List<Holiday> lunarHolidays = [
    Holiday(
      name: 'Tất niên',
      description: 'Ngày cuối cùng của năm Âm lịch, cúng Tất niên tiễn năm cũ',
      month: 12,
      day: 30,
      isLunar: true,
      type: HolidayType.traditionalLunar,
      isDayOff: true,
    ),
    Holiday(
      name: 'Giao thừa / Mùng 1 Tết',
      description: 'Tết Nguyên Đán - Năm mới Âm lịch, đón Giao thừa, chúc Tết',
      month: 1,
      day: 1,
      isLunar: true,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Mùng 2 Tết',
      description: 'Ngày thứ hai của Tết Nguyên Đán, thăm họ hàng bên ngoại',
      month: 1,
      day: 2,
      isLunar: true,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Mùng 3 Tết',
      description: 'Ngày thứ ba Tết Nguyên Đán, thăm thầy cô, bạn bè',
      month: 1,
      day: 3,
      isLunar: true,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Mùng 4 Tết',
      description: 'Ngày cuối kỳ nghỉ Tết, hóa vàng tiễn ông bà',
      month: 1,
      day: 4,
      isLunar: true,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Khai hạ (Mùng 7)',
      description: 'Lễ Khai hạ, hạ cây nêu, kết thúc Tết truyền thống',
      month: 1,
      day: 7,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Tết Nguyên tiêu (Rằm tháng Giêng)',
      description: 'Rằm tháng Giêng - Lễ hội đèn lồng, đi chùa cầu an',
      month: 1,
      day: 15,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Tết Hàn thực',
      description:
          'Mùng 3/3 Âm lịch - Làm bánh trôi bánh chay, tưởng nhớ tổ tiên',
      month: 3,
      day: 3,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Giỗ Tổ Hùng Vương',
      description:
          'Mùng 10/3 Âm lịch - Quốc giỗ, tưởng nhớ các Vua Hùng dựng nước',
      month: 3,
      day: 10,
      isLunar: true,
      type: HolidayType.publicHoliday,
      isDayOff: true,
    ),
    Holiday(
      name: 'Lễ Phật đản',
      description: '15/4 Âm lịch - Kỷ niệm ngày Đức Phật Thích Ca ra đời',
      month: 4,
      day: 15,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Tết Đoan ngọ',
      description: '5/5 Âm lịch - Diệt sâu bọ, ăn cơm rượu nếp, trái cây',
      month: 5,
      day: 5,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Xá tội vong nhân',
      description:
          '15/7 Âm lịch - Rằm tháng Bảy, lễ Vu Lan báo hiếu, cúng cô hồn',
      month: 7,
      day: 15,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Lễ Vu Lan',
      description: '15/7 Âm lịch - Mùa Vu Lan báo hiếu cha mẹ',
      month: 7,
      day: 15,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Tết Trung thu',
      description: '15/8 Âm lịch - Tết thiếu nhi, phá cỗ trông trăng, múa lân',
      month: 8,
      day: 15,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Tết Trùng cửu',
      description: '9/9 Âm lịch - Ngày lễ truyền thống, leo cao, uống rượu cúc',
      month: 9,
      day: 9,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Tết Trùng thập',
      description: '10/10 Âm lịch - Lễ cúng cơm mới, mừng mùa gặt',
      month: 10,
      day: 10,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Tết Ông Công Ông Táo',
      description: '23/12 Âm lịch - Tiễn ông Táo về trời báo cáo Ngọc Hoàng',
      month: 12,
      day: 23,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Rằm tháng Hai',
      description: 'Rằm tháng Hai Âm lịch - đi chùa cầu an',
      month: 2,
      day: 15,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Rằm tháng Tư',
      description: 'Rằm tháng Tư - cúng dường, lễ Phật',
      month: 4,
      day: 15,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
    Holiday(
      name: 'Rằm tháng Mười',
      description: 'Rằm tháng Mười Âm lịch - Tết Hạ Nguyên',
      month: 10,
      day: 15,
      isLunar: true,
      type: HolidayType.traditionalLunar,
    ),
  ];

  static List<HolidayMatch> getHolidaysForDate(DateTime date) {
    final List<HolidayMatch> results = [];
    final lunar = LunarConverter.solarToLunar(date);

    for (final h in solarHolidays) {
      if (h.month == date.month && h.day == date.day) {
        results.add(HolidayMatch(holiday: h, solarDate: date));
      }
    }

    for (final h in lunarHolidays) {
      if (h.month == lunar.month && h.day == lunar.day && !lunar.isLeapMonth) {
        results.add(HolidayMatch(holiday: h, solarDate: date));
      }
    }

    return results;
  }

  static List<HolidayMatch> getHolidaysInMonth(int year, int month) {
    final List<HolidayMatch> results = [];

    for (final h in solarHolidays) {
      if (h.month == month) {
        final date = DateTime(year, month, h.day);
        results.add(HolidayMatch(holiday: h, solarDate: date));
      }
    }

    final daysInMonth = DateTime(year, month + 1, 0).day;
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(year, month, d);
      final lunar = LunarConverter.solarToLunar(date);
      for (final h in lunarHolidays) {
        if (h.month == lunar.month &&
            h.day == lunar.day &&
            !lunar.isLeapMonth) {
          results.add(HolidayMatch(holiday: h, solarDate: date));
        }
      }
    }

    results.sort((a, b) => a.solarDate.compareTo(b.solarDate));
    return results;
  }

  static List<HolidayMatch> getUpcomingHolidays(
    DateTime from, {
    int count = 10,
  }) {
    final List<HolidayMatch> results = [];
    var checkDate = DateTime(from.year, from.month, from.day);
    final endDate = checkDate.add(const Duration(days: 365));

    while (checkDate.isBefore(endDate) && results.length < count) {
      final matches = getHolidaysForDate(checkDate);
      for (final m in matches) {
        if (!results.any(
          (r) => r.holiday.name == m.holiday.name && r.solarDate == m.solarDate,
        )) {
          results.add(m);
        }
      }
      checkDate = checkDate.add(const Duration(days: 1));
    }

    return results.take(count).toList();
  }

  static String getTypeLabel(HolidayType type) {
    switch (type) {
      case HolidayType.publicHoliday:
        return 'Nghỉ lễ';
      case HolidayType.traditionalLunar:
        return 'Truyền thống';
      case HolidayType.internationalDay:
        return 'Quốc tế';
      case HolidayType.cultural:
        return 'Văn hóa';
    }
  }
}

class HolidayMatch {
  final Holiday holiday;
  final DateTime solarDate;

  const HolidayMatch({required this.holiday, required this.solarDate});
}
