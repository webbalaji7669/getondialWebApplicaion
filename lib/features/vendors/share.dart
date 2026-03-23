import 'dart:io';
import 'package:god_bps/core/models/vendor_detail_model.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> _shareVendor(VendorDetailModel vendor) async {
  // Use hash-based URL format: /#/store?id=xxx
  final url = 'https://getondial.com/#/store?id=${vendor.id}';

  // WhatsApp message
  final message = "Check out ${vendor.name} on GetOnDial:\n$url";

  // WhatsApp Mobile App (Android & iOS)
  final whatsappMobile = Uri.parse("whatsapp://send?text=$message");

  // WhatsApp Web (Desktop browser)
  final whatsappWeb =
      Uri.parse("https://wa.me/?text=${Uri.encodeComponent(message)}");

  try {
    if (await canLaunchUrl(whatsappMobile)) {
      // Mobile WhatsApp App
      await launchUrl(whatsappMobile, mode: LaunchMode.externalApplication);
    } else {
      // WhatsApp Web fallback
      await launchUrl(whatsappWeb, mode: LaunchMode.externalApplication);
    }
  } catch (e) {
    print("Error launching WhatsApp: $e");
  }
}




