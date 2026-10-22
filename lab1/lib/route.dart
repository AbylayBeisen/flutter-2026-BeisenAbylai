import 'screens/detail_screen.dart';
import 'screens/form_screen.dart';
import 'models/event.dart';
abstract final class Routes {
  static const shell = '/';
  static const detail = '/detail';
  static const form = '/form';
}

class FormArgs {
  const FormArgs({this.event});
  final Event? event;
}