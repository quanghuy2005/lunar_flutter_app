import 'dart:math';

class LunarDate {
  final int year;
  final int month;
  final int day;
  final bool isLeapMonth;

  const LunarDate({
    required this.year,
    required this.month,
    required this.day,
    this.isLeapMonth = false,
  });

  String get formatted =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}';
  String get fullFormatted => '$formatted/$year';

  String get zodiacAnimal {
    const animals = [
      'Tý',
      'Sửu',
      'Dần',
      'Mão',
      'Thìn',
      'Tỵ',
      'Ngọ',
      'Mùi',
      'Thân',
      'Dậu',
      'Tuất',
      'Hợi',
    ];
    return animals[year % 12];
  }

  String get heavenlyStem {
    const stems = [
      'Canh',
      'Tân',
      'Nhâm',
      'Quý',
      'Giáp',
      'Ất',
      'Bính',
      'Đinh',
      'Mậu',
      'Kỷ',
    ];
    return stems[year % 10];
  }

  String get yearName => '$heavenlyStem $zodiacAnimal';

  String get element {
    final idx = (year % 10);
    if (idx == 0 || idx == 1) return 'Kim';
    if (idx == 2 || idx == 3) return 'Thủy';
    if (idx == 4 || idx == 5) return 'Mộc';
    if (idx == 6 || idx == 7) return 'Hỏa';
    return 'Thổ';
  }

  @override
  String toString() =>
      'LunarDate($fullFormatted${isLeapMonth ? ' nhuận' : ''})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LunarDate &&
          year == other.year &&
          month == other.month &&
          day == other.day &&
          isLeapMonth == other.isLeapMonth;

  @override
  int get hashCode => Object.hash(year, month, day, isLeapMonth);
}

class LunarConverter {
  static const double _pi = 3.14159265358979323846;

  static int _jdFromDate(int dd, int mm, int yy) {
    int a = (14 - mm) ~/ 12;
    int y = yy + 4800 - a;
    int m = mm + 12 * a - 3;
    int jd =
        dd +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
    if (jd < 2299161) {
      jd = dd + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - 32083;
    }
    return jd;
  }

  static List<int> _jdToDate(int jd) {
    int a, b, c, d, e, m;
    if (jd > 2299160) {
      a = jd + 32044;
      b = (4 * a + 3) ~/ 146097;
      c = a - (146097 * b) ~/ 4;
    } else {
      b = 0;
      c = jd + 32082;
    }
    d = (4 * c + 3) ~/ 1461;
    e = c - (1461 * d) ~/ 4;
    m = (5 * e + 2) ~/ 153;
    int day = e - (153 * m + 2) ~/ 5 + 1;
    int month = m + 3 - 12 * (m ~/ 10);
    int year = b * 100 + d - 4800 + m ~/ 10;
    return [day, month, year];
  }

  static double _newMoon(int k) {
    double t = k / 1236.85;
    double t2 = t * t;
    double t3 = t2 * t;
    double dr = _pi / 180;
    double jd1 =
        2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
    jd1 += 0.00033 * sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);
    double m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
    double mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
    double f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;
    double c1 =
        (0.1734 - 0.000393 * t) * sin(m * dr) +
        0.0021 * sin(2 * dr * m) -
        0.4068 * sin(mpr * dr) +
        0.0161 * sin(dr * 2 * mpr) -
        0.0004 * sin(dr * 3 * mpr) +
        0.0104 * sin(dr * 2 * f) -
        0.0051 * sin(dr * (m + mpr)) -
        0.0074 * sin(dr * (m - mpr)) +
        0.0004 * sin(dr * (2 * f + m)) -
        0.0004 * sin(dr * (2 * f - m)) -
        0.0006 * sin(dr * (2 * f + mpr)) +
        0.0010 * sin(dr * (2 * f - mpr)) +
        0.0005 * sin(dr * (2 * mpr + m));
    double jdNew;
    if (t < -11) {
      jdNew = jd1 + 0.5 + c1 - 0.000058868 * k;
    } else {
      jdNew = jd1 + c1;
    }
    return jdNew;
  }

  static double _sunLongitude(double jdn) {
    double t = (jdn - 2451545.0) / 36525;
    double t2 = t * t;
    double dr = _pi / 180;
    double m =
        357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
    double l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
    double dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * sin(dr * m);
    dl +=
        (0.019993 - 0.000101 * t) * sin(dr * 2 * m) +
        0.000290 * sin(dr * 3 * m);
    double l = l0 + dl;
    l = l * dr;
    l = l - _pi * 2 * (l / (_pi * 2)).floor();
    return l;
  }

  static int _getSunLongitude(int dayNumber, double timeZone) {
    return (_sunLongitude(dayNumber - 0.5 - timeZone / 24) / _pi * 6).floor();
  }

  static int _getNewMoonDay(int k, double timeZone) {
    return (_newMoon(k) + 0.5 + timeZone / 24).floor();
  }

  static int _getLunarMonth11(int yy, double timeZone) {
    double off = _jdFromDate(31, 12, yy) - 2415021;
    int k = (off / 29.530588853).floor();
    int nm = _getNewMoonDay(k, timeZone);
    int sunLong = _getSunLongitude(nm, timeZone);
    if (sunLong >= 9) {
      nm = _getNewMoonDay(k - 1, timeZone);
    }
    return nm;
  }

  static int _getLeapMonthOffset(int a11, double timeZone) {
    int k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
    int last;
    int i = 1;
    int arc = _getSunLongitude(_getNewMoonDay(k + i, timeZone), timeZone);
    do {
      last = arc;
      i++;
      arc = _getSunLongitude(_getNewMoonDay(k + i, timeZone), timeZone);
    } while (arc != last && i < 14);
    return i - 1;
  }

  static LunarDate solarToLunar(DateTime date, {double timeZone = 7.0}) {
    int dd = date.day;
    int mm = date.month;
    int yy = date.year;
    int k, monthStart, a11, b11, lunarDay, lunarMonth, lunarYear;
    bool lunarLeap;

    int dayNumber = _jdFromDate(dd, mm, yy);
    k = ((dayNumber - 2415021.076998695) / 29.530588853).floor();
    monthStart = _getNewMoonDay(k + 1, timeZone);
    if (monthStart > dayNumber) {
      monthStart = _getNewMoonDay(k, timeZone);
    }
    a11 = _getLunarMonth11(yy, timeZone);
    b11 = a11;
    if (a11 >= monthStart) {
      lunarYear = yy;
      a11 = _getLunarMonth11(yy - 1, timeZone);
    } else {
      lunarYear = yy + 1;
      b11 = _getLunarMonth11(yy + 1, timeZone);
    }
    lunarDay = dayNumber - monthStart + 1;
    int diff = ((monthStart - a11) / 29).floor();
    lunarLeap = false;
    lunarMonth = diff + 11;
    if (b11 - a11 > 365) {
      int leapMonthDiff = _getLeapMonthOffset(a11, timeZone);
      if (diff >= leapMonthDiff) {
        lunarMonth = diff + 10;
        if (diff == leapMonthDiff) {
          lunarLeap = true;
        }
      }
    }
    if (lunarMonth > 12) {
      lunarMonth = lunarMonth - 12;
    }
    if (lunarMonth >= 11 && diff < 4) {
      lunarYear -= 1;
    }

    return LunarDate(
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeapMonth: lunarLeap,
    );
  }

  static DateTime lunarToSolar(LunarDate lunar, {double timeZone = 7.0}) {
    int lunarDay = lunar.day;
    int lunarMonth = lunar.month;
    int lunarYear = lunar.year;
    bool lunarLeap = lunar.isLeapMonth;

    int a11, b11, off, leapOff, leapMonth, monthStart;
    if (lunarMonth < 11) {
      a11 = _getLunarMonth11(lunarYear - 1, timeZone);
      b11 = _getLunarMonth11(lunarYear, timeZone);
    } else {
      a11 = _getLunarMonth11(lunarYear, timeZone);
      b11 = _getLunarMonth11(lunarYear + 1, timeZone);
    }
    int k = ((0.5 + (a11 - 2415021.076998695) / 29.530588853)).floor();
    off = lunarMonth - 11;
    if (off < 0) {
      off += 12;
    }
    if (b11 - a11 > 365) {
      leapOff = _getLeapMonthOffset(a11, timeZone);
      leapMonth = leapOff - 2;
      if (leapMonth < 0) {
        leapMonth += 12;
      }
      if (lunarLeap && lunarMonth != leapMonth) {
        return DateTime(0);
      } else if (lunarLeap || (off >= leapOff)) {
        off += 1;
      }
    }
    monthStart = _getNewMoonDay(k + off, timeZone);
    List<int> result = _jdToDate(monthStart + lunarDay - 1);
    return DateTime(result[2], result[1], result[0]);
  }

  static bool isAuspiciousDay(DateTime date) {
    final info = getDayInfo(date);
    return info.isHoangDao;
  }

  static DayInfo getDayInfo(DateTime date) {
    final lunar = solarToLunar(date);
    final jdn = _jdFromDate(date.day, date.month, date.year);

    final dayStemIndex = (jdn + 9) % 10;
    final dayBranchIndex = (jdn + 1) % 12;

    const stems = [
      'Giáp',
      'Ất',
      'Bính',
      'Đinh',
      'Mậu',
      'Kỷ',
      'Canh',
      'Tân',
      'Nhâm',
      'Quý',
    ];
    const branches = [
      'Tý',
      'Sửu',
      'Dần',
      'Mão',
      'Thìn',
      'Tỵ',
      'Ngọ',
      'Mùi',
      'Thân',
      'Dậu',
      'Tuất',
      'Hợi',
    ];

    final dayStem = stems[dayStemIndex];
    final dayBranch = branches[dayBranchIndex];
    final dayCanChi = '$dayStem $dayBranch';

    final startBranch = (lunar.month - 1) % 12;
    final starIndex = (dayBranchIndex - startBranch + 12) % 12;

    const starNames = [
      'Thanh Long',
      'Minh Đường',
      'Thiên Hình',
      'Chu Tước',
      'Kim Quỹ',
      'Thiên Đức',
      'Bạch Hổ',
      'Ngọc Đường',
      'Thiên Lao',
      'Huyền Vũ',
      'Tư Mệnh',
      'Câu Trần',
    ];
    const hoangDaoIndices = {0, 1, 4, 5, 7, 10};
    final isHoangDao = hoangDaoIndices.contains(starIndex);
    final starName = starNames[starIndex];

    final trucStartBranch = (lunar.month + 1) % 12;
    final trucIndex = (dayBranchIndex - trucStartBranch + 12) % 12;

    const trucNames = [
      'Kiến',
      'Trừ',
      'Mãn',
      'Bình',
      'Định',
      'Chấp',
      'Phá',
      'Nguy',
      'Thành',
      'Thu',
      'Khai',
      'Bế',
    ];
    final trucName = trucNames[trucIndex];

    const trucMeanings = {
      'Kiến': {
        'good': ['Xuất hành', 'Khởi sự', 'Cầu tài', 'Gieo trồng', 'Nhậm chức'],
        'bad': ['Động thổ', 'Mở kho', 'Phóng sinh'],
      },
      'Trừ': {
        'good': ['Trị bệnh', 'Tẩy uế', 'Giải trừ', 'Cúng tế', 'Tắm gội'],
        'bad': ['Kết hôn', 'Khởi công', 'Nhập trạch'],
      },
      'Mãn': {
        'good': ['Cúng bái', 'Thu hoạch', 'Kết hôn', 'Khai trương', 'Nạp tài'],
        'bad': ['Kiện tụng', 'Chữa bệnh', 'Gieo trồng'],
      },
      'Bình': {
        'good': ['Sửa đường', 'Đắp đê', 'Thu dọn', 'Sửa chữa nhà'],
        'bad': ['Khai trương', 'An táng', 'Khởi nghiệp'],
      },
      'Định': {
        'good': [
          'Kết hôn',
          'Ký kết hợp đồng',
          'Giao dịch',
          'Hội họp',
          'Nhập học',
        ],
        'bad': ['Kiện tụng', 'Xuất hành xa', 'Động thổ'],
      },
      'Chấp': {
        'good': ['Xây dựng', 'Gieo trồng', 'Bắt đầu công việc', 'Thu nạp'],
        'bad': ['Di chuyển', 'Mở cửa hàng', 'Xuất hành'],
      },
      'Phá': {
        'good': ['Phá dỡ', 'Điều trị', 'Dọn dẹp', 'Giải quyết tranh chấp'],
        'bad': ['Kết hôn', 'Khai trương', 'Ký kết', 'Xuất hành', 'Nhập trạch'],
      },
      'Nguy': {
        'good': ['Cúng bái', 'Cầu an', 'Đánh cá', 'Săn bắn'],
        'bad': ['Leo cao', 'Xuất hành', 'Xây dựng', 'Khởi công', 'Kết hôn'],
      },
      'Thành': {
        'good': [
          'Kết hôn',
          'Khai trương',
          'Giao dịch',
          'Nhập trạch',
          'Xuất hành',
        ],
        'bad': ['Kiện tụng', 'Phá dỡ', 'Đòi nợ'],
      },
      'Thu': {
        'good': ['Thu hoạch', 'Nạp tài', 'Đòi nợ', 'Mua sắm'],
        'bad': ['An táng', 'Khai trương', 'Xuất hành', 'Chữa bệnh'],
      },
      'Khai': {
        'good': ['Khai trương', 'Xuất hành', 'Nhập học', 'Cúng tế', 'Cầu tài'],
        'bad': ['An táng', 'Phá dỡ', 'Kiện tụng'],
      },
      'Bế': {
        'good': ['Xây tường', 'An táng', 'Đắp đê', 'Tu bổ'],
        'bad': ['Khai trương', 'Xuất hành', 'Kết hôn', 'Nhập trạch', 'Khởi sự'],
      },
    };

    final meaning = trucMeanings[trucName]!;

    final moonPhase = _getMoonPhaseFromLunar(lunar);

    return DayInfo(
      lunarDate: lunar,
      dayCanChi: dayCanChi,
      dayStem: dayStem,
      dayBranch: dayBranch,
      starName: starName,
      isHoangDao: isHoangDao,
      trucName: trucName,
      goodActivities: List<String>.from(meaning['good']!),
      badActivities: List<String>.from(meaning['bad']!),
      moonPhase: moonPhase,
    );
  }

  static Map<String, List<String>> getDayMeaning(DateTime date) {
    final info = getDayInfo(date);
    return {'good': info.goodActivities, 'bad': info.badActivities};
  }

  static String getMoonPhase(DateTime date) {
    final lunar = solarToLunar(date);
    return _getMoonPhaseFromLunar(lunar);
  }

  static String _getMoonPhaseFromLunar(LunarDate lunar) {
    if (lunar.day == 1) return 'Sóc (Trăng mới)';
    if (lunar.day <= 3) return 'Trăng non';
    if (lunar.day <= 7) return 'Trăng lưỡi liềm đầu tháng';
    if (lunar.day == 8) return 'Thượng huyền';
    if (lunar.day <= 11) return 'Trăng khuyết tròn dần';
    if (lunar.day <= 14) return 'Trăng gần tròn';
    if (lunar.day == 15 || lunar.day == 16) return 'Vọng (Trăng tròn)';
    if (lunar.day <= 19) return 'Trăng khuyết';
    if (lunar.day <= 22) return 'Trăng nửa khuya';
    if (lunar.day == 23) return 'Hạ huyền';
    if (lunar.day <= 27) return 'Trăng lưỡi liềm cuối tháng';
    return 'Trăng tàn (Hối)';
  }

  static String getHoangDaoDescription(bool isHoangDao, String starName) {
    const descriptions = {
      'Thanh Long': 'Rồng Xanh phù hộ, rất tốt cho mọi việc lớn',
      'Minh Đường': 'Sáng sủa, thuận lợi cho khai trương và khởi sự',
      'Kim Quỹ': 'Kho vàng, cực tốt cho tài chính và giao dịch',
      'Thiên Đức': 'Ân đức trời ban, tốt cho hôn nhân và cúng tế',
      'Ngọc Đường': 'Cung ngọc, rất tốt cho xây dựng và nhập trạch',
      'Tư Mệnh': 'Thiên mệnh bảo hộ, tốt cho cầu an và sức khỏe',
      'Thiên Hình': 'Hình phạt, nên tránh kiện tụng và khởi sự',
      'Chu Tước': 'Chim lửa, cẩn thận khẩu thiệt và thị phi',
      'Bạch Hổ': 'Hổ trắng, không nên xuất hành và động thổ',
      'Thiên Lao': 'Ngục trời, nên tránh đi xa và mạo hiểm',
      'Huyền Vũ': 'Rùa đen, cẩn thận gian dối và mất mát',
      'Câu Trần': 'Đất trói chân, không nên di chuyển và dọn nhà',
    };
    return descriptions[starName] ?? '';
  }
}

class DayInfo {
  final LunarDate lunarDate;
  final String dayCanChi;
  final String dayStem;
  final String dayBranch;
  final String starName;
  final bool isHoangDao;
  final String trucName;
  final List<String> goodActivities;
  final List<String> badActivities;
  final String moonPhase;

  const DayInfo({
    required this.lunarDate,
    required this.dayCanChi,
    required this.dayStem,
    required this.dayBranch,
    required this.starName,
    required this.isHoangDao,
    required this.trucName,
    required this.goodActivities,
    required this.badActivities,
    required this.moonPhase,
  });
}
