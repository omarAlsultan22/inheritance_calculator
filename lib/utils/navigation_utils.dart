import 'package:material_ui/material_ui.dart';


class NavigationUtils {
  static Future<Object?> build(BuildContext context, Widget link) =>
      Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => link));
}
