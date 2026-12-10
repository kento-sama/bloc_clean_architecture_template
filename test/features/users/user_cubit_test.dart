import 'package:flutter_test/flutter_test.dart';
import 'package:clean_bloc/core/presentation/bloc_states.dart';
import 'package:clean_bloc/core/domain/entities/paginated_result.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';
import 'package:clean_bloc/features/users/domain/repositories/user_repository.dart';
import 'package:clean_bloc/features/users/presentation/cubits/user_cubit.dart';

void main() {
  test('load emits loading then success', () async {
    final cubit = UserCubit(_FakeUserRepository());

    await cubit.load();

    expect(cubit.state.status, LoadStatus.success);
    expect(cubit.state.value?.items, hasLength(1));
    await cubit.close();
  });

  test('load emits failure when repository throws', () async {
    final cubit = UserCubit(_FakeUserRepository(error: StateError('failed')));

    await cubit.load();

    expect(cubit.state.status, LoadStatus.failure);
    await cubit.close();
  });

  test('role replacement rejects an empty list', () async {
    final repository = _FakeUserRepository();
    final cubit = UserCubit(repository);

    await expectLater(cubit.updateRoles('1', const []), throwsArgumentError);

    await cubit.close();
  });
}

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository({this.error});

  final Object? error;

  @override
  Future<PaginatedResult<User>> list({int length = 10, int page = 1}) async {
    if (error != null) throw error!;
    return const PaginatedResult<User>(
      items: [
        User(
          id: '1',
          firstName: 'Ada',
          middleName: '',
          lastName: 'Lovelace',
          email: 'ada@example.com',
          roles: [],
          status: 'active',
        ),
      ],
      currentPage: 1,
      lastPage: 1,
      total: 1,
    );
  }

  @override
  Future<void> update(String id, Map<String, Object?> values) async {}

  @override
  Future<void> updateRoles(String id, List<String> roles) async {}

  @override
  Future<void> delete(String id) async {}
}
