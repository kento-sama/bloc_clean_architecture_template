import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/forms.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../../core/widgets/number_pad.dart';
import '../../domain/entities/pin_person.dart';
import '../../domain/entities/sign_in_result.dart';
import '../bloc/pin_people_bloc.dart';
import '../bloc/sign_in_bloc.dart';

/// Quick sign-in on a device where somebody has signed in with a password.
class PinScreen extends StatelessWidget {
  const PinScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => di<PinPeopleBloc>()..add(const PinPeopleRequested()),
      ),
      BlocProvider(create: (_) => di<SignInBloc>()),
    ],
    child: const _PinView(),
  );
}

class _PinView extends StatefulWidget {
  const _PinView();

  @override
  State<_PinView> createState() => _PinViewState();
}

class _PinViewState extends State<_PinView> {
  final _pin = TextEditingController();
  PinPerson? _person;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _signIn() {
    final person = _person;
    if (person == null || _pin.text.length < 4) return;
    context.read<SignInBloc>().add(PinSubmitted(person.id, _pin.text));
  }

  void _clearError() =>
      context.read<SignInBloc>().add(const SignInErrorCleared());

  void _back() {
    if (_person == null) return context.go('/login');
    _clearError();
    _pin.clear();
    setState(() => _person = null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(onPressed: _back),
      title: Text(_person?.name ?? 'Who is signing in?'),
    ),
    body: _person == null
        ? LoadView(
            bloc: context.read<PinPeopleBloc>(),
            reload: const PinPeopleRequested(),
            builder: (people) => people.isEmpty
                ? const EmptyView(
                    icon: Icons.dialpad,
                    message:
                        'Nobody can use a PIN here yet. Sign in with a '
                        'password on this device first, and give people a PIN.',
                  )
                : PageWidth(
                    maxWidth: 480,
                    gutter: 12,
                    builder: (padding) => ListView(
                      padding: padding,
                      children: [
                        for (final person in people)
                          Card(
                            clipBehavior: Clip.antiAlias,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              minTileHeight: 64,
                              leading: const CircleAvatar(
                                child: Icon(Icons.person),
                              ),
                              title: Text(person.name),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => setState(() => _person = person),
                            ),
                          ),
                      ],
                    ),
                  ),
          )
        : BlocConsumer<SignInBloc, SubmitState<SignInResult>>(
            listener: (context, state) {
              if (state.isFailed) _pin.clear();
            },
            builder: (context, state) => FormPage(
              maxWidth: 360,
              footer: [
                ErrorText(state.error),
                SubmitButton(
                  label: 'Sign in',
                  busy: state.isBusy,
                  onPressed: _signIn,
                ),
              ],
              children: [
                TextField(
                  controller: _pin,
                  autofocus: true,
                  obscureText: true,
                  textAlign: TextAlign.center,
                  // The keys below type into it.
                  keyboardType: TextInputType.none,
                  style: Theme.of(context).textTheme.headlineSmall,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: const InputDecoration(labelText: 'PIN'),
                  onSubmitted: (_) => _signIn(),
                ),
                NumberPad(
                  controller: _pin,
                  maxDigits: 6,
                  onChanged: _clearError,
                ),
              ],
            ),
          ),
  );
}
