import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../utils/lunar_converter.dart';

class WidgetService {
  static Future<void> updateWidget({required List<EventModel> events}) async {
    try {
      final now = DateTime.now();
      final info = LunarConverter.getDayInfo(now);
      final lunar = info.lunarDate;

      await HomeWidget.saveWidgetData('lunar_date', lunar.fullFormatted);
      await HomeWidget.saveWidgetData(
        'solar_date',
        DateFormat('dd/MM/yyyy').format(now),
      );
      await HomeWidget.saveWidgetData(
        'day_status',
        info.isHoangDao ? 'Hoàng Đạo ☀️' : 'Hắc Đạo 🌙',
      );

      final upcoming = events.where((e) => !e.solarDate.isBefore(now)).toList()
        ..sort((a, b) => a.solarDate.compareTo(b.solarDate));

      for (int i = 0; i < 3; i++) {
        if (i < upcoming.length) {
          final e = upcoming[i];
          await HomeWidget.saveWidgetData(
            'event_${i + 1}',
            '• ${e.title} (${DateFormat('dd/MM').format(e.solarDate)})',
          );
        } else {
          await HomeWidget.saveWidgetData('event_${i + 1}', '');
        }
      }

      if (upcoming.isEmpty) {
        await HomeWidget.saveWidgetData(
          'event_1',
          '• Không có sự kiện sắp tới',
        );
      }

      await HomeWidget.updateWidget(androidName: 'LunarWidgetProvider');
    } catch (_) {}
  }
}
