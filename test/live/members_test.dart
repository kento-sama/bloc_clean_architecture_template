@Tags(['live'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:starter_app/core/access/permissions.dart';
import 'package:starter_app/core/network/api_client.dart';
import 'package:starter_app/features/admin/data/datasources/admin_remote_data_source.dart';
import 'package:starter_app/features/admin/data/repositories/admin_repository_impl.dart';
import 'package:starter_app/features/admin/domain/entities/member.dart';
import 'package:starter_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:starter_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:starter_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:starter_app/features/auth/domain/entities/session_status.dart';
import 'package:starter_app/features/auth/domain/entities/sign_in_result.dart';
import 'package:starter_app/features/notes/data/datasources/note_remote_data_source.dart';
import 'package:starter_app/features/notes/data/repositories/note_repository_impl.dart';

import '../support/harness.dart';

/// Runs the app's own code against a running API and central-auth.
/// docs/testing.md explains how to start it. The account must be verified,
/// own an organization, and have two-factor sign-in turned off.
void main() {
  AuthRepositoryImpl authOn(ApiClient api, MemorySecureStore device) =>
      AuthRepositoryImpl(
        AuthRemoteDataSource(api),
        AuthLocalDataSource(device),
      );
  AdminRepositoryImpl adminOn(ApiClient api) =>
      AdminRepositoryImpl(AdminRemoteDataSource(api));
  NoteRepositoryImpl notesOn(ApiClient api) =>
      NoteRepositoryImpl(NoteRemoteDataSource(api));

  final url = Platform.environment['LIVE_URL'];
  final email = Platform.environment['LIVE_EMAIL'] ?? '';
  final password = Platform.environment['LIVE_PASSWORD'] ?? '';

  test(
    'an owner adds a member, whose rights follow the role until they are removed',
    timeout: const Timeout(Duration(minutes: 2)),
    () async {
      // One device, on which the owner signs in first.
      final store = MemorySecureStore();
      final ownerApi = ApiClient(baseUrl: url!);
      final ownerAuth = authOn(ownerApi, store);
      await expectLater(
        ownerAuth.signIn(email, '$password-wrong'),
        failsWith('invalid_credentials'),
      );
      expect(await ownerAuth.signIn(email, password), const SignedIn());
      final owner = ownerAuth.status.session!;
      expect(owner.user.roles, contains('owner'));
      expect(owner.isPinSession, isFalse);

      final admin = adminOn(ownerApi);
      final ownerNotes = notesOn(ownerApi);
      final name = 'Live test ${DateTime.now().millisecondsSinceEpoch}';
      await ownerNotes.save(id: null, title: name, body: null);

      final roles = await admin.roles();
      String roleId(String name) =>
          roles.singleWhere((role) => role.name == name).id;
      await admin.addMember(
        MemberDraft(name: name, roleId: roleId('member'), pin: '2468'),
      );
      Future<Member> member() async =>
          (await admin.members()).singleWhere((person) => person.name == name);

      // The member signs in with a PIN on the same device.
      final memberApi = ApiClient(baseUrl: url);
      final memberAuth = authOn(memberApi, store);
      final person = (await memberAuth.pinPeople()).singleWhere(
        (person) => person.name == name,
      );
      await memberAuth.signInWithPin(person.id, '2468');
      expect(memberAuth.status.session!.isPinSession, isTrue);
      expect(memberAuth.status.access.can(Permissions.notesWrite), isTrue);
      expect(memberAuth.status.access.can(Permissions.membersView), isFalse);

      // Their own notes only, and nothing about other members.
      final memberNotes = notesOn(memberApi);
      expect(await memberNotes.notes(), isEmpty);
      await memberNotes.save(id: null, title: 'Mine', body: 'Text');
      final mine = (await memberNotes.notes()).single;
      expect((mine.title, mine.author), ('Mine', name));
      await expectLater(adminOn(memberApi).members(), failsWith('forbidden'));

      // Another role works at once, without signing in again.
      final before = await member();
      await admin.updateMember(
        before,
        MemberDraft(name: name, roleId: roleId('manager')),
      );
      await memberAuth.refresh();
      expect(memberAuth.status.access.can(Permissions.membersView), isTrue);
      expect(await memberNotes.notes(), hasLength(greaterThan(1)));

      // Removed members are signed out.
      await memberNotes.delete(mine.id);
      await admin.removeMember(before.id);
      await expectLater(memberAuth.refresh(), failsWith('unauthenticated'));
      expect(memberAuth.status, const SessionNone(EndedByServer()));

      for (final note in await ownerNotes.notes()) {
        if (note.title == name) await ownerNotes.delete(note.id);
      }
      await ownerAuth.signOut();
      ownerApi.token = owner.token;
      await expectLater(ownerApi.get('/me'), failsWith('unauthenticated'));
    },
    skip: url == null ? 'Set LIVE_URL, LIVE_EMAIL and LIVE_PASSWORD.' : false,
  );
}
