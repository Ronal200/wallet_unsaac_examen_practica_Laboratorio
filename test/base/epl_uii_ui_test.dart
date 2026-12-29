import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/app_dependencies.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/demo_auth_repository.dart';

void main() {
  Future<void> signIn(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(WalletApp(dependencies: AppDependencies.demo()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('auth-email')),
      DemoAuthRepository.demoEmail,
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-password')),
      DemoAuthRepository.demoPassword,
    );
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('registra un movimiento desde el formulario', (tester) async {
    await signIn(tester);
    await tester.tap(find.text('Nuevo movimiento'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('movement-title')),
      'Fotocopias',
    );
    await tester.enterText(
      find.byKey(const ValueKey('movement-amount')),
      '5.50',
    );
    await tester.tap(find.byKey(const ValueKey('movement-save')));
    await tester.pumpAndSettle();
    expect(find.text('Fotocopias'), findsOneWidget);
  });

  testWidgets('el panel filtra y el perfil cierra sesión', (tester) async {
    await signIn(tester);

    await tester.tap(find.text('Panel'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Ingresos'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sin gastos para el filtro seleccionado.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sign-out')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth-submit')), findsOneWidget);
  });
}
