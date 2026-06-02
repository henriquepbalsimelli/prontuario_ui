import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../app/session/app_session_controller.dart';
import '../../shared/widgets/bird_illustration.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.sessionController});

  final AppSessionController sessionController;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _feedbackMessage;
  bool _isErrorFeedback = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 900;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [nudeSurface, nudeAccentSoft],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1160),
                      child: isCompact
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _LoginForm(
                                  emailController: _emailController,
                                  passwordController: _passwordController,
                                  obscurePassword: _obscurePassword,
                                  isSubmitting:
                                      widget.sessionController.isAuthenticating,
                                  feedbackMessage: _feedbackMessage,
                                  isErrorFeedback: _isErrorFeedback,
                                  onTogglePassword: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                  onSubmit: _submitLogin,
                                ),
                                const SizedBox(height: 24),
                                const _LoginShowcase(),
                              ],
                            )
                          : Row(
                              children: [
                                const Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(right: 24),
                                    child: _LoginShowcase(),
                                  ),
                                ),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: _LoginForm(
                                      emailController: _emailController,
                                      passwordController: _passwordController,
                                      obscurePassword: _obscurePassword,
                                      isSubmitting: widget
                                          .sessionController
                                          .isAuthenticating,
                                      feedbackMessage: _feedbackMessage,
                                      isErrorFeedback: _isErrorFeedback,
                                      onTogglePassword: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      onSubmit: _submitLogin,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
        child: Text(
          'V0: login por e-mail e senha. Login social entra depois da integração com o backend.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: nudeTextMuted),
        ),
      ),
    );
  }

  Future<void> _submitLogin() async {
    final messenger = ScaffoldMessenger.of(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _feedbackMessage = 'Preencha e-mail e senha para continuar.';
        _isErrorFeedback = true;
      });
      messenger.showSnackBar(
        const SnackBar(content: Text('Preencha e-mail e senha.')),
      );
      return;
    }

    setState(() {
      _feedbackMessage = null;
      _isErrorFeedback = false;
    });

    try {
      final session = await widget.sessionController.login(
        email: email,
        password: password,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _feedbackMessage =
            'Login realizado. Token: ${session.accessToken.substring(0, session.accessToken.length > 18 ? 18 : session.accessToken.length)}...';
        _isErrorFeedback = false;
      });

      messenger.showSnackBar(
        SnackBar(content: Text('Login OK. Expira em ${session.expiresIn}s.')),
      );

      context.go(widget.sessionController.initialModuleRoute);
    } catch (error) {
      if (!mounted) {
        return;
      }
      final message = _friendlyErrorMessage(error);
      setState(() {
        _feedbackMessage = message;
        _isErrorFeedback = true;
      });
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _friendlyErrorMessage(Object error) {
    final message = error.toString().trim();
    if (message.isEmpty ||
        message.contains('DioException') ||
        message.contains('RequestOptions') ||
        message.contains('validateStatus') ||
        message.contains('developer.mozilla.org')) {
      return 'Nao foi possivel entrar agora. Tente novamente em alguns instantes.';
    }

    return message;
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isSubmitting,
    required this.feedbackMessage,
    required this.isErrorFeedback,
    required this.onTogglePassword,
    required this.onSubmit,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isSubmitting;
  final String? feedbackMessage;
  final bool isErrorFeedback;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: const BoxConstraints(maxWidth: 440),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(color: shadowLow, blurRadius: 32, offset: Offset(0, 18)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: nudeAccentSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.health_and_safety_outlined,
                  color: primaryBrown,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                'Prontuário',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: primaryBrownDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            'Entrar',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: primaryBrownDark,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Acesse sua agenda, prontuários e registros fotográficos em um único fluxo.',
            style: theme.textTheme.bodyLarge?.copyWith(color: nudeTextMuted),
          ),
          const SizedBox(height: 10),
          Text(
            'API configurada: $apiBaseUrl',
            style: theme.textTheme.bodySmall?.copyWith(color: nudeTextMuted),
          ),
          const SizedBox(height: 28),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'E-mail',
              hintText: 'medico@clinica.com',
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordController,
            obscureText: obscurePassword,
            decoration: InputDecoration(
              labelText: 'Senha',
              hintText: 'Digite sua senha',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: onTogglePassword,
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: const Text('Esqueci minha senha'),
            ),
          ),
          const SizedBox(height: 8),
          if (feedbackMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isErrorFeedback ? errorSurface : successSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isErrorFeedback ? errorBorder : successBorder,
                ),
              ),
              child: Text(
                feedbackMessage!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isErrorFeedback ? errorText : primaryBrown,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: primaryBrown,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                textStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Entrar'),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey.shade300)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Em breve',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: nudeTextMuted,
                  ),
                ),
              ),
              Expanded(child: Divider(color: Colors.grey.shade300)),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.public),
              label: const Text('Login social'),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginShowcase extends StatelessWidget {
  const _LoginShowcase();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: nudeAccentSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Fluxo clínico centralizado',
            style: theme.textTheme.labelLarge?.copyWith(
              color: primaryBrown,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Agenda, prontuário e imagem clínica sem trocar de contexto.',
          style: theme.textTheme.displaySmall?.copyWith(
            color: primaryBrownDark,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'A entrada do sistema precisa ser simples, mas já sinalizar que o núcleo do produto é o prontuário do paciente.',
          style: theme.textTheme.titleMedium?.copyWith(
            color: nudeTextMuted,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 28),
        Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: primaryBrownDark,
            borderRadius: BorderRadius.circular(36),
            boxShadow: const [
              BoxShadow(
                color: shadowStrong,
                blurRadius: 34,
                offset: Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: const [
                  _StatusDot(color: primaryBrown),
                  SizedBox(width: 8),
                  _StatusDot(color: successBorder),
                  SizedBox(width: 8),
                  _StatusDot(color: nudeTextMuted),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: const [
                  Expanded(
                    child: _ShowcaseCard(
                      title: 'Agenda',
                      subtitle: 'Semana ativa',
                      accent: primaryBrown,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        _ShowcaseCard(
                          title: 'Prontuários',
                          subtitle: 'Busca rápida',
                          accent: successBorder,
                        ),
                        SizedBox(height: 16),
                        _ShowcaseCard(
                          title: 'Fotos Gerais',
                          subtitle: 'Filtrar por tags',
                          accent: nudeTextMuted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Align(
                alignment: Alignment.centerLeft,
                child: BirdIllustration(size: 92),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShowcaseCard extends StatelessWidget {
  const _ShowcaseCard({
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 8,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: nudeAccent),
          ),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
