import 'package:bloc_test/bloc_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/features/dashboard/domain/services/dashboard_calculator.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/errors/wallet_data_exception.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/http_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/errors/weather_exception.dart';

import '../support/test_data.dart';

void main() {
  blocTest<MovementsBloc, MovementsState>(
    'vaciar con error emite clearFailureMessage',
    build: () => MovementsBloc(repository: _ClearFails()),
    act: (bloc) => bloc.add(const MovementsCleared()),
    expect: () => [const MovementsFailure(MovementsBloc.clearFailureMessage)],
  );

  FirestoreWalletRepository firestoreRepository() => FirestoreWalletRepository(
    firestore: FakeFirebaseFirestore(),
    uidProvider: () => 'user-1',
  );

  test('actualizar sin id lanza WalletDataException', () async {
    await expectLater(
      firestoreRepository().updateMovement(foodNovember.copyWith(id: '')),
      throwsA(isA<WalletDataException>()),
    );
  });

  test('borrar dos veces y vaciar sin datos no falla', () async {
    final repository = firestoreRepository();
    await repository.removeMovement('no-existe');
    await repository.removeMovement('no-existe');
    await repository.clearMovements();
    expect((await repository.watchSummary().first).isEmpty, isTrue);
  });

  test('HTTP 401 conserva el código de estado', () async {
    final repository = HttpWeatherRepository(
      client: MockClient((_) async => http.Response('', 401)),
    );
    await expectLater(
      repository.fetchCurrent(),
      throwsA(
        isA<WeatherHttpException>().having((e) => e.statusCode, 'code', 401),
      ),
    );
  });

  for (final body in <String>[
    '[1, 2]',
    '{"current": {"temperature_2m": "x"}}',
  ]) {
    test('JSON con forma inválida es error de formato: $body', () async {
      final repository = HttpWeatherRepository(
        client: MockClient((_) async => http.Response(body, 200)),
      );
      await expectLater(
        repository.fetchCurrent(),
        throwsA(isA<WeatherFormatException>()),
      );
    });
  }

  test('la serie mensual ordena correctamente al cambiar de año', () {
    final data = DashboardCalculator.calculate(<Movement>[
      foodNovember.copyWith(id: '1', date: DateTime(2027, 1, 5)),
      foodNovember.copyWith(id: '2', date: DateTime(2026, 12, 31)),
    ]);
    expect(data.monthlyBalance.map((m) => m.year), <int>[2026, 2027]);
  });
}

class _ClearFails extends InMemoryWalletRepository {
  _ClearFails() : super(latency: Duration.zero);

  @override
  Future<void> clearMovements() async => throw Exception('fallo');
}
