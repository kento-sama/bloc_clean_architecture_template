import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_bloc/core/presentation/bloc_states.dart';
import 'package:clean_bloc/core/domain/entities/paginated_result.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';
import 'package:clean_bloc/features/users/domain/repositories/user_repository.dart';
import 'package:clean_bloc/features/users/domain/usecases/user_use_cases.dart';

class UserCubit extends Cubit<LoadState<PaginatedResult<User>>> {
  UserCubit(this._repository) : super(const LoadState.loading()) {
    load();
  }

  final UserRepository _repository;
  int page = 1;
  int length = 10;

  Future<void> load() async {
    emit(const LoadState.loading());
    try {
      emit(
        LoadState.success(
          await LoadUsers(_repository)(length: length, page: page),
        ),
      );
    } catch (error) {
      emit(LoadState.failure(error));
    }
  }

  Future<void> setPageSize(int value) async {
    if (length == value) return;
    length = value;
    page = 1;
    await load();
  }

  Future<void> setPage(int value) async {
    if (page == value) return;
    page = value;
    await load();
  }

  Future<void> create(Map<String, Object?> values) async {
    await CreateUser(_repository)(values);
    await load();
  }

  Future<void> updateUser(String id, Map<String, Object?> values) async {
    await UpdateUser(_repository)(id, values);
    await load();
  }

  Future<void> assignRoles(String id, List<String> roles) async {
    await AssignUserRoles(_repository)(id, roles);
    await load();
  }

  Future<void> unassignRoles(String id, List<String> roles) async {
    await UnassignUserRoles(_repository)(id, roles);
    await load();
  }

  Future<void> grantPermissions(String id, List<String> permissions) async {
    await GrantUserPermissions(_repository)(id, permissions);
    await load();
  }

  Future<void> revokePermissions(String id, List<String> permissions) async {
    await RevokeUserPermissions(_repository)(id, permissions);
    await load();
  }

  Future<void> delete(String id) async {
    await DeleteUser(_repository)(id);
    await load();
  }
}
