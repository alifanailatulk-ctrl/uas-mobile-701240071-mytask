
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pengingat_tugas_kuliah/main.dart';
import 'package:pengingat_tugas_kuliah/providers/task_provider.dart';

void main() {
  testWidgets('MyTask app berhasil ditampilkan',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TaskProvider(),
        child: const MyTaskApp(),
      ),
    );

    expect(find.text('MyTask'), findsOneWidget);
  });
}
