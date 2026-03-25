
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_posts_manager/main.dart';          
import 'package:offline_posts_manager/screens/home_screen.dart'; 

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const OfflinePostsApp());

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Offline Posts'), findsOneWidget);
  });
}