import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class EmailService {
  static Future<bool> sendOtpEmail({
    required String toEmail,
    required String otpCode,
  }) async {
    try {
      final gmailEmail = dotenv.env['GMAIL_EMAIL'] ?? '';
      final gmailAppPassword = dotenv.env['GMAIL_APP_PASSWORD'] ?? '';

      if (gmailEmail.isEmpty || gmailAppPassword.isEmpty) {
        return false;
      }

      final smtpServer = gmail(gmailEmail, gmailAppPassword);

      final message = Message()
        ..from = Address(gmailEmail, 'Lunar Pro Manager')
        ..recipients.add(toEmail)
        ..subject = 'Lunar Pro Manager - Mã xác thực OTP'
        ..html =
            '''
          <div style="font-family: Arial, sans-serif; max-width: 500px; margin: 0 auto; padding: 30px; background: linear-gradient(135deg, #0A1628, #152447); border-radius: 16px; color: #ffffff;">
            <div style="text-align: center; margin-bottom: 24px;">
              <div style="font-size: 48px;">🌙</div>
              <h1 style="color: #D4A24C; font-size: 22px; margin: 12px 0 0;">Lunar Pro Manager</h1>
            </div>
            <div style="background: rgba(255,255,255,0.08); border-radius: 12px; padding: 24px; border: 1px solid rgba(212,162,76,0.2);">
              <p style="margin: 0 0 16px; color: #B0BEC5;">Xin chào,</p>
              <p style="margin: 0 0 16px; color: #B0BEC5;">Bạn đã yêu cầu đặt lại mật khẩu. Đây là mã xác thực OTP của bạn:</p>
              <div style="text-align: center; margin: 24px 0;">
                <span style="display: inline-block; background: rgba(212,162,76,0.15); border: 2px solid rgba(212,162,76,0.4); border-radius: 12px; padding: 16px 32px; font-size: 32px; font-weight: 800; letter-spacing: 8px; color: #D4A24C;">$otpCode</span>
              </div>
              <p style="margin: 16px 0 0; color: #B0BEC5; font-size: 13px;">Mã có hiệu lực trong vòng 5 phút. Không chia sẻ mã này với bất kỳ ai.</p>
            </div>
            <p style="text-align: center; margin-top: 24px; color: rgba(176,190,197,0.5); font-size: 11px;">© 2026 Lunar Pro Manager</p>
          </div>
        ''';

      await send(message, smtpServer);
      return true;
    } catch (_) {
      return false;
    }
  }
}
