import 'package:get_it/get_it.dart';

import 'data/datasources/admin_remote_data_source.dart';
import 'data/repositories/admin_repository_impl.dart';
import 'domain/repositories/admin_repository.dart';
import 'domain/usecases/member_use_cases.dart';
import 'domain/usecases/role_use_cases.dart';
import 'domain/usecases/update_organization.dart';
import 'presentation/bloc/member_form_bloc.dart';
import 'presentation/bloc/members_bloc.dart';
import 'presentation/bloc/organization_bloc.dart';
import 'presentation/bloc/permissions_bloc.dart';
import 'presentation/bloc/role_form_bloc.dart';
import 'presentation/bloc/roles_bloc.dart';

void registerAdmin(GetIt di) {
  di
    ..registerLazySingleton<AdminRepository>(
      () => AdminRepositoryImpl(AdminRemoteDataSource(di())),
    )
    ..registerFactory(() => MembersBloc(GetMembers(di())))
    ..registerFactory(
      () => MemberFormBloc(
        saveMember: SaveMember(di()),
        removeMember: RemoveMember(di()),
      ),
    )
    ..registerFactory(() => RolesBloc(GetRoles(di())))
    ..registerFactory(() => PermissionsBloc(GetPermissions(di())))
    ..registerFactory(
      () =>
          RoleFormBloc(saveRole: SaveRole(di()), deleteRole: DeleteRole(di())),
    )
    ..registerFactory(() => OrganizationBloc(UpdateOrganization(di(), di())));
}
