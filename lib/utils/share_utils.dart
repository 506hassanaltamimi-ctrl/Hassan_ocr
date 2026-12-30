import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// مشاركة نص عبر قائمة المشاركة في النظام.
///
/// تحديد [sharePositionOrigin] مطلوب على أجهزة iPad حتى لا يفشل فتح القائمة.
Future<void> shareText(
  BuildContext context,
  String text, {
  String? subject,
}) async {
  Rect? origin;
  final RenderObject? renderObject = context.findRenderObject();
  if (renderObject is RenderBox && renderObject.hasSize) {
    origin = renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }

  await SharePlus.instance.share(
    ShareParams(
      text: text,
      subject: subject,
      sharePositionOrigin: origin,
    ),
  );
}
