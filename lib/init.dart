import 'app/app.bottomsheets.dart';
import 'app/app.locator.dart';

Future<void> initializeApp() async {
  setupLocator();
  setupBottomSheets();
}
