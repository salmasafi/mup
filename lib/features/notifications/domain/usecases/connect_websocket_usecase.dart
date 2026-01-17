import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

class ConnectWebSocketParams {
  final int userId;
  final int appId;

  const ConnectWebSocketParams({required this.userId, required this.appId});
}

@lazySingleton
class ConnectWebSocketUseCase implements UseCase<void, ConnectWebSocketParams> {
  final NotificationsRepository repository;

  ConnectWebSocketUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ConnectWebSocketParams params) {
    return repository.connectWebSocket(params.userId, params.appId);
  }
}
